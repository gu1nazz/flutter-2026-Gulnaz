import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shelf/shelf_model.dart';

class OnShelfMark extends StatelessWidget {
  const OnShelfMark({
    required this.bookKey,
    this.showChevron = true,
    super.key,
  });

  final String bookKey;

  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final onShelf = context.select<ShelfModel?, bool>(
      (m) => m?.hasBook(bookKey) ?? false,
    );
    if (!onShelf) {
      return showChevron
          ? const Icon(Icons.chevron_right)
          : const SizedBox.shrink();
    }
    return const Tooltip(
      message: 'On your shelf',
      child: Icon(Icons.bookmark_added, semanticLabel: 'On your shelf'),
    );
  }
}
