import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../providers/home_providers.dart';
import '../widgets/stats_card.dart';
import '../widgets/category_card.dart';
import '../widgets/ganado_list_item.dart';
import '../widgets/section_header.dart';
import '../widgets/alerts_section.dart';
import '../widgets/quick_actions_sheet.dart';
import '../widgets/share_resumen_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ──────────────────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppColors.bg,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            titleSpacing: 20,
            title: const Text(
              'Bovara',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Ajustes',
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                    semanticLabel: 'Ajustes',
                  ),
                ),
                onPressed: () => context.push(Routes.settings),
              ),
              const SizedBox(width: AppSpacing.s8),
            ],
          ),

          // ── Contenido ────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.s4),

                  // Buscador
                  _SearchBar(
                    onChanged: (val) =>
                        ref.read(searchQueryProvider.notifier).state = val,
                  ),
                  const SizedBox(height: AppSpacing.s20),

                  // Alertas
                  const AlertsSection(),

                  // Stats + Categorías
                  const _HomeStatsSection(),
                  const SizedBox(height: AppSpacing.s24),

                  // Herramientas
                  const _SaludToolsSection(),
                  const SizedBox(height: AppSpacing.s24),

                  // Ganado reciente
                  const _RecentGanadoSection(),
                ],
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
      floatingActionButton: _SpringFAB(
        onTap: () => showQuickActionsSheet(context, ref),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Search bar
// ─────────────────────────────────────────────────────────────────────────────

class _SearchBar extends StatefulWidget {
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.onChanged});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final hasText = _ctrl.text.isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _clear() {
    _ctrl.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Semantics(
        label: 'Buscar por nombre o arete',
        textField: true,
        child: TextField(
          controller: _ctrl,
          onChanged: widget.onChanged,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Buscar por nombre o arete…',
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textMuted,
            size: 20,
            semanticLabel: 'Buscar',
          ),
          suffixIcon: AnimatedOpacity(
            opacity: _hasText ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 150),
            child: IconButton(
              tooltip: 'Limpiar búsqueda',
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.textMuted,
                semanticLabel: 'Limpiar búsqueda',
              ),
              onPressed: _hasText ? _clear : null,
              splashRadius: 16,
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 4,
          ),
        ),
      ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stats + Categorías
// ─────────────────────────────────────────────────────────────────────────────

class _HomeStatsSection extends ConsumerWidget {
  const _HomeStatsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(homeStatsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'Resumen del hato: ${stats['total'] ?? 0} cabezas de ganado, ${stats['activos'] ?? 0} activos, ${stats['vendidos'] ?? 0} vendidos',
          child: StatsCard(
            total: stats['total'] ?? 0,
            activos: stats['activos'] ?? 0,
            vendidos: stats['vendidos'] ?? 0,
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        SectionHeader(
          title: 'Categorías',
          icon: Icons.category_rounded,
          onActionClick: () => context.push(Routes.ganadoList),
        ),
        _FadeScroll(
          builder: (ctrl) => SingleChildScrollView(
            controller: ctrl,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                CategoryCard(
                  title: 'Toros',
                  count: stats['Toros'] ?? 0,
                  icon: Icons.male_rounded,
                  category: 'Toros',
                ),
                CategoryCard(
                  title: 'Vacas',
                  count: stats['Vacas'] ?? 0,
                  icon: Icons.female_rounded,
                  category: 'Vacas',
                ),
                CategoryCard(
                  title: 'Becerros',
                  count: stats['Toritos y Becerros'] ?? 0,
                  icon: Icons.child_care_rounded,
                  category: 'Becerros',
                ),
                CategoryCard(
                  title: 'Becerras',
                  count: stats['Becerras'] ?? 0,
                  icon: Icons.child_friendly_rounded,
                  category: 'Becerras',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Herramientas + Salud
// ─────────────────────────────────────────────────────────────────────────────

class _SaludToolsSection extends ConsumerWidget {
  const _SaludToolsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Salud y Herramientas',
          icon: Icons.grid_view_rounded,
        ),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: 'Vacunación\nMasiva',
                icon: Icons.vaccines_rounded,
                color: AppColors.tipoVaca,
                onTap: () => context.push(Routes.batchHealthEvent),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Historial\nSanitario',
                icon: Icons.history_edu_rounded,
                color: AppColors.info,
                onTap: () => context.push(Routes.vaccineList),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Medicamentos',
                icon: Icons.medication_rounded,
                color: const Color(0xFF00695C),
                onTap: () => context.push(Routes.medicamentos),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Bitácora\nGeneral',
                icon: Icons.book_rounded,
                color: AppColors.saludVitamina,
                onTap: () => context.push(Routes.bitacora),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: 'Calendario\nde Eventos',
                icon: Icons.calendar_month_rounded,
                color: const Color(0xFF0D47A1),
                onTap: () => context.push(Routes.calendario),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Finanzas\ndel Rancho',
                icon: Icons.account_balance_wallet_rounded,
                color: AppColors.accent,
                onTap: () => context.push(Routes.finanzas),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Pesaje\nRapido',
                icon: Icons.scale_rounded,
                color: const Color(0xFF795548),
                onTap: () => context.push(Routes.pesajeRapido),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Indicadores\nRepro',
                icon: Icons.analytics_rounded,
                color: AppColors.tipoBecerra,
                onTap: () => context.push(Routes.indicadoresRepro),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: 'Lotes y\nPotreros',
                icon: Icons.fence_rounded,
                color: const Color(0xFF4E342E),
                onTap: () => context.push(Routes.lotesList),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Produccion\nLechera',
                icon: Icons.water_drop_rounded,
                color: AppColors.info,
                onTap: () => context.push(Routes.dashboardLeche),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Compartir\nResumen',
                icon: Icons.share_rounded,
                color: const Color(0xFF00695C),
                onTap: () => showShareResumenSheet(context, ref),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionCard(
                title: 'Comparar\nAnimales',
                icon: Icons.compare_arrows_rounded,
                color: const Color(0xFF5C6BC0),
                onTap: () => context.push(Routes.comparador),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<_ActionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  static const _spring = SpringDescription(
    mass: 0.8,
    stiffness: 300,
    damping: 20,
  );

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, value: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        _ctrl.animateWith(SpringSimulation(_spring, 0, 1, 10));
      },
      onTapUp: (_) {
        _ctrl.animateWith(SpringSimulation(_spring, 1, 0, -5));
        widget.onTap();
      },
      onTapCancel: () => _ctrl.animateWith(SpringSimulation(_spring, 1, 0, 0)),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) =>
            Transform.scale(scale: 1.0 - (_ctrl.value * 0.04), child: child),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(widget.icon, size: 22, color: widget.color),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  height: 1.3,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ganado reciente
// ─────────────────────────────────────────────────────────────────────────────

class _RecentGanadoSection extends ConsumerWidget {
  const _RecentGanadoSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allGanadoAsync = ref.watch(allGanadoProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final filteredGanado = ref.watch(filteredGanadoProvider);

    return allGanadoAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 8),
        child: SkeletonList(count: 4),
      ),
      error: (_, __) => ErrorRetryWidget(
        message: 'No se pudo cargar el ganado.',
        onRetry: () => ref.invalidate(allGanadoProvider),
      ),
      data: (allGanado) {
        // Cap displayed items to avoid expanding hundreds into a Column
        const maxDisplay = 20;
        final listToShow = searchQuery.isNotEmpty
            ? (filteredGanado.length > maxDisplay
                ? filteredGanado.sublist(0, maxDisplay)
                : filteredGanado)
            : allGanado.take(6).toList();
        final hasMore =
            searchQuery.isNotEmpty && filteredGanado.length > maxDisplay;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: searchQuery.isNotEmpty
                  ? 'Resultados (${filteredGanado.length})'
                  : 'Ganado reciente',
              icon: Icons.history,
              actionText: searchQuery.isEmpty ? 'Ver todo' : null,
              onActionClick: searchQuery.isEmpty
                  ? () => context.push(Routes.ganadoList)
                  : null,
            ),
            if (allGanado.isEmpty)
              const _EmptyState()
            else if (listToShow.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Sin resultados',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else ...[
              ...listToShow.map((g) => GanadoListItem(ganado: g)),
              if (hasMore)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: TextButton(
                      onPressed: () => context.push(Routes.ganadoList),
                      child: Text(
                        'Ver los ${filteredGanado.length} resultados',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'No hay ganado registrado. Toca el botón para agregar tu primer animal.',
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          children: [
            Icon(Icons.pets_rounded, size: 48, color: AppColors.textDisabled),
            SizedBox(height: AppSpacing.s12),
            Text(
              'Aún no hay ganado registrado',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.s4),
            Text(
              'Toca el botón + para agregar el primero',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Fade en bordes de scroll horizontal — indica que hay más contenido
// ─────────────────────────────────────────────────────────────────────────────

class _FadeScroll extends StatefulWidget {
  final Widget Function(ScrollController ctrl) builder;

  const _FadeScroll({required this.builder});

  @override
  State<_FadeScroll> createState() => _FadeScrollState();
}

class _FadeScrollState extends State<_FadeScroll> {
  final _ctrl = ScrollController();
  bool _showLeft = false;
  bool _showRight = true;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_update);
    // Evaluar estado inicial tras el primer layout
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _ctrl.removeListener(_update);
    _ctrl.dispose();
    super.dispose();
  }

  void _update() {
    if (!_ctrl.hasClients) return;
    final pos = _ctrl.position;
    final left = pos.pixels > 4;
    final right = pos.pixels < pos.maxScrollExtent - 4;
    if (left != _showLeft || right != _showRight) {
      setState(() {
        _showLeft = left;
        _showRight = right;
      });
    }
  }

  Widget _fade({required bool show, required bool isRight}) {
    return AnimatedOpacity(
      opacity: show ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Align(
        alignment: isRight ? Alignment.centerRight : Alignment.centerLeft,
        child: IgnorePointer(
          child: Container(
            width: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: isRight ? Alignment.centerLeft : Alignment.centerRight,
                end: isRight ? Alignment.centerRight : Alignment.centerLeft,
                colors: [
                  AppColors.bg.withValues(alpha: 0),
                  AppColors.bg,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.builder(_ctrl),
        _fade(show: _showRight, isRight: true),
        _fade(show: _showLeft, isRight: false),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FAB con spring physics + haptic — reemplaza FloatingActionButton genérico
// ─────────────────────────────────────────────────────────────────────────────

class _SpringFAB extends StatefulWidget {
  final VoidCallback onTap;
  const _SpringFAB({required this.onTap});

  @override
  State<_SpringFAB> createState() => _SpringFABState();
}

class _SpringFABState extends State<_SpringFAB>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  static const _spring = SpringDescription(
    mass: 0.8,
    stiffness: 300,
    damping: 20,
  );

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, value: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Acciones rapidas',
      button: true,
      child: GestureDetector(
      onTapDown: (_) {
        HapticFeedback.mediumImpact();
        _ctrl.animateWith(SpringSimulation(_spring, 0, 1, 10));
      },
      onTapUp: (_) {
        _ctrl.animateWith(SpringSimulation(_spring, 1, 0, -5));
        widget.onTap();
      },
      onTapCancel: () => _ctrl.animateWith(SpringSimulation(_spring, 1, 0, 0)),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) =>
            Transform.scale(scale: 1.0 - (_ctrl.value * 0.08), child: child),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 26,
              semanticLabel: 'Acciones rapidas'),
        ),
      ),
    ),
    );
  }
}
