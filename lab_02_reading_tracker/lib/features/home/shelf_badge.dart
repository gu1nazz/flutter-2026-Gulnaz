import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shelf/shelf_model.dart';

/// The number of books on my shelf, on the navigation bar.
class ShelfBadge extends StatelessWidget {
  const ShelfBadge({super.key});

  @override
  Widget build(BuildContext context) {
    // select, not watch: this badge rebuilds only when the COUNT changes —
    // not on loading, saving, filter or error changes of ShelfModel.
    final count = context.select<ShelfModel, int>((m) => m.count);
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: const Icon(Icons.collections_bookmark),
    );
  }
}
