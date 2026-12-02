# users_api — Practice 13: Where Things Go

The users app from Practices 11–12, reorganised: feature-first folders,
every repository behind an interface with a real and a fake
implementation, tests for every rule, small widgets.

**Dependencies point down:** screens watch models, models use
repositories, repositories touch the world — and never up.

## Run

```
flutter pub get
flutter run            # real server
flutter test           # unit + widget tests, offline, a few seconds
sh tool/check_layers.sh   # the layer rule — prints nothing
```

Demo mode (no network): in `lib/main.dart` swap the two `repo` lines and
uncomment the `fake_user_repository.dart` import.


## Quality checklist

```
$ flutter analyze
Analyzing practice_13...                                        
No issues found! (ran in 1.7s)

$ dart format .
Formatted 42 files (0 changed) in 0.10 seconds.

$ flutter test
00:00 +10: All tests passed!

$ sh tool/check_layers.sh
(no output)
```
