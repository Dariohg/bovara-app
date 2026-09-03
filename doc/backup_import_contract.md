# Backup / Import Contract

## Scope
Defines the on-disk contract for `.bovara` files used by `BackupService`.

## Versions
- `schemaVersion`: SQLite schema level expected by app data.
- `backupFormatVersion`: Backup file format level.

Current values:
- `schemaVersion = 15`
- `backupFormatVersion = 2`

## Required manifest fields (new format)
1. `tipo`: `hato` | `animal`
2. `backupFormatVersion`: integer
3. `schemaVersion`: integer
4. `fecha`: ISO-8601 string
5. `appVersion`: app version string
6. `dataFile`: payload file name (`ganado_export.json` or `animal.json`)
7. `checksumAlgorithm`: `sha256`
8. `checksum`: hex digest of `dataFile` bytes

## Compatibility policy
1. Reject backup if `backupFormatVersion` is greater than supported.
2. Reject backup if `schemaVersion` is greater than supported.
3. Allow older versions when fields are compatible.

## Replace Restore Workflow
1. Validate checksum (when present in manifest).
2. Close active Drift connection.
3. Stage incoming DB into a temporary file and validate SQLite header.
4. Create local backup copy of current DB (`bovara_db.pre_restore_backup`).
5. Replace active DB file with staged DB.
6. Reload `AppDatabase` in-memory via provider (no app restart).
7. On failure after swap, rollback using the local backup.

## Ganado field parity (export/import)
The following fields must roundtrip through JSON:
- `numeroArete`
- `nombre`
- `sexo`
- `tipo`
- `color`
- `estado`
- `notas`
- `fechaNacimiento`
- `fechaRegistro`
- `imagenUrl`
- `padreNombre`
- `areteBoton`
- `areteBandera`
- `raza`
