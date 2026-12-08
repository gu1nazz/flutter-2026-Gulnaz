import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../book_summary.dart';
import 'book_cover.dart';
import 'on_shelf_mark.dart';

/// One cell of the catalogue grid (tablets, landscape, ≥ 600 px).
class BookCard extends StatelessWidget {
  const BookCard({required this.book, super.key});

  final BookSummary book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, Routes.book, arguments: book),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Center(child: BookCover(url: book.coverUrl(), width: 96)),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: OnShelfMark(bookKey: book.key, showChevron: false),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                book.title,
                style: text.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                book.authorLine,
                style: text.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
