# Reading Tracker: final project

Find books in Open Library and keep your own shelf of them: what you want to read, what you are reading (with progress), and what you finished, rated and reviewed.

**Final project.** It continues Lab 2 (the instructor allowed the same app) and adds: a **Statistics** screen (`features/stats/`, three columns from 600 px), an **"On your shelf"** mark in the catalogue (the join of both APIs, `ShelfModel.hasBook`), an **AuthGate** widget with its own test, and [`docs/decisions.md`](docs/decisions.md).

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|
| ![on your shelf](docs/on_shelf.png) | ![statistics](docs/stats.png) |

**Demo (2 minutes, release 1.1.0):** [docs/demo.mp4](docs/demo.mp4) - sign in, search, add a book, the "On your shelf" mark, edit, statistics, dark mode, About.

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true                 # no network needed
flutter run --dart-define-from-file=env/local.json       # Open Library + my MockAPI shelf
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Release APK (arm64): see **Releases** → `final-v1.1.0`, which installs on any Android phone.

Login is fake: any email and a password of 8+ characters.

## Architecture (five lines)

- `features/<name>/`: screen, ChangeNotifier, repository and widgets per feature (catalogue, shelf, auth, settings, profile, about, home)
- `core/api/`: ApiClient with Uri.https, a 10 s timeout, the Bearer token from secure storage, and a sealed ApiException (6 subclasses)
- repositories behind `abstract interface class`; an Http… and a Fake… for each; only `main.dart` names Http…
- storage: shared_preferences (dark mode, default filter, photo path), secure storage (token), file cache in Documents (last search)
- `flutter test`: 46 tests covering models, MockClient error mapping, models with fakes, validators, and widget tests for every feature and the auth gate

## APIs

| Resource | Where | Base URL |
|---|---|---|
| Catalogue (read-only) | Open Library | `https://openlibrary.org/search.json`, `/works/{id}.json` |
| Collection (CRUD) | MockAPI.io | `https://6b183f33130972d84bdd303a.mockapi.io/api/v1/shelf` |

Postman screenshots of both are in `docs/postman/`.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| everything | Gulnaz Kassym | (solo, see TEAM.md) |

## Decisions

1. Open Library for the catalogue because its JSON has nested objects (links, authors) and a field with two shapes (`description`). *(Gulnaz)*
2. MockAPI for the shelf instead of Mockoon, because it is https and works from a real phone with no setup. *(Gulnaz)*
3. Two ApiClients over one http.Client, so the public catalogue never receives the token. *(Gulnaz)*
4. Search goes through the API's own `q=` with a 400 ms debounce in the model, never by filtering a downloaded list. *(Gulnaz)*
5. Every search answer carries a number, and an older answer is ignored, so a slow search never overwrites a newer one. *(Gulnaz)*
6. The shelf list changes only after the server answers (create returns the saved entry; delete removes after 200). *(Gulnaz)*
7. Filter and sort are a getter that builds a new list; the server's list is never mutated in place. *(Gulnaz)*
8. An unknown `status` from the server becomes "Want to read", so one odd row does not break the whole list. *(Gulnaz)*
9. Form rules are plain static functions (`ShelfValidators`), so a unit test calls them without a widget. *(Gulnaz)*
10. The fakes can fail with any ApiException (`failure:`), so the 503 widget test needs no network. *(Gulnaz)*

## Pre-release checklist (Lecture 14, fourteen boxes)

**Identity and version**
- [x] applicationId `kz.gulnaz.reading_tracker`, reverse-domain: `android/app/build.gradle.kts`
- [x] version bumped 1.0.0+1 → 1.0.1+2: `pubspec.yaml`, `CHANGELOG.md`, Releases `lab2-v1.0.0` and `final-v1.1.0`
- [x] app name "Reading Tracker" and my own adaptive icon: `AndroidManifest.xml`, `flutter_launcher_icons` in `pubspec.yaml`
- [x] splash for Android 12+: `flutter_native_splash` with `android_12` in `pubspec.yaml`

**Code and config**
- [x] flutter analyze 0, dart format clean, flutter test green: see "Quality checklist" below
- [x] no print() (`avoid_print` lint); ApiClient logs with `log()` only under `kDebugMode`
- [x] no secrets in the repo: `key.properties`, `*.jks`, `releases/` gitignored
- [x] only CAMERA and INTERNET; iOS camera and photo usage strings in `Info.plist`
- [x] https only (`Uri.https`), 10 s timeout on every request: `lib/core/api/api_client.dart`

**Build and test**
- [x] release build with `--dart-define-from-file=env/prod.json`
- [x] `--obfuscate --split-debug-info`; symbols archived in `releases/<version>/symbols` (kept locally, gitignored); signed with my upload key: `docs/signing.md`
- [x] installed from the APK on a real phone (Android), on mobile data
- [x] first launch, offline launch (`docs/offline.png`), a denied camera permission (dialog with Open settings), rotate (grid ≥ 600 px)
- [x] About shows the right version and host: `docs/screenshot_about_release.png` (1.0.1 (2002) · release · prod)

Planted crash, annotated: `docs/trace.md`. Packages with verdicts: `docs/packages.md`.

## Quality checklist

```
$ flutter analyze
Analyzing final_reading_tracker...                              
No issues found! (ran in 2.4s)

$ dart format .
Formatted 70 files (0 changed) in 0.26 seconds.

$ flutter test
00:05 +46: All tests passed!

$ sh tool/check_layers.sh
(no output)
```
