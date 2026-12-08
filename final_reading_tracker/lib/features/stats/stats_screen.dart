import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/api_error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/message_view.dart';
import '../auth/auth_model.dart';
import '../shelf/reading_status.dart';
import '../shelf/shelf_model.dart';
import 'reading_stats.dart';

/// Statistics of my shelf. Reads the same ShelfModel as the shelf screen,
/// so it never sends a request of its own; Retry reloads the shelf.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ShelfModel>();
    final Widget body;
    if (m.loading) {
      body = const LoadingView();
    } else if (m.error case final e?) {
      body = ApiErrorView(
        error: e,
        onRetry: m.load,
        onSignIn: () => context.read<AuthModel?>()?.logout(),
      );
    } else if (m.items.isEmpty) {
      body = const MessageView(
        icon: Icons.bar_chart,
        title: 'No statistics yet',
        subtitle: 'Add a book to your shelf to see your numbers.',
      );
    } else {
      body = StatsGrid(stats: ReadingStats.from(m.items));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: body,
    );
  }
}

/// One card per number: a column on a phone, three columns from 600 px.
class StatsGrid extends StatelessWidget {
  const StatsGrid({required this.stats, super.key});

  final ReadingStats stats;

  static const breakpoint = 600.0;

  @override
  Widget build(BuildContext context) {
    final cards = [
      StatCard(label: 'Books on the shelf', value: '${stats.total}'),
      for (final s in ReadingStatus.values)
        StatCard(label: s.label, value: '${stats.count(s)}'),
      StatCard(label: 'Pages read', value: '${stats.pagesRead}'),
      StatCard(label: 'Average progress', value: stats.averageLabel),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= breakpoint;
        return GridView(
          padding: const EdgeInsets.all(16),
          // A fixed height per card, not an aspect ratio: the text fits on
          // every width, and FittedBox keeps it inside with the largest font.
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: wide ? 3 : 1,
            mainAxisExtent: 112,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          children: cards,
        );
      },
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: text.headlineMedium),
                Text(label, style: text.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
