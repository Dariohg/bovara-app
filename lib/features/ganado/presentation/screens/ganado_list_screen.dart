import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../providers/ganado_list_provider.dart';
import '../widgets/ganado_list_tile.dart';

class GanadoListScreen extends ConsumerStatefulWidget {
  final String? initialFilter;

  const GanadoListScreen({super.key, this.initialFilter});

  @override
  ConsumerState<GanadoListScreen> createState() => _GanadoListScreenState();
}

class _GanadoListScreenState extends ConsumerState<GanadoListScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    if (widget.initialFilter != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(ganadoCategoryFilterProvider.notifier).state =
            widget.initialFilter;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allGanadoAsync = ref.watch(allGanadoProvider);
    final groupedGanado  = ref.watch(groupedGanadoProvider);
    final searchQuery    = ref.watch(ganadoSearchQueryProvider);
    final searchResults  = ref.watch(ganadoBySearchProvider);
    final currentStatus  = ref.watch(ganadoStatusFilterProvider);
    final currentCategory = ref.watch(ganadoCategoryFilterProvider);
    final statusNotifier  = ref.read(ganadoStatusFilterProvider.notifier);
    final categoryNotifier = ref.read(ganadoCategoryFilterProvider.notifier);

    final isSearching = searchQuery.isNotEmpty;

    const sectionOrder = ['Toros', 'Vacas', 'Toritos y Becerros', 'Becerras'];
    const filterTags   = ['Vacas', 'Becerras', 'Toros', 'Becerros'];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Inventario',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        elevation: 0,
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Filtrar por estado',
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _statusColor(currentStatus).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: _statusColor(currentStatus).withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: BoxDecoration(
                      color: _statusColor(currentStatus),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _statusLabel(currentStatus),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(currentStatus),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(Icons.keyboard_arrow_down_rounded,
                      size: 14, color: _statusColor(currentStatus)),
                ],
              ),
            ),
            onSelected: (val) => statusNotifier.state = val,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            itemBuilder: (_) => [
              _statusMenuItem('activo',  'Activos',  AppColors.accent),
              _statusMenuItem('vendido', 'Vendidos', AppColors.warning),
              _statusMenuItem('muerto',  'Muertos',  AppColors.danger),
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          // ── Buscador + filtros ─────────────────────────────────────────────
          Container(
            color: AppColors.bg,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Buscador con botón limpiar
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) =>
                        ref.read(ganadoSearchQueryProvider.notifier).state = v,
                    style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Buscar en $currentStatus…',
                      hintStyle: const TextStyle(
                          color: AppColors.textMuted, fontSize: 14),
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.textMuted, size: 20,
                          semanticLabel: 'Buscar'),
                      suffixIcon: isSearching
                          ? GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _searchCtrl.clear();
                                ref.read(ganadoSearchQueryProvider.notifier).state = '';
                              },
                              child: const Icon(Icons.close_rounded,
                                  color: AppColors.textMuted, size: 18,
                                  semanticLabel: 'Limpiar búsqueda'),
                            )
                          : null,
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 4),
                    ),
                  ),
                ),

                // Chips — solo cuando no hay búsqueda activa
                if (!isSearching) ...[
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _CategoryChip(
                          label: 'Todos',
                          isSelected: currentCategory == null,
                          onTap: () => categoryNotifier.state = null,
                        ),
                        const SizedBox(width: 8),
                        ...filterTags.map((tag) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _CategoryChip(
                            label: tag,
                            isSelected: currentCategory == tag,
                            onTap: () {
                              categoryNotifier.state =
                                  currentCategory == tag ? null : tag;
                            },
                          ),
                        )),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          Container(height: 1, color: AppColors.border),

          // ── Resultados ─────────────────────────────────────────────────────
          Expanded(
            child: allGanadoAsync.isLoading
                ? const SkeletonList(count: 8)
                : allGanadoAsync.hasError
                    ? ErrorRetryWidget(
                        message: 'No se pudo cargar el inventario.',
                        onRetry: () => ref.invalidate(allGanadoProvider),
                      )
                    : isSearching
                ? _buildSearchResults(context, searchResults)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100, top: 12),
                    itemCount: sectionOrder.length,
                    itemBuilder: (context, index) {
                      final sectionTitle = sectionOrder[index];
                      final animals = groupedGanado[sectionTitle] ?? [];
                      if (animals.isEmpty) return const SizedBox.shrink();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                            child: Row(
                              children: [
                                Text(
                                  sectionTitle,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textTertiary,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: AppColors.border,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${animals.length}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...animals.map((animal) => GanadoListTile(
                            key: ValueKey(animal.id),
                            ganado: animal,
                            onTap: () => context.push(
                                Routes.buildGanadoDetail(animal.id)),
                          )),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _SpringFAB(
        onTap: () => context.push(Routes.addGanado),
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, List<GanadoData> results) {
    if (results.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 40, color: AppColors.textDisabled),
            SizedBox(height: 12),
            Text(
              'Sin resultados',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textTertiary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Intenta con otro nombre o arete',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100, top: 12),
      itemCount: results.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              '${results.length} resultado${results.length == 1 ? '' : 's'}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textTertiary,
                letterSpacing: 0.4,
              ),
            ),
          );
        }
        final animal = results[index - 1];
        return GanadoListTile(
          key: ValueKey(animal.id),
          ganado: animal,
          onTap: () => context.push(Routes.buildGanadoDetail(animal.id)),
        );
      },
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'activo':  return AppColors.accent;
      case 'vendido': return AppColors.warning;
      case 'muerto':  return AppColors.danger;
      default:        return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'activo':  return 'Activos';
      case 'vendido': return 'Vendidos';
      case 'muerto':  return 'Muertos';
      default:        return status;
    }
  }

  PopupMenuItem<String> _statusMenuItem(
      String value, String label, Color color) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 14)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Chip de categoría
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accent
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.accent
                : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FAB con spring physics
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

  static const _spring = SpringDescription(mass: 0.8, stiffness: 300, damping: 20);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    HapticFeedback.mediumImpact();
    _ctrl.animateWith(SpringSimulation(_spring, _ctrl.value, 1, 0));
  }

  void _up(TapUpDetails _) {
    _ctrl.animateWith(SpringSimulation(_spring, _ctrl.value, 0, 0));
    widget.onTap();
  }

  void _cancel() =>
      _ctrl.animateWith(SpringSimulation(_spring, _ctrl.value, 0, 0));

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Agregar nuevo animal',
      button: true,
      child: GestureDetector(
        onTapDown: _down,
        onTapUp: _up,
        onTapCancel: _cancel,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) => Transform.scale(
            scale: 1.0 - (_ctrl.value * 0.08),
            child: child,
          ),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 26,
                semanticLabel: 'Agregar nuevo animal'),
          ),
        ),
      ),
    );
  }
}
