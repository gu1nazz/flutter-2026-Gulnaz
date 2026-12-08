# Decisions

One line each: the decision, the owner, and the alternative that was rejected.

1. Open Library for the catalogue, because its JSON has nested objects and a field with two shapes (`description`). *(Gulnaz; rejected: Google Books, which needs an API key)*
2. MockAPI.io for the shelf, because it is https and works from a real phone with no setup. *(Gulnaz; rejected: a local Mockoon, which only works on the laptop's Wi-Fi)*
3. provider with ChangeNotifier for state. *(Gulnaz; rejected: setState in screens, which cannot share the shelf between three screens)*
4. Two ApiClients over one http.Client, so the public catalogue never receives the token. *(Gulnaz; rejected: one client that always sends the Bearer header)*
5. ApiException is sealed, so every screen's switch is exhaustive and a new error does not compile until it has a message. *(Gulnaz; rejected: catching Exception and showing e.toString())*
6. Search goes through the API's own `q=` with a 400 ms debounce, and an older answer is ignored. *(Gulnaz; rejected: downloading a list and filtering it on the phone)*
7. The shelf changes only after the server answers (create returns the saved entry; delete removes after 200). *(Gulnaz; rejected: optimistic updates that would need a rollback)*
8. The join "is this book on my shelf?" is `ShelfModel.hasBook`, read with `select`, so only the row whose answer changes rebuilds. *(Gulnaz; rejected: a second request per catalogue row)*
9. Statistics are computed from the ShelfModel that is already loaded, by a plain `ReadingStats` class with a unit test. *(Gulnaz; rejected: a separate stats endpoint and a second ChangeNotifier holding a copy of the shelf)*
10. Layout changes at 600 px through LayoutBuilder (catalogue grid, statistics in three columns). *(Gulnaz; rejected: MediaQuery of the whole screen, which ignores the space the widget actually has)*
11. The auth gate is its own widget, `AuthGate`, so a widget test can check token → home and sign out → login without the whole app. *(Gulnaz; rejected: the condition inline in MaterialApp.home, which is untestable without SharedPreferences)*
12. Token in flutter_secure_storage, small settings in shared_preferences, the last search in a JSON file. *(Gulnaz; rejected: everything in shared_preferences, which is plain text on the device)*
13. Fakes for every repository and `USE_FAKES=true`, so the app and the tests run offline and deterministically. *(Gulnaz; rejected: tests against the live MockAPI, which fail without the network)*
