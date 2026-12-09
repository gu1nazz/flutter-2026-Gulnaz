import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../reading_status.dart';
import '../shelf_model.dart';

class StatusFilterRow extends StatelessWidget {
  const StatusFilterRow({super.key});

  @override
  Widget build(BuildContext context) {
    final filter = context.select<ShelfModel, ReadingStatus?>((m) => m.filter);
    final model = context.read<ShelfModel>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          for (final s in <ReadingStatus?>[null, ...ReadingStatus.values])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(s?.label ?? 'All'),
                selected: filter == s,
                onSelected: (_) => model.setFilter(s),
              ),
            ),
        ],
      ),
    );
  }
}
