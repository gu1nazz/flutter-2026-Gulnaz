# A planted crash, annotated

How to plant it: in `lib/features/shelf/shelf_entry.dart`, change
`(json['pagesRead'] as num).toInt()` to `json['pagesRead'] as String`,
run with `--dart-define-from-file=env/local.json`, add one book to the shelf, then pull to refresh **My shelf**.
Copy the red trace from the Run console here, then **undo the change**.

```
<paste the trace here>
```

1. **The message:** <the first line, e.g. "type 'int' is not a subtype of type 'String' in type cast">
2. **My first frame:** <#N ShelfEntry.fromJson (package:reading_tracker/features/shelf/shelf_entry.dart:LINE:COLUMN)>, where the column points at the cast
3. **The path:** fromJson → HttpShelfRepository.getAll → ShelfModel.load → the screen showed <what you saw>
4. **The test that catches it:** `test/features/shelf/shelf_entry_test.dart`, "pagesRead as a String throws a TypeError"
