import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../features/ganado/domain/ganado_extensions.dart';
import '../providers/comparador_providers.dart';

/// Colores asignados a cada animal en la comparación.
const _animalColors = [
  AppColors.tipoToro, // Azul
  AppColors.tipoVaca, // Púrpura
  Color(0xFFEC4899), // Rosa
];

class ComparisonHeader extends StatelessWidget {
  final List<AnimalComparison> animals;

  const ComparisonHeader({super.key, required this.animals});

  @override
  Widget build(BuildContext context) {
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(animals.length, (index) {
          final animal = animals[index];
          final color = _animalColors[index % _animalColors.length];
          final ganado = animal.ganado;
          final nombre = ganado.nombre ?? 'Sin nombre';
          final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : '?';

          return Expanded(
            child: Column(
              children: [
                // Avatar con inicial
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Text(
                    inicial,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                // Nombre
                Text(
                  nombre,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                // Arete
                Text(
                  ganado.areteConHash,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // Badge de tipo
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                  ),
                  child: Text(
                    ganado.tipoLegible,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
