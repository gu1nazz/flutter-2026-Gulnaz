import 'package:flutter/material.dart';

import '../book_summary.dart';
import 'book_card.dart';
import 'book_tile.dart';

class BookList extends StatelessWidget {
  const BookList({required this.books, super.key});

  final List<BookSummary> books;

  static const breakpoint = 600.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              childAspectRatio: 0.55,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: books.length,
            itemBuilder: (_, i) => BookCard(book: books[i]),
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: books.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) => BookTile(book: books[i]),
        );
      },
    );
  }
}
