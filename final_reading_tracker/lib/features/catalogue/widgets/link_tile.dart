import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an https: link in the browser; the bool from launchUrl is checked.
class LinkTile extends StatelessWidget {
  const LinkTile({required this.title, required this.uri, super.key});

  final String title;

  /// null when the server sent a link we could not parse.
  final Uri? uri;

  Future<void> _open(BuildContext context, Uri u) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(u, mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text('Could not open $u')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = uri;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.open_in_new),
      title: Text(title),
      subtitle: u == null ? null : Text(u.host),
      enabled: u != null,
      onTap: u == null ? null : () => _open(context, u),
    );
  }
}
