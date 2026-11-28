import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../screens/home_screen.dart';
import '../shop/app_state.dart';

class LabsPage extends StatelessWidget {
  const LabsPage({super.key});

  void _openLab11(BuildContext context) {
    final app = AppScope.of(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListenableBuilder(
          listenable: app,
          builder: (_, _) => HomeScreen(
            storage: app.storage,
            isDarkMode: app.isDarkMode,
            onDarkModeChanged: app.setDarkMode,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: storeAppBar(context, title: const Text('Labs')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: ListTile(
              key: const Key('lab11Tile'),
              contentPadding: const EdgeInsets.all(12),
              leading: const CircleAvatar(child: Text('11')),
              title: const Text(
                'Lab 11 · Notes & Settings Vault',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('SharedPreferences · JSON · offline-first'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openLab11(context),
            ),
          ),
        ],
      ),
    );
  }
}
