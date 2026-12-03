import 'package:flutter/material.dart';

/// "Saved data · no connection · Retry" above a cached list.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      leading: const Icon(Icons.cloud_off),
      content: const Text('Saved data · no connection'),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
