import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../book_summary.dart';
import 'book_cover.dart';
import 'on_shelf_mark.dart';

/// One row of the catalogue list (phones).
class BookTile extends StatelessWidget {
  const BookTile({required this.book, super.key});

  final BookSummary book;

  @override
  Widget build(BuildContext context) {
    final year = book.firstPublishYear;
    return ListTile(
      leading: BookCover(url: book.coverUrl(size: 'S'), width: 40),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        year == null ? book.authorLine : '${book.authorLine} · $year',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: OnShelfMark(bookKey: book.key),
      onTap: () => Navigator.pushNamed(context, Routes.book, arguments: book),
    );
  }
}
