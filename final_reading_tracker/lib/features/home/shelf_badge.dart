import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shelf/shelf_model.dart';

class ShelfBadge extends StatelessWidget {
  const ShelfBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<ShelfModel, int>((m) => m.count);
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: const Icon(Icons.collections_bookmark),
    );
  }
}
