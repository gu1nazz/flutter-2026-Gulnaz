import 'package:flutter/material.dart';

/// Icon, title, optional subtitle and optional action — every error and
/// empty view in the app is built from this one.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel = 'Retry',
    this.actionIcon = Icons.refresh,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    final action = onAction;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (sub != null) ...[
              const SizedBox(height: 4),
              Text(sub, textAlign: TextAlign.center),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: action,
                icon: Icon(actionIcon),
                label: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
