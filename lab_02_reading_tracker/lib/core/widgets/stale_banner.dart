import 'package:flutter/material.dart';

/// "Saved data · no connection · Retry" above a list that came from the
/// file cache. Shown only then.
class StaleBanner extends StatelessWidget {
  const StaleBanner({required this.onRetry, super.key});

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
