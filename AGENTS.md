# OpenBible — AGENTS.md

Flutter Bible app using Material 3 design, Provider state management, and Drift SQLite ORM (with legacy Hive migration).

## Quick start

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs  # Drift codegen
flutter pub run flutter_launcher_icons                           # Launcher icons
flutter run
```

## Dev commands

| Command | Purpose |
|---|---|
| `flutter analyze` | Lint + static analysis |
| `flutter test` | Run all tests |
| `flutter test test/unit` | Unit tests only |
| `flutter test test/widget` | Widget tests only |
| `./build.sh linux` | Build Linux release |
| `./build.sh android -v 1.0.2+3` | Versioned Android APK |
| `./build.sh linux --deb` | Build + package .deb |
| `./build.sh linux --appimage` | Build + package AppImage |

## Architecture

- **Entry**: `lib/main.dart` — `MaterialApp` with `onGenerateRoute`
- **Tabs**: `lib/home_page.dart` — Home, Bible, Search, Notes, Settings (5 tabs using Material 3 NavigationBar)
- **State**: Provider via `MultiProvider` in `main.dart` (12 providers)
- **Routes**: `lib/utils/app_routes.dart` — static route constants + `onGenerateRoute` (MaterialPageRoute)
- **Database**: Drift ORM (`lib/database/app_database_native.dart`) — schema v4 with migration. Run `build_runner` after table changes. Web uses an in-memory `AppDatabase` (`lib/database/app_database_web.dart`). Shared persistence interfaces live in `lib/repositories/persistence_contracts.dart` and `lib/database/bookmark_database.dart`.
- **Settings/Registry**: Backed by Drift `UserSettings` and `InstalledDatabases` tables via `SettingsService` and `DatabaseRegistryService` (legacy Hive boxes migrated via `MigrationService`).
- **Bible data**: Bundled SQLite in `assets/bible/` — loaded via `BibleProvider`
- **Study resources** (Strong's, cross-refs, commentaries, lectionaries): Downloaded on-demand from GitHub Releases to `~/.openbible/resources/` (Linux) or app docs dir (mobile). Access through `ResourceService`.
- **Theme**: 11 custom themes in `lib/theme/` — `AppThemeType` enum, `AppThemeProvider` persists to Hive, full Material 3 ColorScheme & TextTheme
- **Fonts**: Batangas Bold, Benaiah (custom, not Material)
- **Arch pattern**: Screens/Pages → Providers → Repositories → Services → Database
- **Platform**: Android, iOS, Linux, macOS, Windows, Web (build via `./build.sh <platform>`)

## Testing quirks

- `integration/`, `fixtures/`, `golden/` directories are empty — no integration or golden tests yet
- Test helpers in `test/helpers/test_app.dart` provide `buildTestApp()` with `MockAppThemeProvider`
- Uses `mocktail` for mocking
- Single mock file exists: `test/mocks/mock_bookmark_database.dart`

## Key conventions

- `uses-material-design: true` — use Material 3 widgets (`Scaffold`, `AppTopBar`, `AppCard`, `AppDialog`, `AppBottomSheet`), never glassmorphic blur
- `use_build_context_synchronously: ignore` in `analysis_options.yaml`
- `AppThemeContext` extension on `BuildContext` provides `appThemeColors` / `appThemeProvider`
- Navigation uses `MaterialPageRoute` (named routes via `AppRoutes`)
- Bible version switching triggers daily verse reload (`bibleProvider.onVersionChanged`)
- Beta-tester mode flag stored via `SettingsService` (key `beta_tester_mode`)
- Shorebird configured for OTA updates (app_id in `shorebird.yaml`)
- Supabase schema in `database.sql` for planned notes/bookmarks sync (local sync queues only; cloud sync not yet implemented — see `SYNC_FEATURES.md`)
