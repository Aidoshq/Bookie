import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../shared/routes.dart';
import '../catalogue/catalogue_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  Future<void> _photo(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    if (kIsWeb) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Test camera on Android.')));
      return;
    }
    try {
      final status = await Permission.camera.request();
      if (!context.mounted) return;
      if (status.isPermanentlyDenied) {
        final open = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Camera permission required'),
            content: const Text('Enable the camera in system settings.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Settings'),
              ),
            ],
          ),
        );
        if (open == true) await openAppSettings();
        return;
      }
      if (!status.isGranted && !status.isLimited) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera permission denied or unavailable'),
          ),
        );
        return;
      }
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 75,
      );
      if (image == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final file = await File(image.path)
          .copy('${dir.path}/bookie_profile.jpg');
      await settings.setPhoto(file.path);
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not save photo')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final path = settings.photoPath;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundImage:
                  !kIsWeb && path != null && File(path).existsSync()
                  ? FileImage(File(path))
                  : null,
              child: path == null || kIsWeb
                  ? const Icon(Icons.person_outline, size: 42)
                  : null,
            ),
          ),
          TextButton.icon(
            onPressed: () => _photo(context),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Take photo'),
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (value) => unawaited(settings.setDark(value)),
          ),
          ListTile(
            title: const Text('Default search'),
            subtitle: Text(settings.defaultQuery),
            trailing: DropdownButton<String>(
              value: settings.defaultQuery,
              items: [
                'fiction',
                'romance',
                'fantasy',
                'history',
              ].map((q) => DropdownMenuItem(value: q, child: Text(q))).toList(),
              onChanged: (q) {
                if (q == null) return;
                unawaited(settings.setQuery(q));
                unawaited(context.read<CatalogueModel>().load(q));
              },
            ),
          ),
          ListTile(
            title: const Text('About'),
            leading: const Icon(Icons.info_outline),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: Routes.about),
                builder: (_) => const AboutScreen(),
              ),
            ),
          ),
          ListTile(
            title: const Text('Sign out'),
            leading: const Icon(Icons.logout),
            onTap: () async {
              await context.read<AuthModel>().logout();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
        ],
      ),
    );
  }
}
