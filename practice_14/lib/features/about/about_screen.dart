import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../settings/settings_model.dart';

/// "Which build am I holding?" — version, build number, mode, environment
/// and host, in one place.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  static String get mode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Created once, not on every build.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final devHost = context.watch<SettingsModel?>()?.devHost;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          if (info == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final version = '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                title: Text(
                  '$version · ${AboutScreen.mode} · ${Env.name} · ${Env.host}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(info.packageName),
              ),
              const Divider(),
              _row(Icons.tag, 'Version', version),
              _row(Icons.build, 'Build mode', AboutScreen.mode),
              _row(Icons.layers, 'Environment', Env.name),
              _row(Icons.dns, 'API host', Env.host),
              if (kDebugMode && devHost != null)
                _row(
                  Icons.developer_mode,
                  'Developer host (override)',
                  devHost,
                ),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String title, String value) =>
      ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(value));
}
