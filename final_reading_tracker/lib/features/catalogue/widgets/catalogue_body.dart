import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/api_error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/message_view.dart';
import '../../../core/widgets/stale_banner.dart';
import '../catalogue_model.dart';
import 'book_list.dart';

/// The four states: loading · error with Retry · empty with an action · data.
class CatalogueBody extends StatelessWidget {
  const CatalogueBody({required this.onClearSearch, super.key});

  /// The screen owns the text field, so it clears it.
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final m = context.watch<CatalogueModel>();
    if (m.loading) return const LoadingView();
    if (m.error case final e?) {
      return ApiErrorView(error: e, onRetry: m.load);
    }
    if (m.items.isEmpty) {
      return MessageView(
        icon: Icons.search_off,
        title: m.query.trim().isEmpty
            ? 'Search Open Library'
            : 'No books for "${m.query.trim()}"',
        subtitle: 'Type a title or an author above.',
        actionLabel: 'Show popular',
        actionIcon: Icons.auto_stories,
        onAction: onClearSearch,
      );
    }
    return Column(
      children: [
        if (m.fromCache) StaleBanner(onRetry: m.load),
        Expanded(
          child: RefreshIndicator(
            onRefresh: m.load,
            child: BookList(books: m.items),
          ),
        ),
      ],
    );
  }
}
