# OpenBible

A cross-platform Flutter Bible application built with Material 3, Provider, and Drift/SQLite.

## Features

- **Offline Bible Reading:** Bundled KJV SQLite database plus on-demand translation downloads via Bible Manager.
- **Study Resources:** Strong's Concordance, Cross References, Catena Commentaries, and Lectionaries downloaded on demand from GitHub Releases with HTTPS + SHA-256/integrity verification.
- **Notes, Bookmarks & Highlights:** Local note-taking, verse bookmarks, and verse highlighting.
- **Reading Plans & Streaks:** Custom reading schedules, progress tracking, daily verse widget, and local notifications.
- **Cross-Platform:** Android, iOS, Linux, macOS, Windows, and Web (note: web currently uses an in-memory `AppDatabase` implementation).
- **Backup & Restore:** Export/import user data via `DataTransferService`.

## Quick Start

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs  # Drift codegen
flutter run
```

## Static Analysis & Tests

```bash
flutter analyze
flutter test
```

## Architecture Overview

- **Entry & Telemetry:** `lib/main.dart`, `lib/services/telemetry_config.dart`
- **Navigation:** `lib/home_page.dart`, `lib/utils/app_routes.dart`
- **State Management:** `Provider` (`lib/providers/`)
- **Persistence:** `lib/repositories/persistence_contracts.dart`, `lib/database/` (Drift/SQLite on native, in-memory `AppDatabase` on web)
- **Security & Downloads:** `lib/services/download_security.dart`, `lib/services/database_download_service.dart`, `lib/services/database_verification_service.dart`
- **Sync Status:** See [SYNC_FEATURES.md](SYNC_FEATURES.md) for implemented local sync queues vs. planned Supabase integration.
