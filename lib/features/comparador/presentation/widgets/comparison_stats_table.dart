import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../features/ganado/domain/ganado_extensions.dart';
import '../providers/comparador_providers.dart';

/// Colores asignados a cada animal en la comparación.
const _animalColors = [
  AppColors.tipoToro, // Azul
  AppColors.tipoVaca, // Púrpura
  Color(0xFFEC4899), // Rosa
];

class ComparisonStatsTable extends StatelessWidget {
  final List<AnimalComparison> animals;

  const ComparisonStatsTable({super.key, required this.animals});

  @override
  Widget build(BuildContext context) {
    final rows = _buildRows();

    return Container(
      width: double.infinity,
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titulo de sección
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Datos Generales',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s12),

          // Header con nombres de animales
          _buildHeaderRow(),

          // Filas de datos
          ...List.generate(rows.length, (index) {
            final row = rows[index];
            final isAlternate = index.isOdd;
            return _buildDataRow(
              label: row['label'] as String,
              values: row['values'] as List<String>,
              isAlternate: isAlternate,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.surfaceSub,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            flex: 3,
            child: Text(
              'Dato',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          ...List.generate(animals.length, (index) {
            final color = _animalColors[index % _animalColors.length];
            final nombre = animals[index].ganado.nombre ?? 'Sin nombre';
            return Expanded(
              flex: 3,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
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
                  Flexible(
                    child: Text(
                      nombre,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDataRow({
    required String label,
    required List<String> values,
    required bool isAlternate,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isAlternate ? AppColors.surfaceSub.withValues(alpha: 0.5) : AppColors.surface,
        border: const Border(
          bottom: BorderSide(color: AppColors.borderSub),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ...List.generate(values.length, (index) {
            return Expanded(
              flex: 3,
              child: Text(
                values[index],
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _buildRows() {
    return [
      {
        'label': 'Edad',
        'values': animals.map((a) => a.ganado.edad ?? 'N/D').toList(),
      },
      {
        'label': 'Raza',
        'values': animals.map((a) => a.ganado.raza ?? 'N/D').toList(),
      },
      {
        'label': 'Peso actual',
        'values': animals.map((a) {
          final peso = a.pesoActual;
          return peso != null ? '${NumberFormat('#,##0.0', 'es_MX').format(peso)} kg' : 'N/D';
        }).toList(),
      },
      {
        'label': 'Ganancia diaria prom.',
        'values': animals.map((a) {
          final gdp = _calcularGananciaDiaria(a);
          return gdp != null ? '${NumberFormat('#,##0.00', 'es_MX').format(gdp)} kg/d' : 'N/D';
        }).toList(),
      },
      {
        'label': '# Partos',
        'values': animals.map((a) => '${a.totalPartos}').toList(),
      },
      {
        'label': '# Vacunas',
        'values': animals.map((a) => '${a.totalVacunas}').toList(),
      },
      {
        'label': '# Tratamientos',
        'values': animals.map((a) => '${a.totalTratamientos}').toList(),
      },
    ];
  }

  double? _calcularGananciaDiaria(AnimalComparison animal) {
    if (animal.pesajes.length < 2) return null;
    final sorted = List.of(animal.pesajes)
      ..sort((a, b) => a.fecha.compareTo(b.fecha));
    final first = sorted.first;
    final last = sorted.last;
    final dias = last.fecha.difference(first.fecha).inDays;
    if (dias <= 0) return null;
    return (last.peso - first.peso) / dias;
  }
}
