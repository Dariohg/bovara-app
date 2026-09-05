import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/comparador_providers.dart';
import '../widgets/animal_selector_widget.dart';
import '../widgets/comparison_header.dart';
import '../widgets/comparison_stats_table.dart';
import '../widgets/milk_comparison_chart.dart';
import '../widgets/weight_comparison_chart.dart';

class ComparadorScreen extends ConsumerWidget {
  const ComparadorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIds = ref.watch(selectedAnimalsProvider);
    final comparadorAsync = ref.watch(comparadorDataProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Comparar Animales',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          if (selectedIds.isNotEmpty)
            IconButton(
              onPressed: () => showAnimalSelectorSheet(context, ref),
              icon: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.swap_horiz_rounded,
                      size: 16,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      'Cambiar (${selectedIds.length})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(width: AppSpacing.s8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: selectedIds.isEmpty
          ? _buildEmptyState(context, ref)
          : comparadorAsync.when(
              data: (data) {
                if (data == null) return _buildEmptyState(context, ref);
                return _buildComparison(context, ref, data);
              },
              loading: () => Center(
                child: Semantics(
                  label: 'Cargando',
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                    strokeWidth: 2,
                  ),
                ),
              ),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 40,
                      color: AppColors.danger,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    const Text(
                      'Error al cargar datos',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      error.toString(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextButton(
                      onPressed: () => ref.invalidate(comparadorDataProvider),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.xxl),
              ),
              child: const Icon(
                Icons.compare_arrows_rounded,
                color: AppColors.accent,
                size: 36,
              ),
            ),
            const SizedBox(height: AppSpacing.s20),
            const Text(
              'Compara tus animales',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            const Text(
              'Selecciona hasta 3 animales para comparar sus pesos, producción, datos de salud y más.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textTertiary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => showAnimalSelectorSheet(context, ref),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'Seleccionar animales',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparison(
    BuildContext context,
    WidgetRef ref,
    ComparadorData data,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con avatares
          ComparisonHeader(animals: data.animals),
          const SizedBox(height: AppSpacing.s16),

          // Tabla de datos generales
          ComparisonStatsTable(animals: data.animals),
          const SizedBox(height: AppSpacing.s16),

          // Gráfica de peso
          WeightComparisonChart(animals: data.animals),
          const SizedBox(height: AppSpacing.s16),

          // Gráfica de producción lechera (solo si aplica)
          if (data.hasProduccion)
            MilkComparisonChart(animals: data.animals),

          if (data.hasProduccion) const SizedBox(height: AppSpacing.s16),

          // Espacio inferior para scroll cómodo
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }
}
