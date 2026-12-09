import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/api_error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/message_view.dart';
import '../../auth/auth_model.dart';
import '../shelf_model.dart';
import 'shelf_tile.dart';

class ShelfBody extends StatelessWidget {
  const ShelfBody({required this.onFindBooks, super.key});

  final VoidCallback onFindBooks;

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ShelfModel>();
    if (m.loading) return const LoadingView();
    if (m.error case final e?) {
      return ApiErrorView(
        error: e,
        onRetry: m.load,
        onSignIn: () => context.read<AuthModel?>()?.logout(),
      );
    }
    if (m.items.isEmpty) {
      return MessageView(
        icon: Icons.collections_bookmark_outlined,
        title: 'Your shelf is empty',
        subtitle: 'Find a book in the catalogue and add it here.',
        actionLabel: 'Find a book',
        actionIcon: Icons.search,
        onAction: onFindBooks,
      );
    }
    final visible = m.visible;
    if (visible.isEmpty) {
      return MessageView(
        icon: Icons.filter_alt_off,
        title: 'No books with this status',
        actionLabel: 'Show all',
        actionIcon: Icons.clear_all,
        onAction: () => m.setFilter(null),
      );
    }
    return RefreshIndicator(
      onRefresh: m.load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: visible.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, i) => ShelfTile(entry: visible[i]),
      ),
    );
  }
}
