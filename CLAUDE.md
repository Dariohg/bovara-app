# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Bovara** is a Flutter-based cattle management app (ganado tracking) targeting Android (primary), iOS, Web, macOS, and Windows. It manages cattle records, health events, breeding, milk production, and activity logs — all stored locally in SQLite via the Drift ORM.

## Common Commands

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Build APK
flutter build apk --debug
flutter build apk --release

# Run tests
flutter test

# Lint / static analysis
flutter analyze

# Regenerate Drift database code (after schema changes)
dart run build_runner build --delete-conflicting-outputs

# Watch mode for code generation
dart run build_runner watch --delete-conflicting-outputs

# Regenerate app icons
dart run flutter_launcher_icons
```

> After modifying any `.dart` file annotated with `@DriftDatabase`, `@DataClassName`, or table definitions in `lib/core/database/`, run `build_runner build` to regenerate the `.g.dart` files.

## Architecture

The app follows a **feature-layered architecture** under `lib/`:

```
lib/
├── main.dart                  # App entry; Riverpod ProviderScope root
├── core/
│   ├── database/              # Drift database, tables, migrations (AppDatabase)
│   ├── navigation/            # GoRouter config (app_router.dart, routes.dart)
│   ├── services/              # Backup, PDF export, legacy data migration
│   ├── theme/                 # AppTheme
│   └── widgets/               # Shared widgets
└── features/
    ├── ganado/                # Cattle CRUD — the main feature
    ├── salud/                 # Veterinary/health events
    ├── reproduccion/          # Breeding records
    ├── produccion/            # Milk production logs
    ├── bitacora/              # Activity journal
    ├── home/                  # Dashboard
    └── settings/              # App settings
```

Each feature follows three layers:
- `data/` — Drift DAOs, Repositories, Table definitions
- `domain/` — Extensions, business logic helpers
- `presentation/` — Riverpod Providers, Screens, Widgets

## State Management

**Riverpod 2.x** (`flutter_riverpod: ^2.4.9`). Providers live in `features/<feature>/presentation/providers/`. Key pattern: derived/filtered state is built as computed providers (e.g., `groupedGanadoProvider` derives from filter + search + DB providers).

## Navigation

**GoRouter 13.x**. All routes are declared in `lib/core/navigation/routes.dart` and the router is built in `lib/core/navigation/app_router.dart`. Parameterized routes use `:id` segments (e.g., `/ganado_detail/:id`).

## Database

**Drift ORM** over SQLite. The single database class is `AppDatabase` in `lib/core/database/app_database.dart`.

- Current schema version: **11**
- Migration handlers are defined in `app_database.dart` — always add a new `MigrationStep` when changing a table schema, never reset the version
- Generated files (`*.g.dart`) must be committed and regenerated via `build_runner` after schema changes
- DB file on device: `bovara_db.sqlite` in the app documents directory

**Tables:** `ganado`, `ganado_fotos`, `eventos_salida`, `pesajes`, `eventos_sanitarios`, `eventos_reproductivos`, `produccion_leche`, `bitacora`

## Key Dependencies

| Purpose | Package |
|---|---|
| State management | `flutter_riverpod ^2.4.9` |
| Navigation | `go_router ^13.2.0` |
| Database ORM | `drift ^2.16.0` |
| Charts | `fl_chart ^0.66.0` |
| PDF generation | `pdf ^3.10.4` + `printing ^5.11.0` |
| Image handling | `image_picker`, `flutter_image_compress` |
| Backup/export | `archive ^3.3.7`, `share_plus ^7.2.1` |
| Localization | `intl ^0.20.2` (Spanish: es_MX, es_ES) |

## Platform Notes

- **Android:** Camera, storage, and media image permissions required — declared in `android/app/src/main/AndroidManifest.xml`
- **iOS:** `main.dart` includes image path repair logic to fix a green image rendering bug on iOS
- `android/local.properties` must have `sdk.dir` and `flutter.sdk` set for Android builds (not committed)
