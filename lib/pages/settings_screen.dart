import 'package:flutter/material.dart';
import 'package:openbible/theme/open_bibile_theme.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return ListView(
      children: [
        ListTile(
          leading: Icon(Icons.palette),
          title: Text('Theme'),
          subtitle: Text('Select app theme'),
          trailing: Switch(
            value: themeProvider.isDarkMode,
            onChanged: (value) {
              themeProvider.toggleTheme(value);
            },
          ),
        ),
        ListTile(
          leading: Icon(Icons.language),
          title: Text('Language'),
          subtitle: Text('Select app language'),
          onTap: () {
            // Handle language selection
          },
        ),
        ListTile(
          leading: Icon(Icons.info),
          title: Text('About'),
          subtitle: Text('App version and info'),
          onTap: () {
            // Handle about section
          },
        ),
      ],
    );
  }
}
