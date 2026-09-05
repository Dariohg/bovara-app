import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../../../core/services/app_logger.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Genera y comparte la ficha PDF de un animal
// ─────────────────────────────────────────────────────────────────────────────

/// Genera la ficha PDF de un animal y muestra un diálogo para guardar o
/// compartir. Se usa desde el modal de opciones del detalle.
Future<void> generarYCompartirFicha(
  BuildContext context,
  int ganadoId,
  WidgetRef ref,
) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(color: AppColors.accent),
          SizedBox(height: AppSpacing.s20),
          Text('Generando ficha PDF...', textAlign: TextAlign.center),
        ],
      ),
    ),
  );

  try {
    final path = await PdfService().generarFichaAnimal(ganadoId, ref);
    if (!context.mounted) return;
    Navigator.of(context).pop(); // dismiss progress

    final pdfService = PdfService();
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ficha generada'),
        content: const Text('¿Qué deseas hacer con la ficha?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.save_alt),
            label: const Text('Guardar'),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final fileName = p.basename(path);
                final publicPath = await pdfService.obtenerRutaPublica(
                  fileName,
                );
                await File(path).copy(publicPath);
                if (context.mounted) {
                  SnackbarUtils.showSuccess(
                    context,
                    Platform.isAndroid
                        ? 'Guardado en Descargas/Bovara/'
                        : 'Guardado en Documentos',
                  );
                }
              } catch (e, st) {
                AppLogger.error(e, st, 'Ficha.guardar');
                if (context.mounted) {
                  SnackbarUtils.showError(context, 'Error al guardar: $e');
                }
              }
            },
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.share),
            label: const Text('Compartir'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Share.shareXFiles([XFile(path)], text: 'Ficha animal — Bovara');
            },
          ),
        ],
      ),
    );
  } catch (e, st) {
    AppLogger.error(e, st, 'Ficha.generar');
    if (!context.mounted) return;
    Navigator.of(context).pop();
    SnackbarUtils.showError(context, 'Error al generar ficha: $e');
  }
}
