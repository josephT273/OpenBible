# Contributing to OpenBible

Thank you for helping make Scripture more accessible. Code, bug reports, testing, translation and documentation are all welcome.

## Ways to help

- **Report a bug** or **suggest a feature** by opening an issue.
- **Test** on a device or platform, especially iOS, macOS and low-end Android phones.
- **Improve the code**, tests or documentation.
- **Review Bible texts**, especially Amharic and other Ethiopian languages.

## Reporting a bug

Search the existing issues first. Then include:

- App version (Settings → About)
- Platform, OS version and device
- Steps to reproduce
- What you expected and what happened
- Screenshots or logs, with personal information removed

Report security problems privately, as described in [SECURITY.md](SECURITY.md).

## Set up your environment

You need Git and the stable [Flutter SDK](https://docs.flutter.dev/get-started/install). Run `flutter doctor` to check the tools for your target platform. iOS and macOS builds need a Mac with Xcode.

Fork the repository on GitHub, then:

```bash
git clone https://github.com/<your-username>/openbible.git
cd openbible
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Project layout

| Folder | Contents |
| --- | --- |
| `lib/pages`, `lib/screens`, `lib/widgets` | Interface |
| `lib/providers` | State (Provider) |
| `lib/repositories` | Data access |
| `lib/services` | Downloads, backup, notifications, settings |
| `lib/database` | Drift/SQLite (in memory on web) |
| `lib/theme` | Themes and design tokens |
| `assets` | Bundled texts, fonts and images |
| `test` | Unit and widget tests |

The usual flow is Screens → Providers → Repositories → Services → Database.

## Making a change

1. Open an issue before a large change, so we can agree on the approach.
2. Create a branch from `main`, such as `fix/search-crash` or `feat/amharic-ui`.
3. Keep each pull request to one topic.
4. Add or update tests for behaviour you change.

## Code guidelines

- Format with `dart format` on the files you change.
- Use Material 3 and the shared widgets, such as `AppTopBar`, `AppCard`, `AppDialog` and `AppBottomSheet`. Do not add new glass or blur effects.
- Take colours from the app theme instead of hard-coding them.
- If you change database tables, increase the schema version, add a migration and run `build_runner` again.
- Features should work offline where possible. Consider all six platforms, including web.
- Never commit keys, keystores, passwords or device logs.

## Checks before a pull request

```bash
flutter analyze
flutter test
```

To build a release for one platform, use `./build.sh <platform>`, for example `./build.sh linux`.

## Commit messages

Use short [Conventional Commits](https://www.conventionalcommits.org/):

```
feat(search): add book filter
fix(android): correct widget layout
docs: update setup steps
```

## Pull requests

In the description, say:

- What changed and why
- The issue it closes, such as `Closes #12`
- The platforms you tested
- Include screenshots for interface changes

A maintainer will review it and may ask for changes.

## Bible texts, fonts and data

Do not add a Bible text, font or dataset unless its license allows us to share it. In the pull request, give:

- Name, language and rights holder
- Source link
- License or written permission
- Required attribution

Record translations in [TRANSLATIONS.md](TRANSLATIONS.md). Free to read online does not mean free to redistribute.

## Conduct

Be respectful and patient. People of every background, tradition and skill level are welcome. Harassment and personal attacks are not accepted.

## License

By contributing code, you agree that it is released under the [MIT License](LICENSE). Texts, fonts and data keep their own terms, described in [NOTICE.md](NOTICE.md).