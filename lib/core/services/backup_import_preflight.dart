import 'backup_contract_utils.dart';

enum BackupImportKind { hato, animal }

enum BackupImportPreflightErrorType {
  checksumMetadataInvalid,
  backupFormatTooNew,
  schemaTooNew,
  checksumDataFileMissing,
  checksumMismatch,
  unknownFormat,
}

class BackupImportPreflightResult {
  final BackupImportKind? kind;
  final String? errorMessage;
  final BackupImportPreflightErrorType? errorType;
  final int schemaVersion;
  final int backupFormatVersion;

  const BackupImportPreflightResult({
    required this.kind,
    required this.errorMessage,
    required this.errorType,
    required this.schemaVersion,
    required this.backupFormatVersion,
  });

  bool get isValid => errorMessage == null && kind != null;
}

class BackupImportPreflight {
  static BackupImportPreflightResult evaluate({
    required Map<String, List<int>> archiveFiles,
    required Map<String, dynamic>? manifest,
    required int supportedSchemaVersion,
    required int supportedBackupFormatVersion,
  }) {
    final metadataError = BackupContractUtils.validateChecksumMetadata(
      manifest,
    );
    if (metadataError != null) {
      return BackupImportPreflightResult(
        kind: null,
        errorMessage: metadataError,
        errorType: BackupImportPreflightErrorType.checksumMetadataInvalid,
        schemaVersion: 0,
        backupFormatVersion: 0,
      );
    }

    final schemaVersion =
        BackupContractUtils.asInt(manifest?['schemaVersion']) ?? 0;
    final backupFormatVersion =
        BackupContractUtils.asInt(manifest?['backupFormatVersion']) ?? 1;

    if (backupFormatVersion > supportedBackupFormatVersion) {
      return BackupImportPreflightResult(
        kind: null,
        errorMessage:
            'Este archivo usa un formato más nuevo ($backupFormatVersion) que el soportado por esta app ($supportedBackupFormatVersion).',
        errorType: BackupImportPreflightErrorType.backupFormatTooNew,
        schemaVersion: schemaVersion,
        backupFormatVersion: backupFormatVersion,
      );
    }

    if (schemaVersion > supportedSchemaVersion) {
      return BackupImportPreflightResult(
        kind: null,
        errorMessage:
            'Este archivo fue creado con un esquema más nuevo ($schemaVersion) que el soportado por esta app ($supportedSchemaVersion).',
        errorType: BackupImportPreflightErrorType.schemaTooNew,
        schemaVersion: schemaVersion,
        backupFormatVersion: backupFormatVersion,
      );
    }

    final checksum = manifest?['checksum'] as String?;
    final dataFile = manifest?['dataFile'] as String?;
    if (checksum != null &&
        checksum.isNotEmpty &&
        dataFile != null &&
        dataFile.isNotEmpty) {
      final payload = archiveFiles[dataFile];
      if (payload == null) {
        return BackupImportPreflightResult(
          kind: null,
          errorMessage: 'Falta $dataFile para validar checksum.',
          errorType: BackupImportPreflightErrorType.checksumDataFileMissing,
          schemaVersion: schemaVersion,
          backupFormatVersion: backupFormatVersion,
        );
      }
      final valid = BackupContractUtils.verifySha256(
        payloadBytes: payload,
        expectedChecksum: checksum,
      );
      if (!valid) {
        return BackupImportPreflightResult(
          kind: null,
          errorMessage: 'El respaldo está corrupto o fue modificado.',
          errorType: BackupImportPreflightErrorType.checksumMismatch,
          schemaVersion: schemaVersion,
          backupFormatVersion: backupFormatVersion,
        );
      }
    }

    final tipo = manifest?['tipo'] as String? ?? '';
    if (tipo == 'hato' || archiveFiles.containsKey('bovara_db.sqlite')) {
      return BackupImportPreflightResult(
        kind: BackupImportKind.hato,
        errorMessage: null,
        errorType: null,
        schemaVersion: schemaVersion,
        backupFormatVersion: backupFormatVersion,
      );
    }
    if (tipo == 'animal' ||
        archiveFiles.containsKey('animal.json') ||
        archiveFiles.containsKey('data.json')) {
      return BackupImportPreflightResult(
        kind: BackupImportKind.animal,
        errorMessage: null,
        errorType: null,
        schemaVersion: schemaVersion,
        backupFormatVersion: backupFormatVersion,
      );
    }

    return BackupImportPreflightResult(
      kind: null,
      errorMessage: 'Formato de archivo no reconocido',
      errorType: BackupImportPreflightErrorType.unknownFormat,
      schemaVersion: schemaVersion,
      backupFormatVersion: backupFormatVersion,
    );
  }
}
