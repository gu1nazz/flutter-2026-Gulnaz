# Practice 13 — Where Things Go — NOTES

## Level 1: feature-first

```
lib/
  main.dart                      composition root: the only HttpUserRepository(
  core/api/                      api_client.dart, api_exception.dart
  core/storage/                  secure_store.dart
  features/users/                user.dart, user_repository.dart (interface),
                                 http_user_repository.dart, fake_user_repository.dart,
                                 users_cache.dart, users_model.dart, screens,
                                 widgets/ (one widget per file)
  features/auth/                 auth_model.dart, invalid_credentials_exception.dart,
                                 login_screen.dart
  features/settings/             settings_model.dart, settings_screen.dart
  features/profile/              profile_screen.dart
test/                            mirrors lib/ + fakes/
tool/check_layers.sh             the layer rule
```

- Dependencies point down: screens watch models, models use repositories,
  repositories touch the world — never up.
- `dev_checks.dart` (Practice 11 checks) was removed: its checks are now
  real tests in `test/`.
- **Break it on purpose:** `import 'package:http/http.dart' as http;` in
  `users_screen.dart` → it compiles, the app runs, but
  `sh tool/check_layers.sh` prints `lib/features/users/users_screen.dart`.
  The compiler has no opinion about layers — the script does. Removed.

## Level 2: interfaces and fakes

- `UserRepository` is an `abstract interface class`;
  `HttpUserRepository` (real) and `FakeUserRepository` (two users, no
  network) implement it.
- `UsersModel(this._repo)`, `AuthModel(SecureStore)`,
  `SettingsModel(SharedPreferencesAsync)`: everything that touches the disk
  or the wire arrives through the constructor.
- `grep -rn "HttpUserRepository(" lib/` → the constructor's own declaration
  in `http_user_repository.dart` + **one** call, in `main.dart`.
- Demo mode: swap the two `repo` lines in `main.dart` (and uncomment the
  import) → the app runs with no network, two users, instantly.
- **Why the old model could not be tested:** with the Practice 11 model
  that built its own repository, the first line I cannot write is the
  **arrange** step — there is no way to hand the model a repository that
  fails, so the only way to get NoConnection would be to turn off the Wi-Fi.

## Level 3: tests

| File | Tests |
|---|---|
| `user_test.dart` | user 1 parses; `"id": "1"` throws `TypeError`; lat as a number throws `TypeError` |
| `users_model_test.dart` | load → 2 items; load with `fail: true` → `NoConnectionException` |
| `user_repository_test.dart` | 404 → NotFound, 500 → Server, SocketException → NoConnection, lat as a number → BadResponse |
| `users_screen_test.dart` | offline view + Retry shows the spinner |

- A unit test never touches the network, the disk or the clock:
  `MockClient` instead of the server, `FakeSecureStore` instead of the
  Keychain, `FakeUserRepository` instead of HTTP.
- **Break it on purpose:** `on ApiException catch (e) { error = e; }` →
  `catch (e) {}` in `UsersModel.load` → `load → NoConnection sets error`
  goes red: `Expected: <Instance of 'NoConnectionException'>`,
  `Actual: <null>`, with the line of the `expect`. Restored → green.

## Level 4: widgets, not methods

A widget can be `const` (built once, skipped on rebuild), has its own
rebuild scope, shows up by name in DevTools, and can be found and tested by
type; a `_buildHeader()` method can do none of that — it is rebuilt with
its parent every time.

Extracted from `users_screen.dart`: `UsersBody`, `UsersContent`,
`UsersHeader`, `CityFilterRow`, `EmptyState`, `OfflineView`,
`ServerErrorView`, `GenericErrorView`, `MessageView`, `LoadingView`,
`OfflineBanner`, `UserList`, `UserTile`. From `user_detail_screen.dart`:
`UserContactSection`, `UserAddressSection`, `UserCompanyTile`,
`CopyTokenTile`. Longest `build()` now: 50 lines
(`sh tool/check_build_length.sh` prints nothing).

- **Break it on purpose:** Retry → "Try again" → the widget test fails:
  `Expected: exactly one matching candidate`, `Actual: ... zero`. Restored.

## Level 5: reading a trace

Planted: `'lat': -37.3159` (a number) for user 1 in `FakeUserRepository`,
app run in demo mode. The screen showed **"0 users"** and the empty state:
the `TypeError` is not an `ApiException`, so `UsersModel.load` did not
catch it — it escaped as an unhandled exception.

My real output from the Run console (screenshot: `screenshot_trace.png`):

```
E/flutter: Unhandled Exception: type 'double' is not a subtype of type 'String' in type cast   ← ① the message
E/flutter: #0  new Geo.fromJson (package:users_api/features/users/user.dart:8:35)            ← ② my first frame
E/flutter: #1  new Address.fromJson (package:users_api/features/users/user.dart:35:14)
E/flutter: #2  new User.fromJson (package:users_api/features/users/user.dart:91:24)
E/flutter: #3  FakeUserRepository._users (package:users_api/features/users/fake_user_repository.dart:65:58)
E/flutter: #4  FakeUserRepository.getAll (package:users_api/features/users/fake_user_repository.dart:71:20)
E/flutter: <asynchronous suspension>                                                       ← ③ the path down…
E/flutter: #5  UsersModel.load (package:users_api/features/users/users_model.dart)         ← …to UsersModel.load
```

- **① Message:** the JSON had a `double` where the code said `as String`.
- **② First frame:** `Geo.fromJson`, `user.dart` **line 8, column 35** —
  the `json['lat'] as String` cast. It is the first frame in MY code
  (`package:users_api/...`), not in the framework.
- **③ Path:** `Geo.fromJson` ← `Address.fromJson` (35:14) ←
  `User.fromJson` (91:24) ← `FakeUserRepository._users` (65:58) ←
  `FakeUserRepository.getAll` (71:20) ← `<asynchronous suspension>` ←
  `UsersModel.load`.
- **The data that went in:** field `address.geo.lat` of user 1 (Leanne
  Graham) was `-37.3159` (a number) instead of `"-37.3159"` (a String).
- **Why #0 is the right place to throw and the wrong place to fix:** the
  cast is the contract, so it must throw where the wrong type arrives; but
  the server broke the contract, so the fix belongs in the repository:
  `HttpUserRepository._parse` maps the `TypeError` to
  `BadResponseException`, and the screen shows the generic error instead of
  "0 users".
- Reproduced in `user_test.dart` (`Geo.fromJson` throws `TypeError`) and
  fixed at the repository level in `user_repository_test.dart`
  (`getAll` throws `BadResponseException`). Planted value removed.

## No print()
`grep -rn "print(" lib/` → only `debugPrint`; `avoid_print: true` in
`analysis_options.yaml`.
