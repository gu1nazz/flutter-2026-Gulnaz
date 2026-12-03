import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_model.dart';

/// Debug only: proves the token exists without ever logging it.
class CopyTokenTile extends StatelessWidget {
  const CopyTokenTile({super.key});

  Future<void> _copy(BuildContext context) async {
    final token = context.read<AuthModel>().token;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: token ?? ''));
    messenger.showSnackBar(
      SnackBar(content: Text(token == null ? 'No token' : 'Token copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.key),
      title: const Text('Copy token to clipboard'),
      subtitle: const Text('debug only'),
      onTap: () => _copy(context),
    );
  }
}
