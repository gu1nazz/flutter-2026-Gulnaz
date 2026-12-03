import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../settings_model.dart';

/// Debug builds only (the Settings screen shows it behind kDebugMode):
/// a tester picks an API host at runtime; it is saved in
/// shared_preferences and used after the next restart.
class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  static const hosts = ['jsonplaceholder.typicode.com', 'example.invalid'];

  Future<void> _pick(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('API host'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Default: ${Env.host}'),
          ),
          for (final h in hosts)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, h),
              child: Text(h),
            ),
        ],
      ),
    );
    if (picked == null) return; // dialog dismissed
    await settings.setDevHost(picked.isEmpty ? null : picked);
    messenger.showSnackBar(
      const SnackBar(content: Text('Saved. Restart the app to use it.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final devHost = context.watch<SettingsModel>().devHost;
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text(devHost ?? '${Env.host} (default)'),
      onTap: () => _pick(context),
    );
  }
}
