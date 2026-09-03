import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/services/backup_contract_utils.dart';
import 'package:bovara_multiplatform/core/services/backup_import_preflight.dart';

void main() {
  group('BackupContractUtils.asInt', () {
    test('parses int directly', () {
      expect(BackupContractUtils.asInt(15), 15);
      expect(BackupContractUtils.asInt(0), 0);
      expect(BackupContractUtils.asInt(-1), -1);
    });

    test('parses numeric string', () {
      expect(BackupContractUtils.asInt('42'), 42);
      expect(BackupContractUtils.asInt('0'), 0);
      expect(BackupContractUtils.asInt('-5'), -5);
    });

    test('returns null for non-parseable values', () {
      expect(BackupContractUtils.asInt('abc'), isNull);
      expect(BackupContractUtils.asInt(1.2), isNull);
      expect(BackupContractUtils.asInt(null), isNull);
      expect(BackupContractUtils.asInt(true), isNull);
      expect(BackupContractUtils.asInt(''), isNull);
    });
  });

  group('BackupContractUtils.isSQLiteHeader', () {
    test('recognizes valid SQLite header', () {
      const magic = [83, 81, 76, 105, 116, 101, 32, 102, 111, 114, 109, 97, 116, 32, 51, 0];
      expect(BackupContractUtils.isSQLiteHeader(magic), isTrue);
      // Valid header + extra data should still pass
      expect(
        BackupContractUtils.isSQLiteHeader([...magic, 1, 2, 3]),
        isTrue,
      );
    });

    test('rejects invalid header', () {
      expect(BackupContractUtils.isSQLiteHeader(const [1, 2, 3]), isFalse);
      expect(BackupContractUtils.isSQLiteHeader(const []), isFalse);
    });

    test('rejects header with wrong final byte', () {
      const wrongMagic = [83, 81, 76, 105, 116, 101, 32, 102, 111, 114, 109, 97, 116, 32, 51, 1];
      expect(BackupContractUtils.isSQLiteHeader(wrongMagic), isFalse);
    });
  });

  group('BackupContractUtils.validateChecksumMetadata', () {
    test('returns null for null manifest', () {
      expect(BackupContractUtils.validateChecksumMetadata(null), isNull);
    });

    test('returns null for manifest without checksum', () {
      expect(
        BackupContractUtils.validateChecksumMetadata(<String, dynamic>{}),
        isNull,
      );
    });

    test('returns null for valid sha256 checksum', () {
      expect(
        BackupContractUtils.validateChecksumMetadata({
          'checksum': 'abc123',
          'checksumAlgorithm': 'sha256',
        }),
        isNull,
      );
    });

    test('returns null for legacy without algorithm (compat)', () {
      expect(
        BackupContractUtils.validateChecksumMetadata({'checksum': 'abc123'}),
        isNull,
      );
    });

    test('rejects empty checksum string', () {
      expect(
        BackupContractUtils.validateChecksumMetadata({
          'checksum': '',
          'checksumAlgorithm': 'sha256',
        }),
        isNotNull,
      );
    });

    test('rejects non-string checksum', () {
      expect(
        BackupContractUtils.validateChecksumMetadata({
          'checksum': 12345,
          'checksumAlgorithm': 'sha256',
        }),
        isNotNull,
      );
    });

    test('rejects unsupported algorithm', () {
      expect(
        BackupContractUtils.validateChecksumMetadata({
          'checksum': 'abc123',
          'checksumAlgorithm': 'md5',
        }),
        isNotNull,
      );
    });

    test('rejects empty algorithm string', () {
      expect(
        BackupContractUtils.validateChecksumMetadata({
          'checksum': 'abc123',
          'checksumAlgorithm': '',
        }),
        isNotNull,
      );
    });
  });

  group('BackupContractUtils.verifySha256', () {
    test('verifies correct sha256 checksum', () {
      final payload = BackupContractUtils.utf8BytesFromJsonString('{"a":1}');
      expect(
        BackupContractUtils.verifySha256(
          payloadBytes: payload,
          expectedChecksum:
              '015abd7f5cc57a2dd94b7590f04ad8084273905ee33ec5cebeae62276a97f862',
        ),
        isTrue,
      );
    });

    test('rejects incorrect checksum', () {
      final payload = BackupContractUtils.utf8BytesFromJsonString('{"a":1}');
      expect(
        BackupContractUtils.verifySha256(
          payloadBytes: payload,
          expectedChecksum: 'invalid',
        ),
        isFalse,
      );
    });

    test('is case-insensitive for hex checksum', () {
      final payload = BackupContractUtils.utf8BytesFromJsonString('{"a":1}');
      expect(
        BackupContractUtils.verifySha256(
          payloadBytes: payload,
          expectedChecksum:
              '015ABD7F5CC57A2DD94B7590F04AD8084273905EE33EC5CEBEAE62276A97F862',
        ),
        isTrue,
      );
    });

    test('empty payload produces valid checksum', () {
      final payload = BackupContractUtils.utf8BytesFromJsonString('');
      // SHA256 of empty string
      expect(
        BackupContractUtils.verifySha256(
          payloadBytes: payload,
          expectedChecksum:
              'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        ),
        isTrue,
      );
    });
  });

  group('BackupContractUtils.utf8BytesFromJsonString', () {
    test('encodes simple ASCII string', () {
      final bytes = BackupContractUtils.utf8BytesFromJsonString('hello');
      expect(bytes, [104, 101, 108, 108, 111]);
    });

    test('encodes empty string', () {
      final bytes = BackupContractUtils.utf8BytesFromJsonString('');
      expect(bytes, isEmpty);
    });

    test('handles unicode characters', () {
      final bytes = BackupContractUtils.utf8BytesFromJsonString('hola');
      expect(bytes.isNotEmpty, isTrue);
    });
  });

  group('BackupImportPreflight.evaluate', () {
    test('identifies hato backup by tipo field', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'ganado_export.json': [1, 2, 3]},
        manifest: {
          'tipo': 'hato',
          'schemaVersion': 23,
          'backupFormatVersion': 2,
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isTrue);
      expect(result.kind, BackupImportKind.hato);
      expect(result.errorMessage, isNull);
    });

    test('identifies hato backup by bovara_db.sqlite presence', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'bovara_db.sqlite': [1, 2]},
        manifest: {
          'schemaVersion': 23,
          'backupFormatVersion': 2,
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isTrue);
      expect(result.kind, BackupImportKind.hato);
    });

    test('identifies animal backup by tipo field', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'animal.json': [1, 2, 3]},
        manifest: {
          'tipo': 'animal',
          'schemaVersion': 23,
          'backupFormatVersion': 2,
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isTrue);
      expect(result.kind, BackupImportKind.animal);
    });

    test('identifies animal backup by animal.json presence', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'animal.json': [1, 2]},
        manifest: {
          'schemaVersion': 23,
          'backupFormatVersion': 2,
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isTrue);
      expect(result.kind, BackupImportKind.animal);
    });

    test('rejects backup format too new', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {},
        manifest: {
          'tipo': 'hato',
          'schemaVersion': 23,
          'backupFormatVersion': 99,
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isFalse);
      expect(result.errorType, BackupImportPreflightErrorType.backupFormatTooNew);
    });

    test('rejects schema version too new', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {},
        manifest: {
          'tipo': 'hato',
          'schemaVersion': 99,
          'backupFormatVersion': 2,
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isFalse);
      expect(result.errorType, BackupImportPreflightErrorType.schemaTooNew);
    });

    test('rejects unknown format when no type or known file', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'random.txt': [1]},
        manifest: {
          'schemaVersion': 23,
          'backupFormatVersion': 2,
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isFalse);
      expect(result.errorType, BackupImportPreflightErrorType.unknownFormat);
    });

    test('detects checksum mismatch', () {
      final payload = BackupContractUtils.utf8BytesFromJsonString('{"a":1}');
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'ganado_export.json': payload},
        manifest: {
          'tipo': 'hato',
          'schemaVersion': 23,
          'backupFormatVersion': 2,
          'dataFile': 'ganado_export.json',
          'checksum': 'wrong_checksum',
          'checksumAlgorithm': 'sha256',
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isFalse);
      expect(
        result.errorType,
        BackupImportPreflightErrorType.checksumMismatch,
      );
    });

    test('passes when checksum matches', () {
      final payload = BackupContractUtils.utf8BytesFromJsonString('{"a":1}');
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'ganado_export.json': payload},
        manifest: {
          'tipo': 'hato',
          'schemaVersion': 23,
          'backupFormatVersion': 2,
          'dataFile': 'ganado_export.json',
          'checksum':
              '015abd7f5cc57a2dd94b7590f04ad8084273905ee33ec5cebeae62276a97f862',
          'checksumAlgorithm': 'sha256',
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isTrue);
      expect(result.kind, BackupImportKind.hato);
    });

    test('rejects when data file is missing for checksum validation', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {},
        manifest: {
          'tipo': 'hato',
          'schemaVersion': 23,
          'backupFormatVersion': 2,
          'dataFile': 'ganado_export.json',
          'checksum': 'abc123',
          'checksumAlgorithm': 'sha256',
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isFalse);
      expect(
        result.errorType,
        BackupImportPreflightErrorType.checksumDataFileMissing,
      );
    });

    test('defaults backupFormatVersion to 1 when not in manifest', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'bovara_db.sqlite': [1]},
        manifest: {
          'tipo': 'hato',
          'schemaVersion': 23,
        },
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      expect(result.isValid, isTrue);
      expect(result.backupFormatVersion, 1);
    });

    test('null manifest still works (legacy backup)', () {
      final result = BackupImportPreflight.evaluate(
        archiveFiles: {'bovara_db.sqlite': [1]},
        manifest: null,
        supportedSchemaVersion: 23,
        supportedBackupFormatVersion: 2,
      );

      // Null manifest is valid (no checksum to validate)
      // but type detection should fallback to file names
      expect(result.isValid, isTrue);
      expect(result.kind, BackupImportKind.hato);
    });
  });

  group('BackupImportPreflightResult', () {
    test('isValid is true when no error and kind is set', () {
      const result = BackupImportPreflightResult(
        kind: BackupImportKind.hato,
        errorMessage: null,
        errorType: null,
        schemaVersion: 23,
        backupFormatVersion: 2,
      );
      expect(result.isValid, isTrue);
    });

    test('isValid is false when errorMessage is set', () {
      const result = BackupImportPreflightResult(
        kind: null,
        errorMessage: 'Some error',
        errorType: BackupImportPreflightErrorType.schemaTooNew,
        schemaVersion: 99,
        backupFormatVersion: 2,
      );
      expect(result.isValid, isFalse);
    });

    test('isValid is false when kind is null', () {
      const result = BackupImportPreflightResult(
        kind: null,
        errorMessage: null,
        errorType: null,
        schemaVersion: 23,
        backupFormatVersion: 2,
      );
      expect(result.isValid, isFalse);
    });
  });
}
