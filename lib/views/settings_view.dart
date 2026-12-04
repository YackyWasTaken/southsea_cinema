import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

class SettingsView extends StatelessWidget {
  final ValueListenable<ThemeMode> themeMode;
  final Future<void> Function(ThemeMode) onThemeModeChanged;

  const SettingsView({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Settings'),
      ),
      drawer: const NavDrawer(),
      body: ListView(
        children: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeMode,
            builder:
                (BuildContext context, ThemeMode themeMode, Widget? child) {
              return SwitchListTile(
                title: const Text('Dark mode'),
                subtitle: const Text('Use the dark colour scheme'),
                value: themeMode == ThemeMode.dark,
                onChanged: (bool useDarkMode) async {
                  try {
                    await onThemeModeChanged(
                      useDarkMode ? ThemeMode.dark : ThemeMode.light,
                    );
                  } on Exception catch (error) {
                    if (!context.mounted) {
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Could not save appearance setting: $error',
                        ),
                      ),
                    );
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
