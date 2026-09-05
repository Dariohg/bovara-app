import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/theme/app_theme.dart';

enum _MilkChartDetailMode { auto, daily, weekly, monthly }

extension on _MilkChartDetailMode {
  String get label {
    switch (this) {
      case _MilkChartDetailMode.auto:
        return 'Auto';
      case _MilkChartDetailMode.daily:
        return 'Diario';
      case _MilkChartDetailMode.weekly:
        return 'Semanal';
      case _MilkChartDetailMode.monthly:
        return 'Mensual';
    }
  }
}

class MilkChartWidget extends StatefulWidget {
  final List<ProduccionLecheData> registros;

  const MilkChartWidget({super.key, required this.registros});

  @override
  State<MilkChartWidget> createState() => _MilkChartWidgetState();
}

class _MilkChartWidgetState extends State<MilkChartWidget> {
  static const int _maxAutoPoints = 45;
  static const int _maxDailyPoints = 90;

  _MilkChartDetailMode _mode = _MilkChartDetailMode.auto;

  @override
  Widget build(BuildContext context) {
    if (widget.registros.length < 2) {
      return const Center(child: Text('Datos insuficientes'));
    }

    final sorted = List<ProduccionLecheData>.from(widget.registros)
      ..sort((a, b) => a.fecha.compareTo(b.fecha));

    final dailySeries = _aggregateDaily(sorted);
    final displaySeries = _buildDisplaySeries(dailySeries, _mode);

    if (displaySeries.length < 2) {
      return const Center(child: Text('Datos insuficientes'));
    }

    final spots = displaySeries
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.valueLitros))
        .toList();

    final maxVisible = displaySeries
        .map((e) => e.valueLitros)
        .reduce((a, b) => a > b ? a : b);
    final maxY = maxVisible <= 0 ? 1.0 : maxVisible * 1.25;
    final promedioDiario =
        dailySeries.map((e) => e.valueLitros).reduce((a, b) => a + b) /
        dailySeries.length;

    const mainColor = AppColors.tipoToro;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 20, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Producción de Leche',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Promedio diario: ${NumberFormat('#,##0.0', 'es_MX').format(promedioDiario)} L',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (displaySeries.length < dailySeries.length)
                    Text(
                      'Vista resumida: ${dailySeries.length} días en ${displaySeries.length} puntos',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tipoToro.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.water_drop,
                      size: 14,
                      color: AppColors.tipoToro,
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      'Máx visible: ${NumberFormat('#,##0.0', 'es_MX').format(maxVisible)} L',
                      style: const TextStyle(
                        color: AppColors.tipoToro,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _MilkChartDetailMode.values.map((mode) {
                final selected = _mode == mode;
                return ChoiceChip(
                  label: Text(mode.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _mode = mode),
                  visualDensity: VisualDensity.compact,
                  selectedColor: const Color(
                    0xFF1565C0,
                  ).withValues(alpha: 0.16),
                  labelStyle: TextStyle(
                    color: selected
                        ? AppColors.tipoToro
                        : AppColors.textTertiary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= displaySeries.length) {
                          return const SizedBox.shrink();
                        }

                        final step = math.max(
                          1,
                          (displaySeries.length / 4).ceil(),
                        );
                        final shouldShow =
                            index == 0 ||
                            index == displaySeries.length - 1 ||
                            index % step == 0;
                        if (!shouldShow) return const SizedBox.shrink();

                        final item = displaySeries[index];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            DateFormat('d/M', 'es_MX').format(item.fechaFin),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (displaySeries.length - 1).toDouble(),
                minY: 0,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: mainColor,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    shadow: const Shadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 4),
                    ),
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          mainColor.withValues(alpha: 0.3),
                          mainColor.withValues(alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: AppColors.tipoToro,
                    tooltipRoundedRadius: 12,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    tooltipPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    tooltipMargin: 8,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.toInt();
                        final point = displaySeries[index];

                        final title = point.isGrouped
                            ? '${NumberFormat('#,##0.0', 'es_MX').format(point.valueLitros)} L prom.'
                            : '${NumberFormat('#,##0.0', 'es_MX').format(point.valueLitros)} L';
                        final subtitle = _tooltipSubtitle(point, _mode);

                        return LineTooltipItem(
                          '$title\n',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: subtitle,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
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
                            const FlLine(
                              color: AppColors.tipoToro,
                              dashArray: [4, 4],
                            ),
                            FlDotData(
                              getDotPainter: (_, __, ___, ____) {
                                return FlDotCirclePainter(
                                  radius: 6,
                                  color: Colors.white,
                                  strokeWidth: 3,
                                  strokeColor: AppColors.tipoToro,
                                );
                              },
                            ),
                          );
                        }).toList();
                      },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_ChartPoint> _buildDisplaySeries(
    List<_ChartPoint> daily,
    _MilkChartDetailMode mode,
  ) {
    switch (mode) {
      case _MilkChartDetailMode.auto:
        return _bucketSeries(daily, _maxAutoPoints);
      case _MilkChartDetailMode.daily:
        if (daily.length <= _maxDailyPoints) return daily;
        return _bucketSeries(daily, _maxDailyPoints);
      case _MilkChartDetailMode.weekly:
        return _aggregateWeekly(daily);
      case _MilkChartDetailMode.monthly:
        return _aggregateMonthly(daily);
    }
  }
}

List<_ChartPoint> _aggregateDaily(List<ProduccionLecheData> data) {
  final grouped = <DateTime, List<ProduccionLecheData>>{};
  for (final row in data) {
    final day = _dayOnly(row.fecha);
    grouped.putIfAbsent(day, () => <ProduccionLecheData>[]).add(row);
  }

  final entries = grouped.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  return entries.map((entry) {
    final total = entry.value.fold<double>(0, (sum, r) => sum + r.litros);
    return _ChartPoint(
      fechaInicio: entry.key,
      fechaFin: entry.key,
      valueLitros: total,
      registros: entry.value.length,
    );
  }).toList();
}

List<_ChartPoint> _aggregateWeekly(List<_ChartPoint> daily) {
  final grouped = <DateTime, List<_ChartPoint>>{};
  for (final point in daily) {
    final start = _weekStart(point.fechaInicio);
    grouped.putIfAbsent(start, () => <_ChartPoint>[]).add(point);
  }

  final entries = grouped.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  return entries.map((entry) {
    final points = entry.value
      ..sort((a, b) => a.fechaInicio.compareTo(b.fechaInicio));
    final total = points.fold<double>(0, (sum, p) => sum + p.valueLitros);
    final avg = total / points.length;
    return _ChartPoint(
      fechaInicio: points.first.fechaInicio,
      fechaFin: points.last.fechaFin,
      valueLitros: avg,
      registros: points.fold<int>(0, (sum, p) => sum + p.registros),
    );
  }).toList();
}

List<_ChartPoint> _aggregateMonthly(List<_ChartPoint> daily) {
  final grouped = <String, List<_ChartPoint>>{};
  for (final point in daily) {
    final key =
        '${point.fechaInicio.year}-${point.fechaInicio.month.toString().padLeft(2, '0')}';
    grouped.putIfAbsent(key, () => <_ChartPoint>[]).add(point);
  }

  final entries = grouped.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  return entries.map((entry) {
    final points = entry.value
      ..sort((a, b) => a.fechaInicio.compareTo(b.fechaInicio));
    final total = points.fold<double>(0, (sum, p) => sum + p.valueLitros);
    final avg = total / points.length;
    return _ChartPoint(
      fechaInicio: points.first.fechaInicio,
      fechaFin: points.last.fechaFin,
      valueLitros: avg,
      registros: points.fold<int>(0, (sum, p) => sum + p.registros),
    );
  }).toList();
}

List<_ChartPoint> _bucketSeries(List<_ChartPoint> points, int maxPoints) {
  if (points.length <= maxPoints) return points;

  final bucketSize = (points.length / maxPoints).ceil();
  final result = <_ChartPoint>[];

  for (var i = 0; i < points.length; i += bucketSize) {
    final end = math.min(i + bucketSize, points.length);
    final bucket = points.sublist(i, end);
    final total = bucket.fold<double>(0, (sum, p) => sum + p.valueLitros);
    final avg = total / bucket.length;

    result.add(
      _ChartPoint(
        fechaInicio: bucket.first.fechaInicio,
        fechaFin: bucket.last.fechaFin,
        valueLitros: avg,
        registros: bucket.fold<int>(0, (sum, p) => sum + p.registros),
      ),
    );
  }

  return result;
}

String _tooltipSubtitle(_ChartPoint point, _MilkChartDetailMode mode) {
  final start = DateFormat('d MMM', 'es_MX').format(point.fechaInicio);
  final end = DateFormat('d MMM', 'es_MX').format(point.fechaFin);

  if (!point.isGrouped) {
    return DateFormat('EEEE d MMM', 'es_MX').format(point.fechaInicio);
  }

  switch (mode) {
    case _MilkChartDetailMode.monthly:
      return 'Mes ($start - $end), ${point.registros} registros';
    case _MilkChartDetailMode.weekly:
      return 'Semana ($start - $end), ${point.registros} registros';
    case _MilkChartDetailMode.auto:
    case _MilkChartDetailMode.daily:
      return '$start - $end, ${point.registros} registros';
  }
}

DateTime _dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

DateTime _weekStart(DateTime d) {
  final day = _dayOnly(d);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

class _ChartPoint {
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final double valueLitros;
  final int registros;

  const _ChartPoint({
    required this.fechaInicio,
    required this.fechaFin,
    required this.valueLitros,
    required this.registros,
  });

  bool get isGrouped =>
      fechaInicio.year != fechaFin.year ||
      fechaInicio.month != fechaFin.month ||
      fechaInicio.day != fechaFin.day;
}
