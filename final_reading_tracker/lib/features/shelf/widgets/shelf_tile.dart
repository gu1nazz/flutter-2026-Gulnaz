import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/routes.dart';
import '../../catalogue/widgets/book_cover.dart';
import '../shelf_entry.dart';
import '../shelf_model.dart';

/// One book on my shelf. Swipe to delete — asks first; tap to edit.
class ShelfTile extends StatelessWidget {
  const ShelfTile({required this.entry, super.key});

  final ShelfEntry entry;

  Future<bool> _confirmAndDelete(BuildContext context) async {
    final model = context.read<ShelfModel>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from shelf?'),
        content: Text('"${entry.title}" will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true) return false;
    try {
      await model.delete(entry.id);
      return true; // the server said yes → the row goes
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Not deleted: $e')));
      return false; // the row comes back
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = entry.progress;
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete),
      ),
      confirmDismiss: (_) => _confirmAndDelete(context),
      child: ListTile(
        leading: BookCover(url: entry.coverUrl, width: 40),
        title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${entry.author} · ${entry.status.label}'),
            if (progress != null) ...[
              const SizedBox(height: 4),
              LinearProgressIndicator(value: progress),
              Text('${entry.pagesRead} / ${entry.totalPages} pages'),
            ],
          ],
        ),
        onTap: () =>
            Navigator.pushNamed(context, Routes.form, arguments: entry),
      ),
    );
  }
}
