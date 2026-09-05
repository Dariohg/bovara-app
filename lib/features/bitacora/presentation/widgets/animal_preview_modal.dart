import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';

class AnimalPreviewModal extends StatelessWidget {
  final GanadoData animal;

  const AnimalPreviewModal({super.key, required this.animal});

  Color _tipoColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return AppColors.tipoToro;
      case 'vaca':
        return AppColors.tipoVaca;
      case 'torito':
        return AppColors.tipoBecerro;
      case 'becerra':
        return AppColors.tipoBecerra;
      case 'becerro':
        return AppColors.tipoBecerro;
      default:
        return AppColors.textTertiary;
    }
  }

  String _tipoLabel(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return 'Toro';
      case 'vaca':
        return 'Vaca';
      case 'becerro':
        return 'Becerro';
      case 'becerra':
        return 'Becerra';
      case 'torito':
        return 'Torito';
      default:
        return tipo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipoColor = _tipoColor(animal.tipo);
    final isVendido = animal.estado == 'vendido';
    final isMuerto = animal.estado == 'muerto';
    final estadoColor = isVendido
        ? AppColors.warning
        : isMuerto
        ? AppColors.danger
        : null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 32,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header verde ──────────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.06),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xxl),
                ),
                border: const Border(bottom: BorderSide(color: AppColors.border)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent.withValues(alpha: 0.08),
                      border: Border.all(color: AppColors.accent, width: 2.5),
                      image: animal.imagenUrl != null
                          ? DecorationImage(
                              image: FileImage(File(animal.imagenUrl!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: animal.imagenUrl == null
                        ? const Icon(Icons.pets, size: 40, color: AppColors.accent)
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.s12),

                  // Arete / nombre
                  Text(
                    animal.numeroArete ?? 'Sin Arete',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (animal.nombre != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      animal.nombre!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  // Tipo badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tipoColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      border: Border.all(
                        color: tipoColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      _tipoLabel(animal.tipo),
                      style: TextStyle(
                        fontSize: 12,
                        color: tipoColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Estado ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: estadoColor ?? AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    estadoColor != null
                        ? (isVendido ? 'Vendido' : 'Muerto')
                        : 'Activo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: estadoColor ?? AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),

            // ── Botón cerrar ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.surfaceSub,
                    foregroundColor: AppColors.textTertiary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: const Text(
                    'Cerrar',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
