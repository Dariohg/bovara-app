# Drift Schema Source of Truth

## Scope
This document defines the single source of truth for local persistence schema in Bovara.

## Canonical Sources
1. Table definitions:
   - `lib/features/ganado/data/ganado_tables.dart`
   - `lib/features/salud/data/salud_tables.dart`
   - `lib/features/reproduccion/data/reproduccion_tables.dart`
   - `lib/features/produccion/data/produccion_tables.dart`
   - `lib/features/bitacora/data/bitacora_tables.dart`
2. Database composition + migrations:
   - `lib/core/database/app_database.dart`
3. Generated artifacts (never edited manually):
   - `lib/core/database/app_database.g.dart`
   - `lib/features/**/data/*_dao.g.dart`

## Current Contract
- `schemaVersion`: `15`
- Last schema change:
  - v15: add `ganado.raza` (`TEXT NULL`)

## Managed Tables
1. `ganado`
2. `ganado_fotos`
3. `eventos_salida`
4. `pesajes`
5. `eventos_sanitarios`
6. `eventos_reproductivos`
7. `produccion_leche`
8. `bitacora`
9. `medicamentos`

## Migration Rules
1. Never edit `.g.dart` by hand.
2. Any table/column/index change requires:
   - update table definition file,
   - bump `schemaVersion`,
   - add migration block in `onUpgrade`,
   - regenerate drift code.
3. Keep migration blocks ordered by version (`if (from < X)` ascending).
4. Validate that generated schema includes all new fields before merging.

## Validation Checklist (per schema change)
1. `dart run build_runner build --delete-conflicting-outputs`
2. confirm field appears in `app_database.g.dart` (`$columns`, data class, companion)
3. run `flutter analyze`
4. run migration tests from at least the previous version with existing row data
