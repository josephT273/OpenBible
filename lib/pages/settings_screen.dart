import 'package:flutter/material.dart';
import 'package:openbible/theme/open_bibile_theme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String appName = '';
  String packageName = '';
  String version = '';
  String buildNumber = '';
  bool isLoggedIn = false;
  User? user;

  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
    _checkAuthUser();
  }

  Future<void> _checkAuthUser() async {
    user = supabase.auth.currentUser;
    setState(() {
      isLoggedIn = user != null;
    });
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      appName = info.appName;
      packageName = info.packageName;
      version = info.version;
      buildNumber = info.buildNumber;
    });
  }

  Widget _aboutDialog() => AlertDialog(
    title: const Text("About"),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('App Name: $appName'),
        Text('Package: $packageName'),
        Text('Version: $version'),
        Text('Build: $buildNumber'),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text("Close"),
      ),
    ],
  );

  Widget _profileHeader() => Column(
    children: [
      const CircleAvatar(
        radius: 50,
        backgroundImage: AssetImage("assets/images/profile.png"),
      ),
      const SizedBox(height: 12),
      Text(
        user!.userMetadata?["username"] ?? "No Name",
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      Text(
        "Favorite Verse: John 3:16",
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.edit),
            label: const Text("Edit"),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () async {
              await supabase.auth.signOut();
              setState(() => isLoggedIn = false);
            },
            icon: const Icon(Icons.logout),
            label: const Text("Logout"),
          ),
        ],
      ),
    ],
  );

  Widget _settingsList() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.palette),
          title: const Text('Theme'),
          subtitle: const Text('Toggle dark/light mode'),
          value: themeProvider.isDarkMode,
          onChanged: themeProvider.toggleTheme,
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('Language'),
          subtitle: const Text('Select app language'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.info),
          title: const Text('About'),
          onTap: () =>
              showDialog(context: context, builder: (_) => _aboutDialog()),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 600;

    final profileOrLogin = isLoggedIn
        ? _profileHeader()
        : ElevatedButton(
            onPressed: () async {
              await Navigator.pushNamed(context, "/auth");
              _checkAuthUser();
            },
            child: const Text("Login"),
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile & Settings"),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (_, constraints) {
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: SingleChildScrollView(child: profileOrLogin),
                ),
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(child: _settingsList()),
                ),
              ],
            );
          } else {
            return SingleChildScrollView(
              child: Column(
                children: [profileOrLogin, const Divider(), _settingsList()],
              ),
            );
          }
        },
      ),
    );
  }
}
