import 'dart:developer';

import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'message_view.dart';

/// One error view for every list in the app. The switch is exhaustive:
/// ApiException is sealed, so there is no `default` — a new subclass does
/// not compile until it has a message here.
class ApiErrorView extends StatelessWidget {
  const ApiErrorView({
    required this.error,
    required this.onRetry,
    this.onSignIn,
    super.key,
  });

  final ApiException error;
  final VoidCallback onRetry;

  /// Called on 401: the screen decides how to go back to login.
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    return switch (error) {
      NoConnectionException() => MessageView(
          icon: Icons.cloud_off,
          title: 'No connection',
          subtitle: 'Check the network and try again.',
          onAction: onRetry,
        ),
      UnauthorizedException() => MessageView(
          icon: Icons.lock_clock,
          title: 'Signed out',
          subtitle: 'Your session has expired. Sign in again.',
          actionLabel: 'Sign in',
          actionIcon: Icons.login,
          onAction: onSignIn,
        ),
      NotFoundException() => MessageView(
          icon: Icons.search_off,
          title: 'Gone',
          subtitle: 'This no longer exists on the server.',
          onAction: onRetry,
        ),
      RequestRejectedException(:final status) => MessageView(
          icon: Icons.block,
          title: 'Request rejected ($status)',
          subtitle: 'The server did not accept the request.',
          onAction: onRetry,
        ),
      ServerException(:final status) => MessageView(
          icon: Icons.dns,
          title: 'Server error $status',
          subtitle: 'Their side, not yours. Try again in a moment.',
          onAction: onRetry,
        ),
      BadResponseException(:final detail) => _badResponse(detail),
    };
  }

  Widget _badResponse(String? detail) {
    // The user gets a short sentence; the developer gets the field.
    log('bad response: $detail', name: 'ui');
    return MessageView(
      icon: Icons.error_outline,
      title: 'Something went wrong',
      subtitle: 'We could not read the answer from the server.',
      onAction: onRetry,
    );
  }
}
