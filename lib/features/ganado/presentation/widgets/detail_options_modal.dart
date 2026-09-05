import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/services/backup_service.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../home/presentation/providers/home_providers.dart';
import 'detail_ficha_generator.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Modal de opciones para el detalle de ganado
// ─────────────────────────────────────────────────────────────────────────────

/// Muestra el bottom sheet de opciones del detalle de un animal.
void showDetailOptionsModal({
  required BuildContext context,
  required GanadoData ganado,
  required WidgetRef ref,
  required bool mounted,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              height: 4,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.textDisabled,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Opciones',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (ganado.estado == 'activo')
              _SheetTile(
                icon: Icons.sell_rounded,
                iconColor: AppColors.accent,
                label: 'Registrar Venta o Baja',
                onTap: () {
                  Navigator.pop(ctx);
                  context.push(Routes.buildRegisterExit(ganado.id));
                },
              ),
            _SheetTile(
              icon: Icons.edit_rounded,
              iconColor: AppColors.info,
              label: 'Editar Información',
              onTap: () {
                Navigator.pop(ctx);
                context.push(Routes.buildEditGanado(ganado.id));
              },
            ),
            Container(
              height: 1,
              color: AppColors.surfaceSub,
              margin: const EdgeInsets.symmetric(horizontal: 16),
            ),
            _SheetTile(
              icon: Icons.picture_as_pdf_rounded,
              iconColor: AppColors.warning,
              label: 'Generar Ficha PDF',
              onTap: () async {
                Navigator.pop(ctx);
                if (!mounted) return;
                generarYCompartirFicha(context, ganado.id, ref);
              },
            ),
            _SheetTile(
              icon: Icons.ios_share_rounded,
              iconColor: AppColors.tipoVaca,
              label: 'Exportar este animal',
              subtitle: 'Genera un .bovara con todos sus datos',
              onTap: () async {
                Navigator.pop(ctx);
                await BackupService().exportarAnimalIndividual(
                  context,
                  ganado.id,
                  ref,
                );
              },
            ),
            Container(
              height: 1,
              color: AppColors.surfaceSub,
              margin: const EdgeInsets.symmetric(horizontal: 16),
            ),
            _SheetTile(
              icon: Icons.delete_rounded,
              iconColor: AppColors.danger,
              label: 'Eliminar Animal',
              labelColor: AppColors.danger,
              onTap: () {
                Navigator.pop(ctx);
                _showDeleteConfirmation(context, ganado.id, ref);
              },
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
        ),
      );
    },
  );
}

void _showDeleteConfirmation(BuildContext context, int ganadoId, WidgetRef ref) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Eliminar Animal'),
      content: const Text('¿Estás seguro? Se borrarán todos sus registros.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(ctx);
            try {
              await ref
                  .read(ganadoRepositoryProvider)
                  .deleteGanado(ganadoId);
              if (context.mounted) context.pop();
            } catch (e, st) {
              AppLogger.error(e, st, 'Ganado.eliminar');
              if (context.mounted) {
                SnackbarUtils.showError(context, 'Error al eliminar');
              }
            }
          },
          child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Sheet tile — para el modal de opciones
// ─────────────────────────────────────────────────────────────────────────────
class _SheetTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String? subtitle;
  final Color? labelColor;
  final VoidCallback onTap;

  const _SheetTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: labelColor ?? AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textDisabled,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
