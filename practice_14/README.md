# Users — Practice 14: Ship It

The users app from Practices 11–13, ready to leave the laptop: a signed
release APK with its own id (`kz.gulnaz.users`), name, icon and splash, a
version the store accepts, the API host baked in at build time, and an
About screen that says which build you are holding.

**Try it on your phone:** download `app-arm64-v8a-release.apk` from the
[GitHub Release v1.0.1](../../releases) and open it on an Android phone.

## Run and build — four ways

```
flutter run                                              # defaults: local, public host
flutter run --dart-define=USE_FAKES=true                 # no network at all: two fake users
flutter run --dart-define-from-file=env/local.json       # local environment from a file
flutter build apk --release --dart-define-from-file=env/prod.json   # production
```

Staging-style, from the command line:

```
flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid
```

`lib/core/env.dart` is the only file that reads these values
(`grep -rn fromEnvironment lib/` prints only that file).

## The release

```
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` → the phone
- `build/symbols/` → archived next to the APK in `releases/<version>/`
  (outside git — symbols belong to one build)
- `.aab` → for Google Play only; it cannot be installed directly

## Signing (no secrets in this repo)

The upload key lives outside the project (`~/upload-keystore.jks`).
`android/key.properties` points to it and is gitignored, like `*.jks` and
`*.keystore`. Template:

```
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=/Users/<you>/upload-keystore.jks
```

## Pre-release checklist — the fourteen boxes

- [x] 1. **Identity:** `applicationId = "kz.gulnaz.users"`, reverse-domain, not `com.example` — `android/app/build.gradle.kts`
- [x] 2. **Version bumped:** `version: 1.0.1+2` in pubspec; Gradle reads `flutter.versionCode` / `flutter.versionName` — About shows `1.0.1 (2)`
- [x] 3. **Signed with my upload key**, not the debug key — `keytool -printcert` output in NOTES.md
- [x] 4. **Key never committed and backed up** — `.gitignore`; `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing; backup place in NOTES.md
- [x] 5. **Production config baked in** — `--dart-define-from-file=env/prod.json`; About shows `prod`
- [x] 6. **No debug-only UI or logs in release** — developer host switch and token tile behind `kDebugMode`; API logs behind `kDebugMode`
- [x] 7. **INTERNET permission** in the main `AndroidManifest.xml`
- [x] 8. **App name** "Users" — `android:label`, `CFBundleDisplayName`
- [x] 9. **Icon**, adaptive on Android — `flutter_launcher_icons`
- [x] 10. **Splash**, Android 12 included — `flutter_native_splash`
- [x] 11. **Shrunk and obfuscated** — `isMinifyEnabled = true`, `--obfuscate --split-debug-info`
- [x] 12. **Symbols archived** with the APK — `releases/1.0.1+2/symbols/`
- [x] 13. **Tested as a user would get it:** installed from the file (adb, release APK) on the emulator — no Android phone, see NOTES; mobile data, airplane mode, denied camera, rotation — `screenshot_about_release.png`
- [x] 14. **Quality gates green and published** — analyze 0, format clean, tests pass, layer grep empty (below); GitHub Release v1.0.1 — `screenshot_release_page.png`

## Quality checklist

```
$ flutter analyze
Analyzing practice_14...                                        
No issues found! (ran in 2.1s)

$ dart format .
Formatted 47 files (3 changed) in 0.34 seconds.

$ flutter test
00:02 +11: All tests passed!

$ sh tool/check_layers.sh
(no output)
```
