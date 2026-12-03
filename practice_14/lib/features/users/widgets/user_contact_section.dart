import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../user.dart';

/// Email, phone, website — each opens another app by its scheme.
class UserContactSection extends StatelessWidget {
  const UserContactSection({required this.user, super.key});

  final User user;

  /// launchUrl answers with a bool: false = no app can open this.
  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    bool ok;
    try {
      ok = await launchUrl(uri);
    } on PlatformException {
      ok = false;
    }
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No app can open this')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final website = user.website;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.email),
          title: Text(user.email),
          trailing: const Icon(Icons.open_in_new),
          onTap: () => _open(context, Uri(scheme: 'mailto', path: user.email)),
        ),
        ListTile(
          leading: const Icon(Icons.phone),
          title: Text(user.phone),
          subtitle: Text(user.phoneDigits),
          trailing: const Icon(Icons.open_in_new),
          onTap: () =>
              _open(context, Uri(scheme: 'tel', path: user.phoneDigits)),
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: Text(website ?? '—'),
          trailing: website == null ? null : const Icon(Icons.open_in_new),
          onTap: website == null
              ? null
              : () => _open(context, Uri.parse('https://$website')),
        ),
      ],
    );
  }
}
