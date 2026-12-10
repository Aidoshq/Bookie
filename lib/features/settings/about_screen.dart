import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.auto_stories, size: 76),
        const Center(child: Text('Bookie ♡')),
        FutureBuilder<PackageInfo>(
          future: _info,
          builder: (context, snapshot) {
            final info = snapshot.data;
            return ListTile(
              title: const Text('Version'),
              subtitle: Text(
                info == null
                    ? (snapshot.hasError ? 'Unavailable' : 'Loading…')
                    : '${info.version} (${info.buildNumber})',
              ),
            );
          },
        ),
        const ListTile(
          title: Text('Build mode'),
          subtitle: Text(
            kReleaseMode
                ? 'release'
                : kProfileMode
                ? 'profile'
                : 'debug',
          ),
        ),
        const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
        const ListTile(title: Text('Catalogue API'), subtitle: Text(Env.host)),
        const ListTile(
          title: Text('Collection API'),
          subtitle: Text(Env.shelfHost),
        ),
        const ListTile(
          title: Text('Repository'),
          subtitle: Text(Env.useFakes ? 'Fake' : 'HTTP'),
        ),
        ListTile(
          title: const Text('Licenses'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              showLicensePage(context: context, applicationName: 'Bookie'),
        ),
      ],
    ),
  );
}
