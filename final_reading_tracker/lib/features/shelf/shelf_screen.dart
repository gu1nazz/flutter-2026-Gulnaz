import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'shelf_entry.dart';
import 'widgets/shelf_body.dart';
import 'widgets/status_filter_row.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({required this.onFindBooks, super.key});

  final VoidCallback onFindBooks;

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.pushNamed(
      context,
      Routes.form,
      arguments: const ShelfEntry.draft(),
    );
    if (saved is! ShelfEntry) {
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text('Added "${saved.title}"')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My shelf'),
        actions: [
          IconButton(
            tooltip: 'Statistics',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.pushNamed(context, Routes.stats),
          ),
        ],
      ),
      body: Column(
        children: [
          const StatusFilterRow(),
          Expanded(child: ShelfBody(onFindBooks: onFindBooks)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('Add book'),
      ),
    );
  }
}
