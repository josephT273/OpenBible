# OpenBible — AGENTS.md

Flutter Bible app using Cupertino (iOS-style) widgets, Provider state management, Drift SQLite ORM, and Hive for settings.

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

- **Entry**: `lib/main.dart` — `CupertinoApp` with `onGenerateRoute`
- **Tabs**: `lib/home_page.dart` — Home, Bible, Search, Notes, Settings (5 tabs)
- **State**: Provider via `MultiProvider` in `main.dart` (12 providers)
- **Routes**: `lib/utils/app_routes.dart` — static route constants + `onGenerateRoute`
- **Database**: Drift ORM (`lib/database/app_database_native.dart`) — schema v3 with migration. Run `build_runner` after table changes.
- **Settings/Registry**: Hive boxes (`settings`, `database_registry`)
- **Bible data**: Bundled SQLite in `assets/bible/` — loaded via `BibleProvider`
- **Study resources** (Strong's, cross-refs, commentaries, lectionaries): Downloaded on-demand from GitHub Releases to `~/.openbible/resources/` (Linux) or app docs dir (mobile). Access through `ResourceService`.
- **Theme**: 11 custom themes in `lib/theme/` — `AppThemeType` enum, `AppThemeProvider` persists to Hive
- **Fonts**: Batangas Bold, Benaiah (custom, not Material)
- **Arch pattern**: Screens/Pages → Providers → Repositories → Services → Database
- **Platform**: Android, iOS, Linux, macOS, Windows, Web (build via `./build.sh <platform>`)

## Testing quirks

- `integration/`, `fixtures/`, `golden/` directories are empty — no integration or golden tests yet
- Test helpers in `test/helpers/test_app.dart` provide `buildTestApp()` with `MockAppThemeProvider`
- Uses `mocktail` for mocking
- Single mock file exists: `test/mocks/mock_bookmark_database.dart`

## Key conventions

- `uses-material-design: false` — use `Cupertino*` widgets, never Material
- `use_build_context_synchronously: ignore` in `analysis_options.yaml`
- `AppThemeContext` extension on `BuildContext` provides `appThemeColors` / `appThemeProvider`
- Navigation uses `CupertinoPageRoute` (named routes via `AppRoutes`)
- Bible version switching triggers daily verse reload (`bibleProvider.onVersionChanged`)
- Beta-tester mode flag stored in Hive `settings` box (key `beta_tester_mode`)
- Shorebird configured for OTA updates (app_id in `shorebird.yaml`)
- Supabase schema in `database.sql` for notes/bookmarks sync (offline-first with Hive local storage)
