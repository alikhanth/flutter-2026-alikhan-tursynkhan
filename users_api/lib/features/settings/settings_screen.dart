import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../users/users_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _cities = [
    'Gwenborough',
    'Wisokyburgh',
    'McKenziehaven',
    'South Elvis',
    'Roscoeview',
    'South Christy',
    'Howemouth',
    'Aliyaview',
    'Bartholomebury',
    'Lebsackbury',
  ];

  Future<void> _pickApiHost(BuildContext context, SettingsModel settings) async {
    const presets = [
      'jsonplaceholder.typicode.com',
      'example.invalid',
      '10.0.2.2:8080',
    ];

    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Developer: API host'),
        children: [
          for (final host in presets)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(host),
              child: Text(host),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(''),
            child: const Text('Reset to build default (${Env.host})'),
          ),
        ],
      ),
    );

    if (chosen == null || !context.mounted) return;
    await settings.setDebugHost(chosen);
    if (!context.mounted) return;
    await context.read<UsersModel>().load();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark theme'),
            subtitle: const Text('Saved on device before first frame'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            initialValue: settings.city,
            decoration: const InputDecoration(
              labelText: 'Default city filter',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All cities'),
              ),
              for (final city in _cities)
                DropdownMenuItem<String?>(
                  value: city,
                  child: Text(city),
                ),
            ],
            onChanged: settings.setCity,
          ),
          const SizedBox(height: 24),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            subtitle: const Text('Version, environment, and licenses'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
            },
          ),
          if (kDebugMode) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(settings.effectiveHost),
              onTap: () async => _pickApiHost(context, settings),
            ),
          ],
        ],
      ),
    );
  }
}