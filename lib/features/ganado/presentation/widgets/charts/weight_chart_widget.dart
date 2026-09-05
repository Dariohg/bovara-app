import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/theme/app_theme.dart';

class WeightChartWidget extends StatelessWidget {
  final List<Pesaje> pesajes;

  const WeightChartWidget({super.key, required this.pesajes});

  @override
  Widget build(BuildContext context) {
    if (pesajes.length < 2) {
      return const Center(
        child: Text('Se requieren al menos 2 pesajes para visualizar la tendencia.', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    // Ordenar y preparar datos
    final sorted = List<Pesaje>.from(pesajes)..sort((a, b) => a.fecha.compareTo(b.fecha));
    final spots = sorted.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.peso)).toList();

    // Calcular máximos y mínimos para el eje Y con margen
    double maxY = sorted.map((e) => e.peso).reduce((a, b) => a > b ? a : b);
    double minY = sorted.map((e) => e.peso).reduce((a, b) => a < b ? a : b);
    final range = maxY - minY;
    if (range == 0) {
      maxY += 20;
      minY = (minY - 20).clamp(0, double.infinity);
    } else {
      maxY += range * 0.2; // 20% margen arriba
      minY = (minY - range * 0.2).clamp(0, double.infinity); // 20% margen abajo, no menor a 0
    }

    // Colores
    const Color mainColor = AppColors.accent;
    final List<Color> gradientColors = [
      mainColor.withValues(alpha: 0.35),
      mainColor.withValues(alpha: 0.0),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 24, 10), // Padding ajustado
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título y Estadística Rápida
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Evolución de Peso', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  Text('Último: ${sorted.last.peso} kg', style: const TextStyle(fontSize: 13, color: AppColors.textTertiary, fontWeight: FontWeight.w500)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: mainColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppRadius.xxl)),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up, size: 16, color: mainColor),
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      '${NumberFormat('#,##0.0', 'es_MX').format(sorted.last.peso - sorted.first.peso)} kg',
                      style: const TextStyle(color: mainColor, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 30),

          // La Gráfica
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.border.withValues(alpha: 0.8),
                    strokeWidth: 1,
                    dashArray: [5, 5], // Líneas punteadas
                  ),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < sorted.length) {
                          // Lógica inteligente para mostrar fechas sin amontonar
                          bool showLabel = false;
                          if (sorted.length <= 5) { showLabel = true; }
                          else if (index == 0 || index == sorted.length - 1) { showLabel = true; }
                          else if (sorted.length > 5 && index % ((sorted.length / 4).ceil()) == 0) { showLabel = true; }

                          if (showLabel) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: Text(
                                DateFormat('d MMM', 'es_MX').format(sorted[index].fecha),
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
                              ),
                            );
                          }
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: max((maxY - minY) / 4, 1.0), // 4 divisiones dinámicas, mínimo 1
                      reservedSize: 35,
                      getTitlesWidget: (value, meta) {
                        if (value == minY || value == maxY) return const SizedBox.shrink(); // Ocultar extremos
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.left,
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (sorted.length - 1).toDouble(),
                minY: minY,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true, // Curva suave
                    curveSmoothness: 0.3,
                    color: mainColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: Colors.white,
                          strokeWidth: 2,
                          strokeColor: mainColor,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: gradientColors,
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                // Tooltip al tocar
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: Colors.black87,
                    tooltipRoundedRadius: 8,
                    tooltipPadding: const EdgeInsets.all(12),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.toInt();
                        final data = sorted[index];
                        return LineTooltipItem(
                          '${data.peso} kg\n',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          children: [
                            TextSpan(
                              text: DateFormat('dd MMMM yyyy', 'es_MX').format(data.fecha),
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 10, fontWeight: FontWeight.normal),
                            ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}