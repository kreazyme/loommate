# Repository Guidelines

## Project Structure

- `app/` is the Flutter project. The app starts in `lib/main.dart`. Tests live in `test/`, native resources in `android/` and `ios/`, and web icons in `web/icons/`. Declare new bundled Flutter assets in `pubspec.yaml`.
- `loommate-draft.html` is the standalone interactive prototype. Open it directly in a browser to check navigation, Vietnamese labels, and form behavior.
- `docs/design-guideline.md` defines visual rules, and `docs/components.html` shows component examples. Follow `tasks/plan.md` for the planned feature layout, implementation order, and acceptance scenarios.

## Build, Test, and Run

Run these commands from `app/`.

| Command | Purpose |
| --- | --- |
| `fvm flutter pub get` | Install dependencies from the package manifest. |
| `fvm flutter run` | Launch the app on a connected device or emulator. |
| `fvm dart format lib test` | Format application and test code. |
| `fvm flutter analyze` | Check Dart code using the configured `flutter_lints` rules. |
| `fvm flutter test` | Run the full Flutter test suite. |
| `fvm flutter build apk --debug` | Build an installable Android debug APK. |

## Flutter pages and routing

Paths are relative to `app/`. Give every screen its own lower-snake-case folder directly under `lib/pages/`. Include all three entries, even for a simple page.

```text
lib/pages/<screen_name>/
  <screen_name>_page.dart
  <screen_name>_provider.dart
  widgets/
```

- The page file owns the routed widget, layout, navigation, dialogs and feedback. Keep page-specific components in its `widgets/` folder. Track an empty widgets directory with `.gitkeep` until the first widget is added.
- The provider file supplies the page's data, presentation state, configuration or commands. A pure function is sufficient for a derived value. Use an observable provider when several widgets need to react to changes. Keep navigation and `BuildContext` in the page.
- Start at `lib/main.dart`. It constructs the repository, injects it into `LoomDataProvider`, and passes the loaded provider to `LoomApp` in `lib/application.dart`. Register each route with its concrete page there. The existing template router in `lib/common/app_router.dart` is separate.
- Preserve the `/:page` and `/g/:group/:page[/:id]` URL shapes. For new root pages or detail routes, check the root-page allowlist and back-navigation fallback in `lib/common/screen.dart`. Exercise the visible entry point, a direct link, back navigation, missing records and read-only groups as applicable.
- Use `lib/common/widgets/` for presentation reused across pages and `lib/data/` for shared persistence, domain functions and platform adapters. Keep screen code under `lib/pages/`. Do not recreate the `lib/features/` or `lib/loom/` directories.

## Providers and dependency ownership

- Scope transient drafts, selections and password visibility to the active page. Pass dependencies through constructors. Derive summaries from the current committed records.
- Create observable models at the nearest shared owner, rebind replaced dependencies in `didUpdateWidget` and release listeners, subscriptions and controllers in `dispose`. For template pages that use Riverpod, watch dependencies for rebuilds and read them for commands.
- Guard duplicate submissions, preserve drafts after failures and release busy state on every completion path. Use the shared screen save helper for form validation and persistence feedback. Check `mounted` before navigation or feedback after an await.

## Repositories, services and persisted data

- Inject repository instances into providers. Keep demo fixtures and simulated external responses in the repository layer. The app uses `PreferencesLoomRepository` with a `DemoLoomRepository` fallback on first launch. Tests can inject an isolated repository per case. Avoid singleton data access in pages and providers. Introduce `lib/data/repositories/<subject>_repository.dart` when callers need a reusable business-data operation or when a new data source needs mapping into domain values. Name the class `<Subject>Repository` and methods for caller intent, such as `itemsForGroup(groupId)` or `markPacked(groupId, itemId)`. Add an interface when a second implementation or test fake needs the contract.
- Inject the store or service into the repository. Let the service handle the external API or plugin and its raw response. Let the repository handle mapping, defaults and data-access failures. Return domain values or read-only projections to consumers. Keep widget imports, UI messages and navigation out of these layers.
- For local records, route each logical edit through one awaited `LoomDataProvider.change`. Look up the target by ID in the callback's working copy and apply all related changes there. A successful preferences write publishes the snapshot and notifies listeners. Propagate failed saves so the caller can offer a retry. All views of a group must read the same committed data.
- Preserve existing `loommate.local.v1` records when evolving fields. Supply defaults for absent fields on read and update new-record construction and `assets/demo/groups.json` as appropriate. The template’s `OnboardingRepository` manages a separate preference. Keep group records under the store's persistence contract.
- Store money in integer minor units. Reuse `scale`, `distribute`, `balances` and `money` for currency scale, splitting, balances and display. Apply business invariants at the mutation boundary so every entry point observes the same rules.

## Helpers and shared code

- Start with a private function beside its caller. Extract a public helper when multiple callers need the same behavior or a domain rule warrants independent tests. Name the file for the operation or concept, such as `split_amount.dart`. Use lower-camel-case verbs for actions and predicates that read as questions, such as `isEditable`.
- Give pure helpers explicit inputs and a return value. Pass in dates or other variable inputs when reproducible results matter. Keep them independent of widget context, global mutable state and I/O. Reuse the existing record, date and money functions under `lib/data/` before adding equivalents.
- Keep layout and dialog helpers in presentation code. A confirmation dialog can return the user's choice, then the caller invokes the command. Extract a widget when the shared UI owns state, focus, semantics or a lifecycle.
- Give side-effecting helpers a clear owner and an operation-specific API. For platform differences, follow `decode_native.dart` and `decode_web.dart`, which expose the same `decodePhoto` signature behind a conditional import. Release owned plugin resources even when an operation fails.
- Keep helpers with their feature until a second feature needs them. Shared code should take inputs from callers and remain independent of the features that import it. Avoid accumulating unrelated functions in a generic `utils.dart` or a static helper class.

## Testing these boundaries

| Unit under change | Check |
| --- | --- |
| View model | Inject a controllable store or fake repository. Verify visible state through success, failure and retry, including duplicate submissions for save commands. |
| Repository or store | For persisted changes, load through mock preferences, edit and reload. Cover older records with missing fields when changing the schema. Verify that a failed write leaves the committed state intact. |
| Service or platform adapter | Exercise response mapping and relevant failure cases with a fake client or platform boundary. Check resource cleanup when the adapter owns a controller. |
| Pure helper | Use input/output cases for the rule's boundaries, such as uneven splits, zero weights and currency precision. |
| UI helper or provider wiring | Pump the consuming widget with its dependency and exercise the interaction. Verify that the intended consumer updates and that failure feedback leaves the form usable. |

## Naming and file length

- Use `lower_snake_case` for files and folders, `UpperCamelCase` for types, and `lowerCamelCase` for members, locals and constants. Match a file to its main type, for example `packing_list_page.dart` and `PackingListPage`. Use a leading underscore for library-private helpers. Keep Dart identifiers in English and user-facing copy in Vietnamese.
- Use two-space indentation and let `fvm dart format` wrap code. For new handwritten production Dart files, aim for 200 lines or fewer, with a limit of 300 physical lines after formatting, including imports, comments and blank lines. Check with `wc -l <file>`. Generated files are exempt.
- When a file would exceed the limit, extract a cohesive widget, view model or domain calculation. For an existing oversized file, keep fixes local and put substantial new behavior in focused files. Keep tests grouped by user flow and split unrelated scenarios into separate test files.

## Theme and components

- Apply the Material 3 theme configured by `LoomApp`. Read standard roles from `Theme.of(context).colorScheme` and `textTheme`. Reuse the shell's semantic colors (`gain`, `loss`, `muted`, `glass`, `line`) and helpers such as `layout`, `card`, `field` and `btn` where accessible. Promote a shared token or widget to an importable file when an independent feature also needs it.
- Use `docs/design-guideline.md` and `docs/components.html` at the repository root for new components. Use 18 logical pixels for phone page insets, 16 for card padding and 8 for control radii. Use solid surfaces for dialogs and input fields. Pair gain/loss colors with a sign or Vietnamese label. Check long labels and large text on narrow screens.

## Tests

Use `flutter_test` and name files `<feature>_test.dart`. Follow `test/flows_test.dart` to seed mock preferences, load the data provider with an injected repository and pump `LoomApp(dataProvider: provider)`. Test domain calculations directly and use widget tests for navigation and changes visible across screens. For example, a repayment must update member balances, preserve group spending and survive reloading the store. Run the existing flow suite with `fvm flutter test test/flows_test.dart`. For Flutter code changes, format the edited Dart files, run `fvm flutter analyze` and run the full test suite.

## Commits and Pull Requests

Use short, imperative commit subjects such as `Add group currency selector`. In a pull request, describe the affected flow, link a related issue if available, and list verification steps. Include a screenshot or recording for visible UI changes.

<!-- CODEGRAPH_START -->
## CodeGraph

When the repository root contains `.codegraph/`, use `codegraph_explore` or `codegraph explore "<symbol or question>"` before searching or reading source to locate code. Otherwise, use ordinary repository search and leave indexing to the user.
<!-- CODEGRAPH_END -->
