# StudyBoard

**Your semester, in order.** An open-source academic planner for high school and university. It works offline, with no accounts, no subscriptions, and your data stays on your device.

**[Try it on the web](https://crisswl.github.io/studyboard/)** · **[Download StudyBoard for macOS](https://github.com/Crisswl/studyboard/releases/latest)**

[Versión en español](README.md) · [Contributing guide](CONTRIBUTING.md) · [Code of conduct](CODE_OF_CONDUCT.md) · [Changelog](CHANGELOG.md)

## Why StudyBoard

- **Local-first**: everything is stored in a local SQLite database (Drift). No mandatory server, no telemetry.
- **No accounts**: no sign-up, passwords, ads, or “Pro” tiers. Every feature is part of the project.
- **Cross-platform**: web, desktop (macOS, Windows, Linux), and mobile (Android, iOS) built with Flutter.
- **Bilingual**: Spanish and English, with localized dates and strings.
- **Dark and light themes**: dark mode is the visual reference; light mode keeps the same hierarchy and accents.
- **Open source**: GPL-3.0-or-later.

## Current status

Version **0.4.5**: Phases 1, 2, and 3 complete, local-first with optional features that only activate through explicit setup.

| Area | Status |
| --- | --- |
| Responsive shell (sidebar, right rail, mobile drawer, bottom bar, FAB) | Available |
| Dark/light theme and persisted preferences | Available |
| Spanish/English localization | Available |
| Keyboard shortcuts (`⌘1–⌘5`, `⌘K` / `Ctrl+1–5`, `Ctrl+K`) | Available |
| Global search and “Add” sheet | Available (terms, subjects, deadlines and reminders, notes, study groups; plus “Add” for classes and more) |
| **Academic terms** (create, edit, activate, delete) | Available |
| **Subjects** with color and teacher | Available |
| **Schedule** with day, week, and month views | Available |
| **Tasks, exams, and reminders** with priority and notes | Available |
| **Agenda** grouped by day with filters and overdue column | Available |
| **Weighted grades**, average, and calculator | Available |
| **Attendance** by subject and day | Available |
| **Breaks** that hide classes and are excluded from `.ics` | Available |
| **Notes** with attachments stored in the local database | Available |
| **Focus timer** with history and optional subject | Available |
| **`.ics` export** of the active term | Available |
| Home, Explore, and Settings | Available with live data and honest empty states |
| **Study groups** with members, optional subject, and meeting note | Available |
| **Optional self-hosted sync** (your own server + token) | Available (requires setup) |
| **AI schedule scanning** with your own API key | Available (requires setup) |
| **Import schedule from PDF** (BUAP or any institution, local) | Available |
| **Compare terms and per-subject averages** | Available |

### Academic terms details

- Name length 1–80 characters, unique ignoring case and outer whitespace.
- `startDate <= endDate`, stored as `YYYY-MM-DD`.
- Types: school year, semester, trimester, quarter, bimester, and other.
- Only one active term at a time (partial unique index in SQLite).
- The first term activates automatically; activating another deactivates the previous one in a transaction.
- Soft delete; terms with live subjects cannot be deleted. Deleting the active term activates the most recent remaining one.

### Phase 1 and Phase 2 details

- **Subjects**: unique name per term, color from the built-in palette, optional teacher; deletion is blocked while classes, assessments, attendance, or focus sessions reference them.
- **Schedule**: weekly blocks with time and overlap validation per term; day, week, and month views. When creating a class you type the subject directly (or pick an existing one), it is created if it does not exist yet, and you can select several days (for example, Monday and Wednesday) to repeat the same subject, time, and room.
- **Assessments**: tasks, exams, and other items with date or time, priority, notes, optional reminder, and score/max/weight for averages.
- **Agenda**: grouped by day, with filters (all, tasks, exams, done) and an overdue panel.
- **Grades**: weighted average per subject and overall, plus a component calculator.
- **Compare terms**: overall and per-subject averages across every term using the same weighted formula as Grades, with the best average highlighted and subjects matched by name ignoring case.
- **Attendance**: per subject and day (present, late, absent, excused) with percentage and history.
- **Breaks**: inclusive date ranges that hide classes on Home, the rail, and the schedule, and are excluded from `.ics` via `EXDATE`.
- **Notes and attachments**: notes per subject with files up to 10 MB stored inside the local database; they can be downloaded or deleted.
- **Focus**: 25/5/15 timer with pause, reset, optional subject, save-progress, and history.
- **`.ics` export**: RFC 5545 calendar with recurring classes, assessments, reminders (`VALARM`), and line folding.

### Phase 3 details

- **Study groups**: created inside the active term with an optional subject, custom color, description, and meeting note. Members have a name and optional contact. Group names are unique per term; deleting a group also removes its members (soft delete). Everything stays in the local database.
- **Self-hosted sync**: enter your server URL and, optionally, a token. Nothing is sent until you press “Test connection” or “Sync now”. The client downloads a full JSON snapshot (`studyboard-sync` format v1), merges it by `id` and `updated_at` (newest wins), keeps soft deletes, and uploads the merged result. Conflicting active terms are resolved by the newest timestamp. Attachments travel as base64.
- **Reference server**: `tools/studyboard_sync_server.py` uses only the Python standard library, stores one snapshot per URL path, and supports bearer tokens, CORS, and atomic writes. It is not a managed service: put it behind HTTPS for real use.
- **AI schedule scanning**: configure an OpenAI-compatible endpoint, model, and your own API key (stored on this device). Choose a timetable image (up to 12 MB); the image is only sent when you press “Analyze”. Review the detected classes, remove any you do not want, and import them: missing subjects are created automatically and overlapping classes are skipped.
- **Import schedule from PDF**: in Settings → Data, choose your institution's timetable PDF (BUAP or any other). StudyBoard extracts the text on your device, offline, and recognizes day/time class lists, BUAP schedules with day codes, and tables with Monday–Friday columns. Review the preview, pick a section if the PDF contains several, and remove any classes you do not need before importing; missing subjects are created and overlapping classes are skipped. Scanned PDFs without selectable text are pointed to “Scan schedule with AI”.
- **Privacy of optional features**: StudyBoard does not relay or receive your AI key or synced data; they go directly to the provider or server you configure. The token and key are stored in the app's local preferences without extra encryption, so protect your device; the app only sends credentials over HTTPS (or to `localhost`).

#### Trying sync with the reference server

```bash
python3 tools/studyboard_sync_server.py \
  --port 8787 \
  --token my-secret-token \
  --data-dir ./studyboard-sync-data
```

In the app, open **Explore → Self-hosted sync** and use `http://127.0.0.1:8787/studyboard` with the token `my-secret-token`. The protocol and decisions are documented in [ADR 0003](docs/adr/0003-fase-3-sync-grupos-e-ia.md) (Spanish).

## Requirements

- Flutter **3.50.1** (Dart 3.14) or newer.
- The usual platform toolchain for desktop/mobile (Xcode for macOS/iOS, Android Studio for Android, etc.).

```bash
flutter --version
flutter doctor
```

## Running the app

```bash
cd studyboard
flutter pub get
```

### Web (fastest way to try it)

```bash
flutter run -d chrome
```

The web database uses `web/sqlite3.wasm` and `web/drift_worker.js`, both bundled in the repository.

### macOS

```bash
flutter run -d macos
```

### Ready-to-use macOS app (.app / .dmg)

To open StudyBoard as a double-clickable native app —without a terminal or Xcode— there is a small native Swift container with `WKWebView`, similar to Kubo. It serves the Flutter web build from a local server bound only to `127.0.0.1` and keeps data in the app's persistent web storage:

```bash
bash macos_app/build.sh              # builds build/StudyBoard.app
bash macos_app/scripts/make-dmg.sh   # builds dist/StudyBoard-<version>.dmg + SHA256SUMS.txt
bash macos_app/scripts/install.sh    # installs into /Applications (or ~/Applications)
```

- Requires macOS 13+, Flutter and the Apple Command Line Tools (`swiftc`, `codesign`, `sips`, `iconutil`); Xcode is not needed.
- The build works offline and the app makes no outgoing connections except for the optional sync and AI scanning features you configure and trigger.
- In-app downloads (`.ics` and attachments) use the native macOS save panel.
- The bundle icon and metadata live in `macos_app/Info.plist` and `assets/branding/icon.png`.
- The regular Flutter macOS target is still available: `flutter build macos --release`.

### Local web server

```bash
flutter run -d web-server --web-port 8080
```

### Mobile

```bash
flutter devices
flutter run -d <device-id>
```

### Production builds

```bash
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
flutter build macos --release
```

The web build uses a local CanvasKit (no CDN or third-party requests), splits code into chunks loaded when each section is opened, and can be hosted on any static host. The complete publishing guide (GitHub, GitHub Pages, Netlify, Cloudflare Pages, DMG, and checklist) is in [docs/RELEASE.md](docs/RELEASE.md).

## Tests

```bash
flutter test                # database/repository unit tests and widget tests
flutter analyze             # static analysis
```

Coverage includes:

- SQLite schema: thirteen tables, indexes, foreign keys, checks, and the single-active-term partial index.
- Repositories: periods, subjects, schedule, assessments and reminders, attendance, focus, breaks, notes and attachments, and study groups with members.
- Pure logic: weighted averages and the `.ics` builder (including line folding and `EXDATE`).
- Sync: snapshot export/import with base64 attachments, last-write-wins merge, delete propagation, active-term conflict resolution, HTTP errors, and client/service with a fake remote.
- AI scanning: response parser (JSON, Markdown fences, es/en keys, 12/24-hour times), OpenAI-compatible client with a mock HTTP client, importer with new subjects and overlaps.
- PDF schedule import: analyzer for day/time lists, BUAP schedules with day codes, day-column tables, and sections; real text extraction from PDFs generated in the test; handling of empty, non-PDF, oversized, damaged, or textless files; and widget flow with preview, section picker, errors, and missing active term.
- Lazy loading: loading and retry screen for sections that live in separate chunks.
- UI flows: live home, terms, breaks, notes with attachments, focus timer, `.ics` export, study groups, sync, scan preview and import, PDF import, mobile shell, language/theme switching, and Explore navigation.

## Project structure

```text
lib/
  app/                    Router, root app, theme, and color tokens
  core/                   Drift database, preferences, dates, base widgets, icons
  features/
    periods/              Term model, repository, providers, and UI (domain/data/presentation)
    home/                 Home dashboard
    shell/                Responsive shell: sidebar, right rail, drawer, bottom bar
    search/               “Add” and “Search” sheets
    explore/              Module directory
    settings/             Settings and term shortcut
    subjects/ schedule/ assessments/ agenda/   Phase 1 (domain/data/presentation)
    grades/ attendance/ breaks/ notes/ focus/ export/ compare/   Phase 2
    groups/ sync/ ai_scan/  Phase 3 (groups, sync, and AI scanning)
    schedule_import/      Local schedule import from PDF
  l10n/                   Spanish/English ARB files and generated localizations
assets/
  fonts/                  Bundled Plus Jakarta Sans (OFL)
  icons/                  Bundled Phosphor Icons (MIT)
  branding/               Master brand icon
macos_app/                Native macOS container (Swift + WKWebView) and .app/.dmg scripts
tools/                    Reference sync server (Python, standard library only)
docs/adr/                 Architecture decision records
docs/RELEASE.md           Publishing guide (web, GitHub, DMG)
```

### Architecture

- **Feature-first, three layers**: `domain` (models and contracts), `data` (Drift and repositories), `presentation` (Riverpod + widgets).
- **Riverpod 3** for state and dependency injection.
- **go_router** with a shared `ShellRoute`.
- **Drift** with thirteen tables: `academic_periods`, `subjects`, `class_blocks`, `schedule_exceptions`, `assessments`, `reminders`, `attendance_records`, `focus_sessions`, `period_breaks`, `notes`, `attachments`, `study_groups`, `study_group_members`; UUIDv7 IDs, UTC millisecond timestamps, soft deletes, and v1→v4 migrations.
- **Material 3** via Flutter 3.50+'s `material_ui` package, with Phosphor icons bundled for offline use.
- Strings live in `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`.

### Code generation

```bash
flutter gen-l10n                  # regenerates lib/l10n/generated/
dart run build_runner build       # regenerates Drift *.g.dart files
```

## Privacy

StudyBoard needs no connection or account and works offline. Study groups are stored only on the device. Sync and AI scanning are **optional** and only activate when you configure a server or provider and trigger an explicit action: at that point the data (or the timetable image) is sent directly to the destination you choose, with no StudyBoard intermediary. The URL, token, and API key are stored unencrypted in the device's local preferences and are only sent over HTTPS (or to `localhost`); there is no telemetry or account system.

## Roadmap

- **Phase 1 (MVP)** ✅: academic terms, subjects with color/teacher, day/week/month schedule views, tasks, exams, reminders, agenda with filters and overdue column.
- **Phase 2** ✅: weighted grades, average and calculator, attendance, breaks, notes and attachments, focus timer, `.ics` export, and comparing terms and averages.
- **Phase 3** ✅: optional self-hosted sync, study groups, and AI schedule scanning with the user's own API key.
- **PDF schedule import** ✅: local reading of BUAP or any institution's PDFs, with preview, section picker, and import into the active term.
- **Publishing** ✅: optimized, self-contained web build, macOS app with DMG, and CI, Release, and GitHub Pages deployment automated in `.github/workflows/`.

See [CHANGELOG.md](CHANGELOG.md) for released increments.

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Commits follow Conventional Commits and carry a `Signed-off-by` trailer (DCO).

## License

[GPL-3.0-or-later](LICENSE). Plus Jakarta Sans is distributed under the SIL Open Font License and Phosphor Icons under MIT; their licenses live in `assets/fonts/OFL-PlusJakartaSans.txt` and `assets/icons/LICENSE-Phosphor.txt`.

StudyBoard is an original project: its name, mark, copy, icons, and design are its own.
