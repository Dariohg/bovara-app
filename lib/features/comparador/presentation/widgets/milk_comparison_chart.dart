import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/comparador_providers.dart';

/// Colores asignados a cada animal en la comparación.
const _animalColors = [
  AppColors.tipoToro, // Azul
  AppColors.tipoVaca, // Púrpura
  Color(0xFFEC4899), // Rosa
];

class MilkComparisonChart extends StatelessWidget {
  final List<AnimalComparison> animals;

  const MilkComparisonChart({super.key, required this.animals});

  @override
  Widget build(BuildContext context) {
    // Solo mostrar si al menos un animal tiene producción
    final hasAnyProduccion = animals.any((a) => a.produccion.isNotEmpty);
    if (!hasAnyProduccion) return const SizedBox.shrink();

    final animalsConProduccion = animals
        .where((a) => a.produccion.length >= 2)
        .toList();

    final animalesSinProduccion = animals
        .where((a) => a.produccion.isNotEmpty && a.produccion.length < 2)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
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
          // Titulo
          const Text(
            'Producción Lechera',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),

          // Leyenda
          _buildLeyenda(),

          const SizedBox(height: AppSpacing.s16),

          // Nota para animales con pocos registros
          if (animalesSinProduccion.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningAmber.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: AppColors.warningAmber.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        '${animalesSinProduccion.map((a) => a.ganado.nombre ?? "Sin nombre").join(", ")}: menos de 2 registros de producción.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Gráfica
          if (animalsConProduccion.isEmpty)
            SizedBox(
              height: 180,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: const Icon(
                        Icons.water_drop_outlined,
                        color: AppColors.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Se necesitan al menos 2 registros para graficar.',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 220,
              child: _buildChart(animalsConProduccion),
            ),
        ],
      ),
    );
  }

  Widget _buildLeyenda() {
    // Solo mostrar leyenda de animales que tienen producción
    final animalsConProduccion = <int>[];
    for (var i = 0; i < animals.length; i++) {
      if (animals[i].produccion.isNotEmpty) {
        animalsConProduccion.add(i);
      }
    }

    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: animalsConProduccion.map((index) {
        final color = _animalColors[index % _animalColors.length];
        final nombre = animals[index].ganado.nombre ?? 'Sin nombre';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 3,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              nombre,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildChart(List<AnimalComparison> animalsConProduccion) {
    // Rango global de fechas y litros
    DateTime? globalMinDate;
    DateTime? globalMaxDate;
    double globalMinLitros = double.infinity;
    double globalMaxLitros = -double.infinity;

    for (final animal in animalsConProduccion) {
      final sorted = List.of(animal.produccion)
        ..sort((a, b) => a.fecha.compareTo(b.fecha));
      if (sorted.isEmpty) continue;

      final firstDate = sorted.first.fecha;
      final lastDate = sorted.last.fecha;

      if (globalMinDate == null || firstDate.isBefore(globalMinDate)) {
        globalMinDate = firstDate;
      }
      if (globalMaxDate == null || lastDate.isAfter(globalMaxDate)) {
        globalMaxDate = lastDate;
      }

      for (final p in sorted) {
        if (p.litros < globalMinLitros) globalMinLitros = p.litros;
        if (p.litros > globalMaxLitros) globalMaxLitros = p.litros;
      }
    }

    if (globalMinDate == null || globalMaxDate == null) {
      return const SizedBox.shrink();
    }

    final totalMs = globalMaxDate.millisecondsSinceEpoch -
        globalMinDate.millisecondsSinceEpoch;
    final minDateMs = globalMinDate.millisecondsSinceEpoch.toDouble();

    // Margen en eje Y
    final range = globalMaxLitros - globalMinLitros;
    final yMargin = range > 0 ? range * 0.2 : 5.0;
    final minY = (globalMinLitros - yMargin).clamp(0.0, double.infinity);
    final maxY = globalMaxLitros + yMargin;

    // Construir líneas
    final lineBars = <LineChartBarData>[];
    for (var i = 0; i < animals.length; i++) {
      final animal = animals[i];
      if (animal.produccion.length < 2) continue;

      final color = _animalColors[i % _animalColors.length];
      final sorted = List.of(animal.produccion)
        ..sort((a, b) => a.fecha.compareTo(b.fecha));

      final spots = sorted.map((p) {
        final x = totalMs > 0
            ? (p.fecha.millisecondsSinceEpoch - minDateMs) / totalMs * 100
            : 0.0;
        return FlSpot(x, p.litros);
      }).toList();

      lineBars.add(
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.3,
          color: color,
          barWidth: 2.5,
          isStrokeCapRound: true,
          dotData: FlDotData(
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 3,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: color,
              );
            },
          ),
          belowBarData: BarAreaData(),
        ),
      );
    }

    // Puntos de referencia para el eje X
    final allDates = <double, DateTime>{};
    for (final animal in animalsConProduccion) {
      final sorted = List.of(animal.produccion)
        ..sort((a, b) => a.fecha.compareTo(b.fecha));
      for (final p in sorted) {
        final x = totalMs > 0
            ? (p.fecha.millisecondsSinceEpoch - minDateMs) / totalMs * 100
            : 0.0;
        allDates[x] = p.fecha;
      }
    }

    final sortedXValues = allDates.keys.toList()..sort();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.border.withValues(alpha: 0.8),
            strokeWidth: 1,
            dashArray: [5, 5],
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                if (sortedXValues.isEmpty) {
                  return const SizedBox.shrink();
                }

                double? closestX;
                double minDiff = double.infinity;
                for (final x in sortedXValues) {
                  final diff = (x - value).abs();
                  if (diff < minDiff) {
                    minDiff = diff;
                    closestX = x;
                  }
                }

                if (closestX == null || minDiff > 1.0) {
                  return const SizedBox.shrink();
                }

                final date = allDates[closestX];
                if (date == null) return const SizedBox.shrink();

                final idx = sortedXValues.indexOf(closestX);
                final total = sortedXValues.length;
                bool showLabel = false;
                if (total <= 6) {
                  showLabel = true;
                } else if (idx == 0 || idx == total - 1) {
                  showLabel = true;
                } else if (idx % (total / 4).ceil() == 0) {
                  showLabel = true;
                }

                if (!showLabel) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    DateFormat('d MMM', 'es_MX').format(date),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (maxY - minY) / 4,
              reservedSize: 35,
              getTitlesWidget: (value, meta) {
                if (value == minY || value == maxY) {
                  return const SizedBox.shrink();
                }
                return Text(
                  NumberFormat('#,##0.0', 'es_MX').format(value),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.left,
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: 100,
        minY: minY,
        maxY: maxY,
        lineBarsData: lineBars,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: Colors.black87,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(10),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final animalIndex = lineBars.indexOf(spot.bar);
                int originalIndex = -1;
                int barCount = 0;
                for (var i = 0; i < animals.length; i++) {
                  if (animals[i].produccion.length >= 2) {
                    if (barCount == animalIndex) {
                      originalIndex = i;
                      break;
                    }
                    barCount++;
                  }
                }

                final color = originalIndex >= 0
                    ? _animalColors[originalIndex % _animalColors.length]
                    : Colors.white;
                final nombre = originalIndex >= 0
                    ? (animals[originalIndex].ganado.nombre ?? 'Sin nombre')
                    : '';

                return LineTooltipItem(
                  '${NumberFormat('#,##0.0', 'es_MX').format(spot.y)} L',
                  TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  children: [
                    TextSpan(
                      text: '\n$nombre',
                      style: TextStyle(
                        color: color.withValues(alpha: 0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
