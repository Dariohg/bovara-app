import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../data/calendario_event.dart';
import '../providers/calendario_provider.dart';
import '../widgets/calendario_grid.dart';
import '../widgets/evento_tile.dart';

class CalendarioScreen extends ConsumerWidget {
  const CalendarioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(calendarioMesProvider);
    final diaSeleccionado = ref.watch(calendarioDiaProvider);
    final eventosAsync = ref.watch(calendarioEventosProvider);
    final eventosPorDia = ref.watch(eventosPorDiaProvider);
    final eventosDia = ref.watch(eventosDiaProvider);
    final filtrosActivos = ref.watch(calendarioFiltrosProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ──────────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppColors.bg,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              tooltip: 'Regresar',
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 22,
              ),
              onPressed: () => context.pop(),
            ),
            title: const Text(
              'Calendario',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            actions: [
              // Boton "Hoy"
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  final hoy = DateTime.now();
                  ref.read(calendarioMesProvider.notifier).state =
                      DateTime(hoy.year, hoy.month);
                  ref.read(calendarioDiaProvider.notifier).state = hoy;
                },
                child: const Text(
                  'Hoy',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s4),
            ],
          ),

          // ── Contenido ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.s4),

                // Navegacion de mes
                _MonthNavigator(
                  mes: mes,
                  onPrevious: () {
                    HapticFeedback.selectionClick();
                    ref.read(calendarioMesProvider.notifier).state =
                        DateTime(mes.year, mes.month - 1);
                    ref.read(calendarioDiaProvider.notifier).state = null;
                  },
                  onNext: () {
                    HapticFeedback.selectionClick();
                    ref.read(calendarioMesProvider.notifier).state =
                        DateTime(mes.year, mes.month + 1);
                    ref.read(calendarioDiaProvider.notifier).state = null;
                  },
                ),
                const SizedBox(height: AppSpacing.s12),

                // Calendario grid
                eventosAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SkeletonCard(),
                  ),
                  error: (_, __) => ErrorRetryWidget(
                    message: 'No se pudieron cargar los eventos.',
                    onRetry: () =>
                        ref.invalidate(calendarioEventosProvider),
                  ),
                  data: (_) => CalendarioGrid(
                    mes: mes,
                    diaSeleccionado: diaSeleccionado,
                    eventosPorDia: eventosPorDia,
                    onDiaTap: (fecha) {
                      ref.read(calendarioDiaProvider.notifier).state = fecha;
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),

                // Leyenda / Filtros de categorias
                _CategoriaFilters(
                  filtrosActivos: filtrosActivos,
                  onToggle: (cat) {
                    HapticFeedback.selectionClick();
                    final current =
                        ref.read(calendarioFiltrosProvider) ?? {};
                    final updated = Set<EventoCategoria>.from(current);
                    if (updated.contains(cat)) {
                      updated.remove(cat);
                    } else {
                      updated.add(cat);
                    }
                    ref.read(calendarioFiltrosProvider.notifier).state =
                        updated.isEmpty ? null : updated;
                  },
                  onClearAll: () {
                    ref.read(calendarioFiltrosProvider.notifier).state =
                        null;
                  },
                ),
                const SizedBox(height: AppSpacing.s20),

                // Eventos del dia seleccionado
                _EventosDiaSection(
                  diaSeleccionado: diaSeleccionado,
                  eventos: eventosDia,
                  onEventoTap: (evento) {
                    if (evento.ganadoId != null) {
                      context.push(
                        Routes.buildGanadoDetail(evento.ganadoId!),
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Navegador de mes
// ─────────────────────────────────────────────────────────────────────────────

class _MonthNavigator extends StatelessWidget {
  final DateTime mes;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthNavigator({
    required this.mes,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final label = DateFormat('MMMM yyyy', 'es_MX').format(mes);
    final capitalLabel = '${label[0].toUpperCase()}${label.substring(1)}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _NavButton(
            icon: Icons.chevron_left_rounded,
            onTap: onPrevious,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              capitalLabel,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          _NavButton(
            icon: Icons.chevron_right_rounded,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 22, color: AppColors.textSecondary),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filtros de categoria (chips scrollables)
// ─────────────────────────────────────────────────────────────────────────────

class _CategoriaFilters extends StatelessWidget {
  final Set<EventoCategoria>? filtrosActivos;
  final ValueChanged<EventoCategoria> onToggle;
  final VoidCallback onClearAll;

  const _CategoriaFilters({
    required this.filtrosActivos,
    required this.onToggle,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final hasFiltros = filtrosActivos != null && filtrosActivos!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Text(
                'Categorias',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textTertiary,
                  letterSpacing: 0.3,
                ),
              ),
              if (hasFiltros) ...[
                const SizedBox(width: AppSpacing.s8),
                GestureDetector(
                  onTap: onClearAll,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                    ),
                    child: const Text(
                      'Limpiar',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: EventoCategoria.values.map((cat) {
              final selected = filtrosActivos?.contains(cat) ?? false;
              final color = CalendarioEvent.categoriaColor(cat);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onToggle(cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? color : Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      border: Border.all(
                        color: selected ? color : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white
                                : color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          CalendarioEvent.categoriaDisplayName(cat),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Seccion de eventos del dia
// ─────────────────────────────────────────────────────────────────────────────

class _EventosDiaSection extends StatelessWidget {
  final DateTime? diaSeleccionado;
  final List<CalendarioEvent> eventos;
  final ValueChanged<CalendarioEvent> onEventoTap;

  const _EventosDiaSection({
    required this.diaSeleccionado,
    required this.eventos,
    required this.onEventoTap,
  });

  @override
  Widget build(BuildContext context) {
    // Si no hay dia seleccionado, mostrar hint
    if (diaSeleccionado == null) {
      return _buildHint('Selecciona un dia para ver sus eventos');
    }

    final label = DateFormat('EEEE d', 'es_MX').format(diaSeleccionado!);
    final capitalLabel = '${label[0].toUpperCase()}${label.substring(1)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                capitalLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                ),
                child: Text(
                  '${eventos.length}',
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
        const SizedBox(height: 10),

        // Lista de eventos o empty state
        if (eventos.isEmpty)
          _buildEmptyDay()
        else
          ...eventos.map((e) => EventoTile(
                evento: e,
                onTap: e.ganadoId != null ? () => onEventoTap(e) : null,
              )),
      ],
    );
  }

  Widget _buildHint(String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 40),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.touch_app_rounded,
                size: 26,
                color: AppColors.accent.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textMuted,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyDay() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Icon(
              Icons.event_available_rounded,
              size: 32,
              color: AppColors.textDisabled.withValues(alpha: 0.6),
            ),
            const SizedBox(height: AppSpacing.s8),
            const Text(
              'Sin eventos este dia',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
