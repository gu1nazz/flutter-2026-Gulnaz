import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shelf/shelf_model.dart';

/// The join of the two resources on one screen: a catalogue book that is
/// already on my shelf gets a mark. ShelfModel.hasBook does the join;
/// select rebuilds this mark only when the answer for THIS book changes.
class OnShelfMark extends StatelessWidget {
  const OnShelfMark({required this.bookKey, super.key});

  final String bookKey;

  @override
  Widget build(BuildContext context) {
    // Nullable: a widget test without a ShelfModel simply shows no mark.
    final onShelf = context.select<ShelfModel?, bool>(
      (m) => m?.hasBook(bookKey) ?? false,
    );
    if (!onShelf) return const Icon(Icons.chevron_right);
    return const Tooltip(
      message: 'On your shelf',
      child: Icon(Icons.bookmark_added, semanticLabel: 'On your shelf'),
    );
  }
}
