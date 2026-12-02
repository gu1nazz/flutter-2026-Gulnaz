import 'package:flutter/material.dart';

import 'message_view.dart';

class ServerErrorView extends StatelessWidget {
  const ServerErrorView({
    required this.status,
    required this.onRetry,
    super.key,
  });

  final int status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
        icon: Icons.cloud_off,
        title: 'Server error',
        subtitle: 'The server is having trouble ($status).',
        onRetry: onRetry,
      );
}
