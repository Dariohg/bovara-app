import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/services/backup_import_feedback.dart';
import 'package:bovara_multiplatform/core/services/backup_import_preflight.dart';

void main() {
  Future<void> pumpHost(
    WidgetTester tester,
    Future<void> Function(BuildContext context) action,
  ) async {
    late BuildContext hostContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              hostContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await action(hostContext);
  }

  testWidgets('muestra dialogo para formato de respaldo incompatible', (
    tester,
  ) async {
    final preflight = BackupImportPreflight.evaluate(
      archiveFiles: const {},
      manifest: const {'backupFormatVersion': 99},
      supportedSchemaVersion: 15,
      supportedBackupFormatVersion: 2,
    );

    await pumpHost(tester, (context) async {
      BackupImportFeedback.showPreflightFailure(context, preflight);
    });
    await tester.pumpAndSettle();

    expect(find.text('Formato de respaldo incompatible'), findsOneWidget);
    expect(find.textContaining('formato más nuevo'), findsOneWidget);
  });

  testWidgets('muestra dialogo para esquema incompatible', (tester) async {
    final preflight = BackupImportPreflight.evaluate(
      archiveFiles: const {},
      manifest: const {'schemaVersion': 99},
      supportedSchemaVersion: 15,
      supportedBackupFormatVersion: 2,
    );

    await pumpHost(tester, (context) async {
      BackupImportFeedback.showPreflightFailure(context, preflight);
    });
    await tester.pumpAndSettle();

    expect(find.text('Versión incompatible'), findsOneWidget);
    expect(find.textContaining('esquema más nuevo'), findsOneWidget);
    expect(
      find.textContaining('Actualiza la app para poder importarlo'),
      findsOneWidget,
    );
  });

  testWidgets('muestra snackbar para errores de checksum metadata', (
    tester,
  ) async {
    final preflight = BackupImportPreflight.evaluate(
      archiveFiles: const {},
      manifest: const {'checksum': 'abc', 'checksumAlgorithm': 'md5'},
      supportedSchemaVersion: 15,
      supportedBackupFormatVersion: 2,
    );

    await pumpHost(tester, (context) async {
      BackupImportFeedback.showPreflightFailure(context, preflight);
    });
    await tester.pump();

    expect(
      find.textContaining('checksumAlgorithm no soportado'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('muestra snackbar para formato no reconocido', (tester) async {
    final preflight = BackupImportPreflight.evaluate(
      archiveFiles: const {
        'otro.bin': [1, 2, 3],
      },
      manifest: null,
      supportedSchemaVersion: 15,
      supportedBackupFormatVersion: 2,
    );

    await pumpHost(tester, (context) async {
      BackupImportFeedback.showPreflightFailure(context, preflight);
    });
    await tester.pump();

    expect(find.text('Formato de archivo no reconocido'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
