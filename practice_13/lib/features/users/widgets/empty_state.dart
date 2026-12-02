import 'package:flutter/material.dart';

import 'message_view.dart';

/// Loaded, but nothing to show (the filter hides everyone).
class EmptyState extends StatelessWidget {
  const EmptyState({this.city, super.key});

  final String? city;

  @override
  Widget build(BuildContext context) {
    final c = city;
    return MessageView(
      icon: Icons.person_search,
      title: 'No users',
      subtitle: c == null ? 'The list is empty.' : 'Nobody lives in $c.',
    );
  }
}
