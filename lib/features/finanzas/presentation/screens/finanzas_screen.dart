import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../domain/finanzas_constants.dart';
import '../providers/finanzas_providers.dart';

class FinanzasScreen extends ConsumerWidget {
  const FinanzasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Finanzas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Historial completo',
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
            onPressed: () => context.push(Routes.finanzasHistorial),
          ),
          const SizedBox(width: AppSpacing.s8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _PeriodoSelector(),
            SizedBox(height: AppSpacing.s16),
            _StatCardsGrid(),
            SizedBox(height: AppSpacing.s24),
            _ChartSection(),
            SizedBox(height: AppSpacing.s24),
            _UltimosMovimientosSection(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          context.push(Routes.finanzasAgregar);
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
// Periodo selector
// ─────────────────────────────────────────────────────────────────────────────

class _PeriodoSelector extends ConsumerWidget {
  const _PeriodoSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(finanzasPeriodoProvider);

    return Row(
      children: FinanzasPeriodo.values.map((p) {
        final isSelected = p == selected;
        final label = switch (p) {
          FinanzasPeriodo.mes => 'Mes',
          FinanzasPeriodo.trimestre => 'Trimestre',
          FinanzasPeriodo.anio => 'Anio',
          FinanzasPeriodo.todo => 'Todo',
        };

        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (_) {
              HapticFeedback.lightImpact();
              ref.read(finanzasPeriodoProvider.notifier).state = p;
            },
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            selectedColor: AppColors.accent,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            side: BorderSide(
              color: isSelected ? AppColors.accent : AppColors.border,
            ),
            visualDensity: VisualDensity.compact,
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stat Cards 2x2
// ─────────────────────────────────────────────────────────────────────────────

class _StatCardsGrid extends ConsumerWidget {
  const _StatCardsGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumenAsync = ref.watch(finanzasResumenProvider);

    return resumenAsync.when(
      loading: () => const SkeletonCard(),
      error: (_, __) => ErrorRetryWidget(
        message: 'No se pudo cargar el resumen financiero.',
        onRetry: () => ref.invalidate(finanzasResumenProvider),
      ),
      data: (resumen) {
        final balanceColor =
            resumen.balance >= 0 ? AppColors.accent : AppColors.danger;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Ingresos',
                    value: currencyCompact.format(resumen.totalIngresos),
                    icon: Icons.trending_up_rounded,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    title: 'Gastos',
                    value: currencyCompact.format(resumen.totalGastos),
                    icon: Icons.trending_down_rounded,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Balance',
                    value: currencyCompact.format(resumen.balance),
                    icon: Icons.account_balance_wallet_rounded,
                    color: balanceColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    title: 'Ventas realizadas',
                    value: '${resumen.ventasCount}',
                    icon: Icons.storefront_rounded,
                    color: AppColors.info,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bar Chart: Ingresos vs Gastos mensuales
// ─────────────────────────────────────────────────────────────────────────────

class _ChartSection extends ConsumerWidget {
  const _ChartSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chartAsync = ref.watch(finanzasChartDataProvider);

    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ingresos vs Gastos',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Row(
            children: [
              _LegendDot(color: AppColors.accent, label: 'Ingresos'),
              const SizedBox(width: AppSpacing.s16),
              _LegendDot(color: AppColors.danger, label: 'Gastos'),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          chartAsync.when(
            loading: () => SizedBox(
              height: 200,
              child: Center(child: Semantics(label: 'Cargando', child: CircularProgressIndicator())),
            ),
            error: (_, __) => const SizedBox(
              height: 200,
              child: Center(
                child: Text(
                  'Error al cargar la grafica',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
            data: (data) {
              if (data.isEmpty) {
                return const SizedBox(
                  height: 200,
                  child: Center(
                    child: Text(
                      'Sin datos en este periodo',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }
              return _FinanzasBarChart(data: data);
            },
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.s4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textTertiary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _FinanzasBarChart extends StatelessWidget {
  final List<MonthlyFinanceData> data;

  const _FinanzasBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    double maxValue = 0;
    for (final d in data) {
      maxValue = math.max(maxValue, math.max(d.ingresos, d.gastos));
    }
    if (maxValue == 0) maxValue = 1000;

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxValue * 1.2,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipRoundedRadius: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final label = rodIndex == 0 ? 'Ingresos' : 'Gastos';
                final fmt = NumberFormat.currency(
                  symbol: '\$',
                  decimalDigits: 0,
                  locale: 'es_MX',
                );
                return BarTooltipItem(
                  '$label\n${fmt.format(rod.toY)}',
                  const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, _) {
                  if (value == 0) return const SizedBox.shrink();
                  final fmt = NumberFormat.compact(locale: 'es_MX');
                  return Text(
                    '\$${fmt.format(value)}',
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.textMuted,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    data[index].label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textTertiary,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(
            show: true,
            drawVerticalLine: false,
          ),
          barGroups: List.generate(data.length, (i) {
            final d = data[i];
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: d.ingresos,
                  color: AppColors.accent,
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
                BarChartRodData(
                  toY: d.gastos,
                  color: AppColors.danger,
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ultimos movimientos
// ─────────────────────────────────────────────────────────────────────────────

class _UltimosMovimientosSection extends ConsumerWidget {
  const _UltimosMovimientosSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(finanzasHistorialProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Ultimos movimientos',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            GestureDetector(
              onTap: () => context.push(Routes.finanzasHistorial),
              child: const Text(
                'Ver todo',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  size: 40,
                  color: AppColors.textDisabled,
                ),
                SizedBox(height: AppSpacing.s8),
                Text(
                  'Sin movimientos en este periodo',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          )
        else
          ...items.take(5).map((item) => _MovimientoListTile(item: item)),
      ],
    );
  }
}

class _MovimientoListTile extends StatelessWidget {
  final FinanzasHistorialItem item;

  const _MovimientoListTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isIngreso = item.tipo == 'ingreso';
    final color = isIngreso ? AppColors.accent : AppColors.danger;
    final sign = isIngreso ? '+' : '-';
    final icon = iconoCategoria(item.categoria);
    final catColor = colorCategoria(item.categoria);
    final dateStr = DateFormat('dd/MM/yyyy', 'es_MX').format(item.fecha);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 20, color: catColor),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.descripcion,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${nombreCategoria(item.categoria)} - $dateStr',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Text(
            '$sign${currencyFull.format(item.monto)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}
