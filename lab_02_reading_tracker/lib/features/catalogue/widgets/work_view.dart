import 'package:flutter/material.dart';

import '../book_summary.dart';
import '../work.dart';
import 'book_cover.dart';
import 'link_tile.dart';

/// The detail content: cover, title, author, description, subjects, links.
class WorkView extends StatelessWidget {
  const WorkView({required this.work, required this.book, super.key});

  final Work work;
  final BookSummary book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final year = book.firstPublishYear;
    final description = work.description;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Center(
          child: BookCover(url: work.coverUrl ?? book.coverUrl(), width: 140),
        ),
        const SizedBox(height: 16),
        Text(work.title, style: text.headlineSmall),
        Text(year == null ? book.authorLine : '${book.authorLine} · $year'),
        if (book.editionCount case final n?) Text('$n editions'),
        if (description != null) ...[
          const SizedBox(height: 16),
          Text(description),
        ],
        if (work.subjects.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in work.subjects.take(8)) Chip(label: Text(s)),
            ],
          ),
        ],
        const SizedBox(height: 16),
        LinkTile(title: 'Open on Open Library', uri: work.webUrl),
        for (final l in work.links)
          LinkTile(title: l.title, uri: Uri.tryParse(l.url)),
      ],
    );
  }
}
