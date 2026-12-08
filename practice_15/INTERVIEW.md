# Practice 15 - Interview Day

## Junior Flutter Developer Interview Questions

⭐ = took more than 40 seconds or started with "it depends" (mark after practice).

### 1. What is Flutter?

Flutter is a framework for building applications for multiple platforms.
In main.dart, runApp() starts my Users app with the providers above MaterialApp.
Flutter does not use native buttons: it paints every pixel itself with its own engine (Impeller), so the UI looks the same on Android and iOS.

### 2. What is the difference between StatelessWidget and StatefulWidget?

StatelessWidget has no mutable State object, while StatefulWidget has one.
I use StatelessWidget in users_screen.dart and StatefulWidget in login_screen.dart.
A StatefulWidget can update its interface by calling setState.

### 3. What is BuildContext?

BuildContext represents the location of a widget in the widget tree.
I use it in settings_screen.dart to access providers and navigation.
It also allows widgets to find inherited data from their ancestors.

### 4. What is setState?

setState tells Flutter that the state of a widget has changed.
I use it in login_screen.dart to update the loading indicator.
It does not redraw immediately: it marks the element dirty and build() runs on the next frame; calling it after dispose() throws.

### 5. What is a Future?

A Future represents a value or error that will become available later.
I use Future in api_client.dart for asynchronous HTTP requests.
An error inside a Future that nobody awaits is lost, which is why I enable the unawaited_futures lint.

### 6. What are async and await?

Async and await help us write asynchronous code.
I use them in users_model.dart inside load().
Await pauses the asynchronous function without blocking the whole application.

### 7. What is a REST API?

A REST API allows applications to communicate with a server over HTTP.
In api_client.dart, I send GET and POST requests.
HTTP status codes help the application understand whether a request succeeded.

### 8. What is a repository?

A repository provides an interface for accessing application data.
In user_repository.dart, it connects the Users feature to the API and cache.
It separates data access from business logic.

### 9. What is ChangeNotifier?

ChangeNotifier is a class that notifies listeners about state changes.
I use it in users_model.dart to manage loading, users and errors.
Calling notifyListeners causes listening widgets to rebuild.

### 10. What is the difference between watch, read and select?

Watch listens to provider changes, read gets a value without listening, and select listens to a selected part of the state.
I use watch in users_screen.dart and read in users_header.dart.
Select can reduce unnecessary rebuilds when unrelated state changes.

### 11. What is dependency injection?

Dependency injection means passing dependencies into a class from outside.
In users_model.dart, I pass UserRepository through the constructor.
This allows the same model to work with real and fake repositories.

### 12. What is a Fake Repository?

A fake repository returns controlled data without a real server.
I use FakeUserRepository in fake_user_repository.dart.
It can simulate successful loading, delays and connection errors.

### 13. What is JSON serialization?

JSON serialization converts objects into JSON data and deserialization converts JSON into objects.
I use fromJson and toJson in user.dart.
Explicit type conversions help detect invalid server responses.

### 14. What is the difference between int and double in JSON?

An int represents an integer, while a double represents a floating-point number.
JSON has only one number type, so jsonDecode gives an int for 5 and a double for 5.0, and `as double` crashes on 5.
In Lab 2, shelf_entry.dart reads `(json['pagesRead'] as num).toInt()`, which accepts both.

### 15. How do you handle HTTP errors?

HTTP errors should be converted into meaningful application exceptions.
In api_client.dart, I map HTTP status codes to ApiException subclasses.
This allows UsersModel to handle errors without depending on HTTP status codes directly.

### 16. What is the difference between SharedPreferences and SecureStorage?

SharedPreferences stores ordinary settings, while SecureStorage protects sensitive values.
I use settings_model.dart for preferences and secure_store.dart for login tokens.
Passwords and authentication tokens should not be stored as ordinary preferences.

### 17. What is offline caching?

Offline caching stores previously downloaded data locally.
In users_cache.dart, I save users into a JSON file.
When the network is unavailable, the repository can return previously saved users.

### 18. What is the difference between a unit test and a widget test?

A unit test checks application logic, while a widget test checks the interface.
I use users_model_test.dart for logic and users_screen_test.dart for UI behavior.
Widget tests can simulate button taps without a real device.

### 19. What is a stack trace?

A stack trace shows the sequence of function calls that led to an error.
In Practice 13, I traced a TypeError to Geo.fromJson in geo.dart.
The first relevant frame identifies the file, line and column of the error.

### 20. What is a signed release APK?

A signed release APK is an Android installation file authenticated with a signing key.
In Practice 14, I configured release signing in android/app/build.gradle.kts.
If I lose the key, I cannot publish an update to the same app; on Google Play, App Signing lets me reset only the upload key.

## Story 1 - A Bug

In Practice 13, I investigated a problem with latitude parsing.
At first, the empty user list could look like a network problem.
The stack trace showed a TypeError in Geo.fromJson at geo.dart:7:35.
The JSON contained a double instead of the expected String.
I handled the invalid response in the repository and added regression tests.
Now I check the first relevant stack trace frame and reproduce bugs in tests.

## Story 2 - A Design Decision

In Practice 13, I used a repository interface with constructor injection.
The alternative was to create the HTTP repository directly inside UsersModel.
However, this would make the model dependent on a real server.
With dependency injection, I can use FakeUserRepository for offline tests.
This makes the application easier to maintain and test.

## Story 3 - What I Would Do Differently

In my next Flutter project, I would create a fake repository before implementing the real API.
I would also write model tests before connecting the screens to the server.
This would let me test loading, error, empty and success states earlier.
It would make debugging easier and reduce repeated manual testing.