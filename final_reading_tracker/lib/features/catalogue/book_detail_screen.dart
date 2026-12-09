import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/api_error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../shelf/shelf_entry.dart';
import 'book_summary.dart';
import 'catalogue_repository.dart';
import 'work.dart';
import 'widgets/work_view.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({required this.book, super.key});

  final BookSummary book;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late Future<Work> _work;

  @override
  void initState() {
    super.initState();
    _work = _load();
  }

  Future<Work> _load() =>
      context.read<CatalogueRepository>().getWork(widget.book.key);

  void _retry() => setState(() => _work = _load());

  Future<void> _addToShelf() async {
    final messenger = ScaffoldMessenger.of(context);
    final b = widget.book;
    final saved = await Navigator.pushNamed(
      context,
      Routes.form,
      arguments: ShelfEntry.draft(
        bookKey: b.key,
        title: b.title,
        author: b.authorLine,
        coverId: b.coverId,
      ),
    );
    if (saved is! ShelfEntry) return;
    messenger.showSnackBar(
      SnackBar(content: Text('"${saved.title}" is on your shelf')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.book.title)),
      body: FutureBuilder<Work>(
        future: _work,
        builder: (context, snapshot) => switch (snapshot) {
          AsyncSnapshot(connectionState: != ConnectionState.done) =>
            const LoadingView(),
          AsyncSnapshot(hasData: true, :final data?) => WorkView(
            work: data,
            book: widget.book,
          ),
          AsyncSnapshot(error: final ApiException e) => ApiErrorView(
            error: e,
            onRetry: _retry,
          ),
          AsyncSnapshot(hasError: true) => ApiErrorView(
            error: const BadResponseException('unexpected error'),
            onRetry: _retry,
          ),
          _ => const LoadingView(),
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addToShelf,
        icon: const Icon(Icons.bookmark_add),
        label: const Text('Add to my shelf'),
      ),
    );
  }
}
