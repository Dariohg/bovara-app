import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/dashboard_leche_provider.dart';

// =============================================================================
// Dashboard Produccion Lechera del Hato
// =============================================================================

class DashboardLecheScreen extends ConsumerWidget {
  const DashboardLecheScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(dashboardLecheProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Produccion Lechera',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          // Period selector
          _PeriodoSelector(),

          // Content
          Expanded(
            child: dataAsync.when(
              loading: () => Center(
                child: Semantics(
                  label: 'Cargando',
                  child: CircularProgressIndicator(
                    color: AppColors.info,
                    strokeWidth: 2,
                  ),
                ),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          size: 48, color: AppColors.textMuted),
                      const SizedBox(height: AppSpacing.s12),
                      Text(
                        'Error al cargar datos',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      TextButton(
                        onPressed: () => ref.invalidate(dashboardLecheProvider),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (data) {
                if (data.totalRegistros == 0) {
                  return _EmptyState();
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // KPI cards
                      _KpiGrid(data: data),
                      const SizedBox(height: AppSpacing.s20),

                      // Production chart
                      _ProductionChart(data: data, ref: ref),
                      const SizedBox(height: AppSpacing.s20),

                      // Ranking
                      _RankingSection(ranking: data.ranking),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Period Selector
// =============================================================================

class _PeriodoSelector extends ConsumerWidget {
  static const _labels = <PeriodoLeche, String>{
    PeriodoLeche.semana: 'Semana',
    PeriodoLeche.mes: 'Mes',
    PeriodoLeche.trimestre: 'Trimestre',
    PeriodoLeche.ano: 'Ano',
    PeriodoLeche.todo: 'Todo',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(periodoLecheProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: PeriodoLeche.values.map((periodo) {
            final isSelected = periodo == selected;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(_labels[periodo]!),
                selected: isSelected,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  ref.read(periodoLecheProvider.notifier).state = periodo;
                },
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.info.withValues(alpha: 0.12),
                side: BorderSide(
                  color: isSelected ? AppColors.info : AppColors.border,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.info : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// =============================================================================
// Empty State
// =============================================================================

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.xxl),
              ),
              child: const Icon(
                Icons.water_drop_outlined,
                size: 32,
                color: AppColors.info,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            const Text(
              'No hay registros de produccion\nlechera en este periodo',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            const Text(
              'Registra ordenas desde el perfil de cada vaca',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// KPI Grid (2x2)
// =============================================================================

class _KpiGrid extends StatelessWidget {
  final DashboardLecheData data;
  const _KpiGrid({required this.data});

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat('#,##0.#', 'es_MX');
    final nf0 = NumberFormat('#,##0', 'es_MX');

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                icon: Icons.water_drop_rounded,
                iconColor: AppColors.info,
                value: nf.format(data.totalLitros),
                unit: 'L',
                label: 'Litros totales',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                icon: Icons.pets_rounded,
                iconColor: AppColors.tipoVaca,
                value: nf0.format(data.vacasEnOrdena),
                unit: '',
                label: 'Vacas en ordena',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                icon: Icons.trending_up_rounded,
                iconColor: AppColors.accent,
                value: nf.format(data.promedioPorVaca),
                unit: 'L',
                label: 'Promedio/vaca',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                icon: Icons.calendar_today_rounded,
                iconColor: AppColors.saludVitamina,
                value: nf.format(data.promedioDiario),
                unit: 'L',
                label: 'Promedio diario',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String unit;
  final String label;

  const _KpiCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.unit,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 3),
                Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Production Chart
// =============================================================================

class _ProductionChart extends StatelessWidget {
  final DashboardLecheData data;
  final WidgetRef ref;

  const _ProductionChart({required this.data, required this.ref});

  @override
  Widget build(BuildContext context) {
    final periodo = ref.watch(periodoLecheProvider);
    final useDiario = periodo == PeriodoLeche.semana ||
        periodo == PeriodoLeche.mes;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tendencia de produccion',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            useDiario ? 'Produccion diaria' : 'Produccion mensual',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          SizedBox(
            height: 220,
            child: useDiario
                ? _buildLineChart(context)
                : _buildBarChart(context),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(BuildContext context) {
    final diaria = data.produccionDiaria;
    if (diaria.length < 2) {
      return _ChartNoData();
    }

    final spots = diaria
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.litros))
        .toList();

    final maxY = diaria.map((e) => e.litros).reduce(math.max) * 1.2;
    final clampedMaxY = maxY <= 0 ? 1.0 : maxY;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: clampedMaxY / 4,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.border.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: clampedMaxY / 4,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= diaria.length) {
                  return const SizedBox.shrink();
                }
                final step = math.max(1, (diaria.length / 5).ceil());
                if (index != 0 &&
                    index != diaria.length - 1 &&
                    index % step != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat('d/M', 'es_MX').format(diaria[index].fecha),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: clampedMaxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.info,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(show: spots.length < 15),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.info.withValues(alpha: 0.2),
                  AppColors.info.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: AppColors.info,
            tooltipRoundedRadius: 10,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final index = spot.x.toInt();
                if (index < 0 || index >= diaria.length) return null;
                final item = diaria[index];
                final dateStr = DateFormat('d MMM', 'es_MX').format(item.fecha);
                return LineTooltipItem(
                  '${NumberFormat('#,##0.0', 'es_MX').format(item.litros)} L\n',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  children: [
                    TextSpan(
                      text: dateStr,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
          ),
          getTouchedSpotIndicator:
              (LineChartBarData barData, List<int> spotIndexes) {
            return spotIndexes.map((spotIndex) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: AppColors.info.withValues(alpha: 0.4),
                  dashArray: [4, 4],
                ),
                FlDotData(
                  getDotPainter: (_, __, ___, ____) {
                    return FlDotCirclePainter(
                      radius: 5,
                      color: Colors.white,
                      strokeWidth: 2.5,
                      strokeColor: AppColors.info,
                    );
                  },
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }

  Widget _buildBarChart(BuildContext context) {
    final mensual = data.produccionMensual;
    if (mensual.isEmpty) {
      return _ChartNoData();
    }

    final maxY = mensual.map((e) => e.litros).reduce(math.max) * 1.2;
    final clampedMaxY = maxY <= 0 ? 1.0 : maxY;

    final monthNames = [
      '', 'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
    ];

    String formatMesLabel(String mesStr) {
      // mesStr is "YYYY-MM"
      final parts = mesStr.split('-');
      if (parts.length == 2) {
        final monthNum = int.tryParse(parts[1]) ?? 0;
        if (monthNum >= 1 && monthNum <= 12) {
          return monthNames[monthNum];
        }
      }
      return mesStr;
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: clampedMaxY,
        barGroups: mensual.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.litros,
                color: AppColors.info,
                width: mensual.length > 8 ? 12 : 20,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: clampedMaxY / 4,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.border.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: clampedMaxY / 4,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= mensual.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    formatMesLabel(mensual[index].mes),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: AppColors.info,
            tooltipRoundedRadius: 10,
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final mesLabel = formatMesLabel(mensual[group.x].mes);
              return BarTooltipItem(
                '${NumberFormat('#,##0.0', 'es_MX').format(rod.toY)} L\n',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                children: [
                  TextSpan(
                    text: mesLabel,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChartNoData extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Sin datos suficientes para graficar',
        style: TextStyle(
          fontSize: 13,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

// =============================================================================
// Ranking Section
// =============================================================================

class _RankingSection extends StatelessWidget {
  final List<RankingVaca> ranking;
  const _RankingSection({required this.ranking});

  @override
  Widget build(BuildContext context) {
    if (ranking.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFFFC107).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                size: 16,
                color: Color(0xFFFF8F00),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            const Text(
              'Ranking de vacas',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        ...ranking.asMap().entries.map((entry) {
          final index = entry.key;
          final vaca = entry.value;
          return _RankingItem(
            position: index + 1,
            vaca: vaca,
          );
        }),
      ],
    );
  }
}

class _RankingItem extends StatelessWidget {
  final int position;
  final RankingVaca vaca;

  const _RankingItem({
    required this.position,
    required this.vaca,
  });

  Color _medalColor() {
    switch (position) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat('#,##0.#', 'es_MX');
    final isMedal = position <= 3;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(Routes.buildGanadoDetail(vaca.ganadoId)),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                // Position badge
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isMedal
                        ? _medalColor().withValues(alpha: 0.15)
                        : AppColors.surfaceSub,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isMedal
                        ? Icon(
                            Icons.emoji_events_rounded,
                            size: 16,
                            color: _medalColor(),
                          )
                        : Text(
                            '$position',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textTertiary,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),

                // Name and details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vaca.nombre,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${vaca.registros} ordenas - Prom. ${nf.format(vaca.promedioDiario)} L/ordena',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Total litros
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${nf.format(vaca.totalLitros)} L',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.info,
                      ),
                    ),
                    const Text(
                      'total',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: AppSpacing.s4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
