# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project

TrainWise is a mobile-first gym, body and food tracker in Flutter, for Android (APK, the owner's main app) and the web (GitHub Pages). It is the sibling of FinWise (`..\FinWise`, a read-only reference: never change it).

**Local first:** everything is saved in a local database and shown from it. A Google Sheet in the user's Drive is the backup, synced in the background (from phase 2).

When choices conflict: no logged data is ever lost, then speed during a workout, then ease of use, then looks, then number of features.

Docs, kept up to date in the same commit as the change:

- `docs/REQUIREMENTS.md`: product, decisions and phases
- `docs/sheet-schema.md`: the spreadsheet (describes `sheet_schema.dart`)
- `docs/template-changelog.md`: versions of the generated sheet
- `docs/picture-credits.md`: author and license of every built-in exercise picture
- `docs/google-setup.md`: Google Cloud project, signing key, publishing
- `DESIGN_SYSTEM.md`: colors, sizes, components

**Status:** all five phases of the MVP are built. Later ideas are in `docs/REQUIREMENTS.md`, 3.5; ask the owner before starting one.

## Commands

```bash
flutter pub get
flutter run -d chrome --web-port 8080     # port must match a Google origin
flutter test
flutter analyze                           # zero issues, keep it so
dart format lib test tool
flutter gen-l10n                          # after changing .arb files
dart run build_runner build               # after changing lib/data/database.dart
dart run tool/build_web.dart              # web build WITH offline support
cd tool/e2e && npm ci && node offline_test.js   # after the web build
powershell -ExecutionPolicy Bypass -File tool\deploy.ps1   # install on the phone over Wi-Fi
```

Never use plain `flutter build web` for a release: without `tool/build_web.dart` the service worker stays empty and the app doesn't open offline. Generated code (`*.g.dart`, `app_localizations*.dart`) is committed; CI checks it.

CI (Flutter 3.47.1, same as FinWise) runs format, analyze, tests, the web build, the offline test in Chrome, an APK build and a secret scan.

## Architecture

```
pages / widgets -> AppState -> TrainRepository (session, settings)  -> TwDatabase
                        |     TrainingRepository (training data)         (drift, SQLite)
                        |     ProgressRepository (body, goals, charts)        |
                        |     FoodRepository (foods, meals, food log)         |
                        |                                                     |
                        |                                                   Outbox
                        +-> SyncService <-------------------------------------+
                        +-> SheetSetupService -> SheetsGateway -> Google Sheets / Drive
```

- **UI rule:** pages read and write only through the repositories and `AppState`. `LiveData` reloads a page's data after every change, but only while the page is visible, so logging a set never recalculates charts; `context.change` runs a write and shows an error when it wasn't stored. Nothing in the UI waits for the network, except the first sign-in.
- **Start:** `main.dart` opens the database and reads the session. With a session the app opens directly; Google is not contacted. On the web the sign-in plugin itself requests a Google script at start; offline that fails, so `ensureGoogleScript()` runs before every Google call.
- **Database:** `lib/data/`. Android: SQLite file, WAL, `synchronous = FULL`. Web: SQLite on IndexedDB; drift completes a write only after IndexedDB did. A schema change raises `schemaVersion` with a migration; never drop or recreate a table with user data. If the database can't be opened or isn't lasting, the app stops with a message and deletes nothing.
- **`web/sqlite3.wasm` and `web/drift_worker.js`** come from the drift release of the same version as in `pubspec.lock`. Update all three together.
- **Service worker:** `web/sw.js`, completed by `tool/build_web.dart` with a file list and version. A new version takes over only after the app was closed. Flutter's own worker only unregisters itself and isn't shipped.
- **Writing:** always through `TwDatabase.upsert`. Drift's `insertOnConflictUpdate` skips null values, so a cleared field or an undone deletion would not be stored.
- **Synced tables** use `SyncColumns`. Every write goes through `SyncedStore.put` inside a transaction, which also adds the record to `Outbox`; take `updatedAt` from `stamp()`, so it always rises. Deleting sets `deletedAt`. Planned sets (not done) aren't queued. A new synced table also goes into `syncTables()`.
- **Sync:** `SyncService` reads the ids in the sheet, then sends a batch as one `batchUpdate` that applies completely or not at all. An outbox row goes only after Google confirmed it, and only if the record wasn't changed meanwhile (`rev`). The latest `updatedAt` wins. A failure only changes the cloud icon.
- **Google sign-in in the background** never opens a window: `GoogleAuthService.client()` throws `SignInExpired`, and the user reconnects from the cloud icon. On the web that is needed after every reload.
- **Restore:** signing in with an existing sheet fills the database and saves the session in one transaction.
- **Calculations** (strength trend, averages, streaks, forecasts, goals) are pure functions in `lib/utils/progress.dart` and `strength.dart`, with tests. They run over all sets ever done: keep them linear, and load only needed columns.
- **Calendar dates** (`BodyLog.date`, goal dates) are stored as text `yyyy-mm-dd` (`dayKey`), so a time zone change never moves them.
- **Exercise pictures:** `lib/data/exercise_pictures.dart` maps a catalog id to a bundled WebP in `assets/exercises/` (wger, CC BY-SA). Shown through `ExercisePictureView`; the credit is shown on the exercise and listed in `docs/picture-credits.md`. Check every new picture by eye; skip AI-generated ones, watermarked ones and ones without a named author. Never fetch pictures at run time.
- **Exercise names:** `exerciseCatalog` holds both languages. Never change an `id`.
- **Built-in foods:** `assets/foods.csv`, per 100 g, names in both languages. Never change an `fdc_id`. Logging one copies it to the user's foods.
- **Food log:** every entry keeps its own numbers, so changing a food never changes past days. Null means not known, not zero. Averages count only logged days and say how many.
- **First sign-in:** `SheetSetupService.ensureSpreadsheet()` searches Drive, and creates the sheet only after a search that succeeded and found nothing. The sheet is created in one request, so it is never half-made. The session is saved only after that.
- **Sheet:** addressed only through named ranges from `SheetSchema`.

## Rules

- **Public repository.** Never commit `.xlsx` files, real training or body data, `android/key.properties`, keystores or client secrets. Tests use invented data.
- **Shared origin:** FinWise and TrainWise both live on `velbl.github.io`. Every database and cache name starts with `trainwise`. Never clear all browser storage, and don't use localStorage.
- **Never change** the application id `io.github.velbl.trainwise` or the signing key: Android would need an uninstall, which deletes the data.
- Google scopes stay `email` and `drive.file`. Others need Google verification.
- UI text goes in both `.arb` files. Serbian is Latin script. Exercises and foods have names in both languages.
- **Accessibility:** `test/accessibility_test.dart` visits every screen in both languages: touch targets of at least 48 px with a name, and no overflow at double text size. Add new screens to it. Text needs a contrast of 4.5; `textDisabled` is only for icons and decoration.
- **First steps** (`GetStartedCard`) are ticked off from the data itself, not from flags.
- Colors, font sizes and radii come from the theme and the `Tw*` tokens; a test enforces it for pages and widgets.
- SnackBars only for errors and undo. Home tiles use `AppNav.goTo`; push pages only for details.
- Plural texts use `{count}`; Flutter prints `#` as it is. Serbian texts don't assume the user's gender.
- `debugPrint`, never `print`. Accept comma and dot in numbers. Days are local calendar dates.
- Bump the build number in `pubspec.yaml` and `lib/app_version.dart` on every install.
- Feature branches and pull requests; master deploys to Pages. Ask the owner before creating repositories, pushing or changing Google Cloud settings.
- Releases are quarterly tags `vYYYY.Q`, as in FinWise.

## Not covered by tests

The real Google calls (`GoogleAuthService`, `GoogleSheetsGateway`) need a manual sign-in. Logic around them is tested with `FakeGateway`.
