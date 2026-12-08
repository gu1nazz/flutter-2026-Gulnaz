import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/about/about_screen.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogue/book_detail_screen.dart';
import 'features/catalogue/book_summary.dart';
import 'features/home/home_shell.dart';
import 'features/profile/profile_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/shelf/shelf_entry.dart';
import 'features/shelf/shelf_form_screen.dart';

/// The first screen depends on the stored token: login or the app.
/// Signing out (or a 401) clears it and the login screen comes back.
class App extends StatelessWidget {
  const App({super.key});

  static const _seed = Colors.teal;

  static Route<dynamic>? _route(RouteSettings settings) {
    final Widget page = switch ((settings.name, settings.arguments)) {
      (Routes.book, final BookSummary book) => BookDetailScreen(book: book),
      (Routes.form, final ShelfEntry entry) => ShelfFormScreen(entry: entry),
      (Routes.profile, _) => const ProfileScreen(),
      (Routes.about, _) => const AboutScreen(),
      _ => const Scaffold(body: Center(child: Text('Unknown route'))),
    };
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;
    return MaterialApp(
      title: 'Reading Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: _seed),
      darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
      onGenerateRoute: _route,
      home: signedIn ? const HomeShell() : const LoginScreen(),
    );
  }
}
