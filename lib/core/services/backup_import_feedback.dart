import 'package:flutter/material.dart';

import '../utils/snackbar_utils.dart';
import 'backup_import_preflight.dart';

class BackupImportFeedback {
  static void showPreflightFailure(
    BuildContext context,
    BackupImportPreflightResult preflight,
  ) {
    if (!context.mounted) return;

    switch (preflight.errorType) {
      case BackupImportPreflightErrorType.backupFormatTooNew:
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Formato de respaldo incompatible'),
            content: Text(preflight.errorMessage ?? 'Formato no soportado.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
        return;
      case BackupImportPreflightErrorType.schemaTooNew:
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Versión incompatible'),
            content: Text(
              '${preflight.errorMessage}\nActualiza la app para poder importarlo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
        return;
      case BackupImportPreflightErrorType.checksumMetadataInvalid:
      case BackupImportPreflightErrorType.checksumDataFileMissing:
      case BackupImportPreflightErrorType.checksumMismatch:
      case BackupImportPreflightErrorType.unknownFormat:
      case null:
        SnackbarUtils.showError(
          context,
          preflight.errorMessage ?? 'Formato de archivo no reconocido',
        );
        return;
    }
  }
}
