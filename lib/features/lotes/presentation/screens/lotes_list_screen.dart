import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../providers/lotes_providers.dart';

class LotesListScreen extends ConsumerStatefulWidget {
  const LotesListScreen({super.key});

  @override
  ConsumerState<LotesListScreen> createState() => _LotesListScreenState();
}

class _LotesListScreenState extends ConsumerState<LotesListScreen> {
  String _selectedFilter = 'Todos';

  static const _filters = [
    'Todos',
    'Engorda',
    'Cria',
    'Ordena',
    'Cuarentena',
    'Otro',
  ];

  @override
  Widget build(BuildContext context) {
    final lotesAsync = ref.watch(allLotesProvider);
    final potrerosAsync = ref.watch(allPotrerosProvider);
    final countsAsync = ref.watch(loteCountsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Lotes y Potreros',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md)),
            onSelected: (value) {
              if (value == 'potreros') {
                context.push(Routes.potreros);
              } else if (value == 'croquis') {
                context.push(Routes.croquis);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'potreros',
                child: Row(
                  children: [
                    Icon(Icons.fence_rounded,
                        size: 20, color: AppColors.textSecondary),
                    SizedBox(width: 10),
                    Text('Gestionar Potreros',
                        style: TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 14)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'croquis',
                child: Row(
                  children: [
                    Icon(Icons.map_rounded,
                        size: 20, color: AppColors.textSecondary),
                    SizedBox(width: 10),
                    Text('Croquis del Rancho',
                        style: TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.s8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          // ── Filter chips ─────────────────────────────────────────────────
          Container(
            color: AppColors.bg,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedFilter = filter);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color:
                              isSelected ? AppColors.accent : Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.xxl),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          filter == 'Cria'
                              ? 'Cria'
                              : filter == 'Ordena'
                                  ? 'Ordena'
                                  : filter,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Container(height: 1, color: AppColors.border),

          // ── Lotes list ───────────────────────────────────────────────────
          Expanded(
            child: lotesAsync.when(
              loading: () => const SkeletonList(),
              error: (err, _) => ErrorRetryWidget(
                message: 'No se pudieron cargar los lotes.',
                onRetry: () => ref.invalidate(allLotesProvider),
              ),
              data: (lotes) {
                final potreros = potrerosAsync.valueOrNull ?? [];
                final counts = countsAsync.valueOrNull ?? {};

                final potrerosMap = {
                  for (final p in potreros) p.id: p,
                };

                final filtered = _selectedFilter == 'Todos'
                    ? lotes
                    : lotes
                        .where((l) =>
                            l.proposito.toLowerCase() ==
                            _selectedFilter.toLowerCase())
                        .toList();

                if (filtered.isEmpty) {
                  return _EmptyState(
                    hasFilter: _selectedFilter != 'Todos',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(
                      top: 12, bottom: 100, left: 16, right: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final lote = filtered[index];
                    final potrero = lote.potreroId != null
                        ? potrerosMap[lote.potreroId]
                        : null;
                    final count = counts[lote.id] ?? 0;

                    return _LoteCard(
                      lote: lote,
                      potrero: potrero,
                      animalCount: count,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        context.push(Routes.buildLoteDetail(lote.id));
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          context.push(Routes.addLote);
        },
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        elevation: 0,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Lote card
// ─────────────────────────────────────────────────────────────────────────────

class _LoteCard extends StatelessWidget {
  final Lote lote;
  final Potrero? potrero;
  final int animalCount;
  final VoidCallback onTap;

  const _LoteCard({
    required this.lote,
    required this.potrero,
    required this.animalCount,
    required this.onTap,
  });

  Color _parseLoteColor() {
    try {
      return Color(int.parse(lote.color, radix: 16));
    } catch (_) {
      return AppColors.accent;
    }
  }

  String _propositoLabel(String proposito) {
    switch (proposito.toLowerCase()) {
      case 'engorda':
        return 'Engorda';
      case 'cria':
        return 'Cria';
      case 'ordena':
        return 'Ordena';
      case 'cuarentena':
        return 'Cuarentena';
      case 'otro':
        return 'Otro';
      default:
        return proposito;
    }
  }

  Color _propositoColor(String proposito) {
    switch (proposito.toLowerCase()) {
      case 'engorda':
        return AppColors.saludVitamina;
      case 'cria':
        return AppColors.tipoVaca;
      case 'ordena':
        return AppColors.info;
      case 'cuarentena':
        return AppColors.danger;
      case 'otro':
        return AppColors.textTertiary;
      default:
        return AppColors.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loteColor = _parseLoteColor();
    final propColor = _propositoColor(lote.proposito);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Color dot
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: loteColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: loteColor.withValues(alpha: 0.4),
                  width: 2,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          lote.nombre,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: propColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          _propositoLabel(lote.proposito),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: propColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Row(
                    children: [
                      if (potrero != null) ...[
                        const Icon(Icons.fence_rounded,
                            size: 13, color: AppColors.textMuted),
                        const SizedBox(width: AppSpacing.s4),
                        Text(
                          potrero!.nombre,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                      ],
                      const Icon(Icons.pets_rounded,
                          size: 13, color: AppColors.textMuted),
                      const SizedBox(width: AppSpacing.s4),
                      Text(
                        '$animalCount animal${animalCount == 1 ? '' : 'es'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool hasFilter;
  const _EmptyState({required this.hasFilter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.xxl),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.accent,
                size: 30,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            Text(
              hasFilter ? 'Sin lotes en esta categoria' : 'Sin lotes creados',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasFilter
                  ? 'Prueba con otro filtro o crea un lote nuevo.'
                  : 'Crea tu primer lote para organizar tu ganado.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
