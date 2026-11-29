# Repository Guidelines

## Project Structure

- `loommate/` is the Flutter project. The app starts in `lib/main.dart`. Tests live in `test/`, native resources in `android/` and `ios/`, and web icons in `web/icons/`. Declare new bundled Flutter assets in `pubspec.yaml`.
- `loommate-draft.html` is the standalone interactive prototype. Open it directly in a browser to check navigation, Vietnamese labels, and form behavior.
- `docs/design-guideline.md` defines visual rules, and `docs/components.html` shows component examples. Follow `tasks/plan.md` for the planned feature layout, implementation order, and acceptance scenarios.

## Build, Test, and Run

Run these commands from `loommate/`.

| Command | Purpose |
| --- | --- |
| `fvm flutter pub get` | Install dependencies from the package manifest. |
| `fvm flutter run` | Launch the app on a connected device or emulator. |
| `fvm dart format lib test` | Format application and test code. |
| `fvm flutter analyze` | Check Dart code using the configured `flutter_lints` rules. |
| `fvm flutter test` | Run the full Flutter test suite. |
| `fvm flutter build apk --debug` | Build an installable Android debug APK. |

## Coding Style and Tests

Use two-space indentation and let the Dart formatter handle wrapping. Name files with `lower_snake_case`, classes and widgets with `UpperCamelCase`, and methods and variables with `lowerCamelCase`.

Use `flutter_test` and name files `<feature>_test.dart`. The existing smoke test exercises the starter counter. When replacing it, test the actual launch flow. For finance changes, cover all affected views. For example, recording a debt repayment should update member balances while preserving total group spending. Run one test file with `fvm flutter test test/widget_test.dart`.

## Commits and Pull Requests

Git history is unavailable in this checkout. Use short, imperative commit subjects such as `Add group currency selector`. In a pull request, describe the affected flow, link a related issue if available, and list verification steps. Include a screenshot or recording for visible UI changes.

<!-- CODEGRAPH_START -->
## CodeGraph

When the repository root contains `.codegraph/`, use `codegraph_explore` or `codegraph explore "<symbol or question>"` before searching or reading source to locate code. Otherwise, use ordinary repository search and leave indexing to the user.
<!-- CODEGRAPH_END -->
