import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_model.dart';
import 'login_screen.dart';

/// The gate: no token → the login screen; a token → [home].
/// Signing out (or a 401 that calls logout) brings the login screen back.
class AuthGate extends StatelessWidget {
  const AuthGate({required this.home, super.key});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    final signedIn = context.watch<AuthModel>().signedIn;
    return signedIn ? home : const LoginScreen();
  }
}
