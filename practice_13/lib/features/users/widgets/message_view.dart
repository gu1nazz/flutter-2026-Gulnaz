import 'package:flutter/material.dart';

/// Icon, title, optional subtitle and optional Retry — every error view
/// is built from this one.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onRetry,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    final retry = onRetry;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (sub != null) ...[
              const SizedBox(height: 4),
              Text(sub, textAlign: TextAlign.center),
            ],
            if (retry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
