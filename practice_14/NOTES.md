# Practice 14 — Ship It — NOTES


## Level 1: identity and version

`android/app/build.gradle.kts`:

```
namespace     = "kz.gulnaz.users"
applicationId = "kz.gulnaz.users"
minSdk      = flutter.minSdkVersion
targetSdk   = flutter.targetSdkVersion
versionCode = flutter.versionCode    // read from pubspec, never typed here
versionName = flutter.versionName
```

`MainActivity.kt` moved to `kotlin/kz/gulnaz/users/`, because the manifest
says `.MainActivity` (relative to the namespace).

**`version: 1.0.0+1`, two halves:**

| Half | Android | iOS | Who reads it | Rule |
|---|---|---|---|---|
| `1.0.0` | `versionName` | `CFBundleShortVersionString` | people (store page, About) | semantic: major.minor.patch |
| `+1` | `versionCode` | `CFBundleVersion` | the store and the OS | an integer that **must go up on every upload** |

The store never compares `1.0.0` strings; it compares the build number. An
upload with the same or a lower build number is rejected, and the OS
refuses to "update" to a lower `versionCode`.

**Test:** About showed `1.0.0 (1) · debug · local · jsonplaceholder.typicode.com`.
After `version: 1.0.1+2` and a hot restart → `1.0.1 (2)`. One file edited.

**Break it on purpose:** I hard-coded `versionCode = 1` in Gradle and set
pubspec to `+3`. About still said `(1)`. That is the lecture's rejected third
upload: the store would see build 1 again. I put back `flutter.versionCode`.

## Level 2: a key you never commit

- `.gitignore` got `*.jks`, `*.keystore`, `**/android/key.properties`,
  `**/env/*.local.json`, `**/releases/`. I committed it **before** the key
  existed.
- The key was created outside the project:
  `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
- **Backup:** Google Drive (personal) + USB stick. The password is not written here.
- `build.gradle.kts` loads `android/key.properties` into `keystoreProperties`,
  `signingConfigs { create("release") }`, and
  `buildTypes.release { signingConfig = signingConfigs.getByName("release"); isMinifyEnabled = true }`.
  `getByName("debug")` in the release block was the mistake to look for, and it is gone.

`keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`:

```
$ keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk
Not a signed jar file        ← minSdk ≥ 24: only v2/v3 signature, no v1 JAR signature

$ apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
Signer #1 certificate DN: CN=Gulnaz Kassym, OU=Student, O=KBTU, L=Almaty, ST=KZ, C=KZ
Signer #1 certificate SHA-256 digest: 335694aa59770b43502414916e65be418884034ca7e60fb40ca280d6d9e809e8
```

`git status` shows neither `android/key.properties` nor the `.jks`.

**If I had committed the key and `key.properties`:** a classmate could
build their own APK with my `applicationId`, sign it with my key and give it
to my users. Android would accept it as an **update of my app**, with access
to my app's data, its saved token and its permissions. Without Play App
Signing, I could not revoke this: the key is the app's identity forever.

**Play App Signing:** Google keeps the real *app signing key*, and mine is
only the *upload key*. If the upload key leaks or is lost, Google can reset
it, users never notice, and nobody can sign updates with Google's key.

**Scrub a file from git history** (and then change the key and passwords
anyway, because the old ones are already public):

```
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all
```

(Without `git filter-repo`: `git filter-branch --index-filter "git rm --cached --ignore-unmatch android/key.properties" -- --all`.)

## Level 3: one codebase, three environments

- `lib/core/env.dart` is the only file that reads `fromEnvironment`.
  `grep -rn fromEnvironment lib/` prints only it, and `tool/check_layers.sh`
  checks this as rule 4.
- `main.dart`: `Env.useFakes ? FakeUserRepository() : HttpUserRepository(ApiClient(…, host: Env.host), …)`.
  No `if (isProd)` anywhere.
- `env/local.json` (`ENV=local`) and `env/prod.json` (`ENV=prod`). The four
  commands are in README.md.

**Tests:**
- `--dart-define=USE_FAKES=true` + airplane mode → two users, no network
  attempt; About shows the host.
- `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid` → About
  shows `staging` and `example.invalid`; the list shows the Offline view,
  because that host does not exist.
- The release built from `env/prod.json` → About shows `prod`.
- **Break it on purpose:** a release without the env file → About says
  `local` and the default host: that one line explains it. (If the default
  had been `10.0.2.2:8080`, the emulator's address of the laptop, a real
  phone would show an empty list. That is lecture question 6.)

**Developer host switch** (Settings → "Developer: API host", only
`if (kDebugMode)`):
- It cannot be done with `fromEnvironment`: those values are **compile-time
  constants**, baked into the binary at build time. A tester holding the
  phone cannot change them without a new build. The switch is a
  **runtime** value saved in shared_preferences and read in `main()`.
- It must never be in a release build: any user could point the app at
  any server, including one that collects the token from the
  `Authorization` header, and it shows internal hosts (staging). `kDebugMode`
  is a const `false` in release, so the tile is not even compiled in.

## Level 4: icon, splash, name

- `assets/icon/icon.png` is 1024×1024 with no alpha (iOS).
  `icon_foreground.png` is the adaptive foreground, kept inside the safe zone.
- `assets/splash/splash.png`, and `splash_android12.png`: 1152², with the
  icon inside the 768 circle.
- `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`;
  the generated platform files are committed.
- Name: `android:label="Users"`, `CFBundleDisplayName = Users`.
- `<uses-permission android:name="android.permission.INTERNET"/>` in the
  **main** manifest. The debug and profile manifests declare it for `flutter run`,
  but the release manifest does not.

**Break it on purpose:** without the INTERNET line, the release APK showed
the Offline view instantly and forever. With the line back and a rebuild, it worked.

## Level 5: the release

`flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json`
→ `app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk`, `app-x86_64-release.apk`.

| Build | Size |
|---|---|
| `app-debug.apk` (`flutter build apk --debug`) | 107 MB |
| `app-arm64-v8a-release.apk` | 18.1 MB (17 MiB) |

Debug has the JIT, every ABI and unshrunk code. The release is AOT for one
ABI, shrunk and obfuscated.

**Archive:** `releases/1.0.1+2/app-arm64-v8a-release.apk` + `releases/1.0.1+2/symbols/`
(gitignored: symbols belong to exactly one build).

**A crash log without symbols:** the frames have no file names, no line
numbers and no real function names, only addresses like
`#00 abs 0000007a1b2c3d4e virt 00000000001a2b3c _kDartIsolateSnapshotInstructions+0x…`
and obfuscated names. To turn it back into `file.dart:line`:

```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

**Real phone** (installed from the file, over mobile data, not from the IDE):
first launch ✓, airplane-mode launch shows the cached list ✓, "Take photo"
with a denied permission shows the explanation and Settings ✓, rotation ✓,
About shows `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com` ✓
→ `screenshot_about_release.png`.

**Honest note:** I have no Android phone (iPhone only), so the same signed
release APK was installed from the file with `adb install` on the emulator (arm64),
not from the IDE. Anyone can install it from the GitHub Release v1.0.1.

**Why About shows `1.0.1 (2002)`, not `(2)`:** `--split-per-abi` sets
`versionCode = abi × 1000 + build` (armeabi-v7a = 1, arm64-v8a = 2, x86_64 = 4),
so each ABI's APK has its own, still increasing, code. The build number from pubspec is 2.

**`.aab`:** `flutter build appbundle --release --dart-define-from-file=env/prod.json`
→ `build/app/outputs/bundle/release/app-release.aab`. It cannot be installed:
it is a publishing format, and Google Play builds the per-device APKs from it.

**GitHub Release:** `v1.0.1`, titled "Users 1.0.1 (2)", with
`app-arm64-v8a-release.apk` attached → `screenshot_release_page.png`.

**No key was ever committed:**
`git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` → (no output)
