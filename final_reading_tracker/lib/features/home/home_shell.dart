import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../catalogue/catalogue_model.dart';
import '../catalogue/catalogue_screen.dart';
import '../settings/settings_screen.dart';
import '../shelf/shelf_model.dart';
import '../shelf/shelf_screen.dart';
import 'shelf_badge.dart';

/// Books · My shelf · Settings. IndexedStack keeps each tab's state.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // Signed in → load both lists (the shelf with the Bearer token).
    // After the first frame: notifyListeners during a build is an error.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CatalogueModel>().load();
      context.read<ShelfModel>().load();
    });
  }

  void _go(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const CatalogueScreen(),
          ShelfScreen(onFindBooks: () => _go(0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Books'),
          NavigationDestination(icon: ShelfBadge(), label: 'My shelf'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
