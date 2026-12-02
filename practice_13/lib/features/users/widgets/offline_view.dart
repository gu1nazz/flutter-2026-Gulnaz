import 'package:flutter/material.dart';

import 'message_view.dart';

/// NoConnectionException with nothing saved: an honest "No connection".
class OfflineView extends StatelessWidget {
  const OfflineView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
        icon: Icons.wifi_off,
        title: 'No connection',
        subtitle: 'Check the network and try again.',
        onRetry: onRetry,
      );
}
