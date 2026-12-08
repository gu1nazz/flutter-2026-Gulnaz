import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../shelf/reading_status.dart';
import '../shelf/shelf_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _setFilter(BuildContext context, ReadingStatus? f) {
    context.read<SettingsModel>().setDefaultFilter(f); // survives a restart
    context.read<ShelfModel>().setFilter(f); // applies now
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode),
            value: s.dark,
            onChanged: s.setDark,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<ReadingStatus?>(
              initialValue: s.defaultFilter,
              decoration: const InputDecoration(
                labelText: 'Shelf opens with',
                prefixIcon: Icon(Icons.filter_list),
              ),
              items: [
                const DropdownMenuItem<ReadingStatus?>(child: Text('All')),
                for (final st in ReadingStatus.values)
                  DropdownMenuItem(value: st, child: Text(st.label)),
              ],
              onChanged: (f) => _setFilter(context, f),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: const Text('Profile photo'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, Routes.profile),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            subtitle: const Text('Version, build, environment'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            // Deletes the token; the app shows the login screen.
            onTap: () => context.read<AuthModel>().logout(),
          ),
        ],
      ),
    );
  }
}
