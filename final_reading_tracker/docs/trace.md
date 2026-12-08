# A planted crash, annotated

Planted in `lib/features/shelf/shelf_entry.dart` line 41:
`(json['pagesRead'] as num).toInt()` → `(json['pagesRead'] as String).length`
(plain `as String` does not compile, because `pagesRead` is an `int`; `.length` keeps it compiling so the error happens at run time).
Ran with `--dart-define-from-file=env/local.json`, opened **My shelf** (MockAPI has The Hobbit), pulled to refresh.
Then ran `flutter test` to get the full trace. The change is undone.

```
ShelfEntry a valid entry parses, nulls stay null [E]
  type 'int' is not a subtype of type 'String' in type cast
  package:reading_tracker/features/shelf/shelf_entry.dart 41:39  new ShelfEntry.fromJson
  test/features/shelf/shelf_entry_test.dart 24:28                main.<fn>.<fn>
```

1. **The message:** `type 'int' is not a subtype of type 'String' in type cast`. The server sends `pagesRead` as a number, the code casts it to a String.
2. **My first frame:** `new ShelfEntry.fromJson (package:reading_tracker/features/shelf/shelf_entry.dart:41:39)`. Column 39 points at the `as String` cast.
3. **The path:** fromJson → HttpShelfRepository.getAll → ShelfModel.load → the screen showed **"Something went wrong. We could not read the answer from the server."** with a **Retry** button. The app did not crash: the TypeError became `BadResponse`, and the sealed switch in ApiErrorView showed it.
4. **The test that catches it:** `test/features/shelf/shelf_entry_test.dart`. 4 tests went red ("a valid entry parses, nulls stay null", "toJson → fromJson round-trips", both "progress" tests). The test "pagesRead as a String throws a TypeError" guards the opposite case, when the server sends a String.
