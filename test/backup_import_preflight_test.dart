import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/services/backup_import_preflight.dart';

void main() {
  BackupImportPreflightResult run({
    required Map<String, List<int>> files,
    Map<String, dynamic>? manifest,
    int supportedSchema = 15,
    int supportedFormat = 2,
  }) {
    return BackupImportPreflight.evaluate(
      archiveFiles: files,
      manifest: manifest,
      supportedSchemaVersion: supportedSchema,
      supportedBackupFormatVersion: supportedFormat,
    );
  }

  test('rechaza formato de backup más nuevo', () {
    final result = run(files: {}, manifest: {'backupFormatVersion': 99});
    expect(result.isValid, isFalse);
    expect(result.errorMessage, contains('formato más nuevo'));
  });

  test('rechaza schema más nuevo', () {
    final result = run(files: {}, manifest: {'schemaVersion': 99});
    expect(result.isValid, isFalse);
    expect(result.errorMessage, contains('esquema más nuevo'));
  });

  test('rechaza metadata checksum inválida', () {
    final result = run(
      files: {},
      manifest: {'checksum': 'abc', 'checksumAlgorithm': 'md5'},
    );
    expect(result.isValid, isFalse);
    expect(result.errorMessage, contains('checksumAlgorithm no soportado'));
  });

  test('rechaza checksum corrupto cuando dataFile está presente', () {
    final result = run(
      files: {
        'animal.json': [1, 2, 3],
      },
      manifest: {
        'tipo': 'animal',
        'dataFile': 'animal.json',
        'checksumAlgorithm': 'sha256',
        'checksum': 'invalid',
      },
    );
    expect(result.isValid, isFalse);
    expect(result.errorMessage, contains('corrupto'));
  });

  test('detecta import hato por archivo sqlite aunque no haya manifest', () {
    final result = run(
      files: {
        'bovara_db.sqlite': [1, 2, 3],
      },
    );
    expect(result.isValid, isTrue);
    expect(result.kind, BackupImportKind.hato);
  });

  test('detecta import animal por data.json', () {
    final result = run(
      files: {
        'data.json': [123],
      },
    );
    expect(result.isValid, isTrue);
    expect(result.kind, BackupImportKind.animal);
  });

  test('rechaza formato no reconocido', () {
    final result = run(
      files: {
        'otro.bin': [1],
      },
    );
    expect(result.isValid, isFalse);
    expect(result.errorMessage, 'Formato de archivo no reconocido');
  });
}
