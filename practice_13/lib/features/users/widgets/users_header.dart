import 'package:flutter/material.dart';

/// "10 users" above the list.
class UsersHeader extends StatelessWidget {
  const UsersHeader({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          count == 1 ? '1 user' : '$count users',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}
