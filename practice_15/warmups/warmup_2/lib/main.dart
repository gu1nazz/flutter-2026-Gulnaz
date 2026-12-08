import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ---------- data ----------

abstract interface class ItemRepository {
  Future<List<String>> fetch();
}

enum FakeMode { data, empty, error }

/// Answers after a short delay; [mode] decides what it answers.
class FakeItemRepository implements ItemRepository {
  FakeMode mode = FakeMode.data;

  @override
  Future<List<String>> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return switch (mode) {
      FakeMode.data => ['Apple', 'Banana', 'Cherry'],
      FakeMode.empty => <String>[],
      FakeMode.error => throw Exception('No connection'),
    };
  }
}

// ---------- state ----------

sealed class ItemsState {
  const ItemsState();
}

class Loading extends ItemsState {
  const Loading();
}

class Failed extends ItemsState {
  const Failed(this.message);
  final String message;
}

class Empty extends ItemsState {
  const Empty();
}

class Loaded extends ItemsState {
  const Loaded(this.items);
  final List<String> items;
}

/// Takes the repository through its constructor; knows nothing about widgets,
/// so it never needs `mounted`.
class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);

  final ItemRepository _repo;
  ItemsState _state = const Loading();
  ItemsState get state => _state;
  bool _disposed = false;

  Future<void> load() async {
    _set(const Loading());
    try {
      final items = await _repo.fetch();
      _set(items.isEmpty ? const Empty() : Loaded(items));
    } catch (e) {
      _set(Failed('$e'));
    }
  }

  void _set(ItemsState next) {
    if (_disposed) return; // the screen may be gone when the answer comes
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

// ---------- app ----------

void main() {
  final fake = FakeItemRepository();
  runApp(
    MultiProvider(
      providers: [
        Provider<FakeItemRepository>.value(value: fake),
        ChangeNotifierProvider(create: (_) => ItemsModel(fake)..load()),
      ],
      child: const MaterialApp(home: ItemsScreen()),
    ),
  );
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItemsModel>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        actions: [
          PopupMenuButton<FakeMode>(
            tooltip: 'Fake answer',
            onSelected: (mode) {
              context.read<FakeItemRepository>().mode = mode;
              context.read<ItemsModel>().load();
            },
            itemBuilder: (_) => [
              for (final mode in FakeMode.values)
                PopupMenuItem(value: mode, child: Text(mode.name)),
            ],
          ),
        ],
      ),
      // Four branches in one switch; the compiler checks none is missing.
      body: switch (state) {
        Loading() => const Center(child: CircularProgressIndicator()),
        Failed(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => context.read<ItemsModel>().load(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        Empty() => const Center(child: Text('Nothing here yet')),
        Loaded(:final items) => ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) => ListTile(title: Text(items[i])),
          ),
      },
    );
  }
}
