import 'package:flutter/material.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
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
    if (mounted) {
      setState(() {
        isLoggedIn = user != null;
      });
    }
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        appName = info.appName;
        packageName = info.packageName;
        version = info.version;
        buildNumber = info.buildNumber;
      });
    }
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

  Widget _profileHeader() => Card(
    margin: const EdgeInsets.all(16),
    elevation: 0,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: const Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            user?.userMetadata?["username"] ?? "Guest User",
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            "Favorite Verse: John 3:16",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit, size: 18),
                label: const Text("Edit Profile"),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  await supabase.auth.signOut();
                  if (mounted) {
                    setState(() => isLoggedIn = false);
                  }
                },
                icon: const Icon(Icons.logout, size: 18),
                label: const Text("Logout"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _fontPreview() {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.text_fields,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Font Preview',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'The Lord is my shepherd; I shall not want.',
                    style: TextStyle(
                      fontFamily: fontSettings.fontFamily,
                      fontSize: fontSettings.fontSize + 2,
                      fontWeight: fontSettings.fontWeight,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Psalm 23:1',
                    style: TextStyle(
                      fontFamily: fontSettings.fontFamily,
                      fontSize: fontSettings.fontSize - 2,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fontFamilySelector() {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.font_download,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Font Family',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: fontSettings.fontFamily,
              decoration: InputDecoration(
                labelText: 'Select Font',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: FontSettingsProvider.availableFontFamilies.map((
                String font,
              ) {
                return DropdownMenuItem<String>(
                  value: font,
                  child: Text(font, style: TextStyle(fontFamily: font)),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  fontSettings.setFontFamily(newValue);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _fontSizeSelector() {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.format_size,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Font Size',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${fontSettings.fontSize.round()}px',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Slider(
              value: fontSettings.fontSize,
              min: FontSettingsProvider.minFontSize,
              max: FontSettingsProvider.maxFontSize,
              divisions:
                  ((FontSettingsProvider.maxFontSize -
                              FontSettingsProvider.minFontSize) /
                          0.5)
                      .round(),
              label: '${fontSettings.fontSize.round()}px',
              onChanged: (double value) {
                fontSettings.setFontSize(value);
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Small', style: Theme.of(context).textTheme.bodySmall),
                Text('Large', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fontWeightSelector() {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.format_bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Font Weight',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: FontSettingsProvider.availableFontWeights.map((
                FontWeight weight,
              ) {
                final isSelected = fontSettings.fontWeight == weight;
                return FilterChip(
                  label: Text(
                    fontSettings.getFontWeightName(weight),
                    style: TextStyle(
                      fontWeight: weight,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (bool selected) {
                    if (selected) {
                      fontSettings.setFontWeight(weight);
                    }
                  },
                  selectedColor: Theme.of(context).colorScheme.primary,
                  checkmarkColor: Theme.of(context).colorScheme.onPrimary,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appearanceSettings() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.palette,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('Dark Mode'),
            subtitle: const Text('Toggle between light and dark theme'),
            trailing: Switch(
              value: themeProvider.isDarkMode,
              onChanged: themeProvider.toggleTheme,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.language,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('Language'),
            subtitle: const Text('Select app language'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _appSettings() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.info_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('About'),
            subtitle: const Text('App version and information'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                showDialog(context: context, builder: (_) => _aboutDialog()),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.help_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('Help & Support'),
            subtitle: const Text('Get help and contact support'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }

    Widget _resetFontSettings() {

      final fontSettings = Provider.of<FontSettingsProvider>(context);

      return Card(

        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        elevation: 0,

        child: ListTile(

          leading: Icon(

            Icons.restore,

            color: Theme.of(context).colorScheme.error,

          ),

          title: const Text('Reset Font Settings'),

          subtitle: const Text('Restore default font settings'),

          trailing: const Icon(Icons.chevron_right),

          onTap: () {

            showDialog(

              context: context,

              builder: (context) => AlertDialog(

                title: const Text('Reset Font Settings'),

                content: const Text(

                  'Are you sure you want to reset all font settings to default?',

                ),

  actions: [

                  TextButton(

                    onPressed: () => Navigator.pop(context),

                    child: const Text('Cancel'),

                  ),

                  FilledButton(

                    onPressed: () {

                      fontSettings.resetToDefaults();

                      Navigator.pop(context);

                    },

                    child: const Text('Reset'),

                  ),

                ],

              ),

            );

          },

        ),

      );

    }

  

    Widget _bookmarkColorSelector() {

      final fontSettings = Provider.of<FontSettingsProvider>(context);

      return Card(

        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        elevation: 0,

        child: Padding(

          padding: const EdgeInsets.all(16),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Row(

                children: [

                  Icon(

                    Icons.color_lens,

                    color: Theme.of(context).colorScheme.primary,

                  ),

                  const SizedBox(width: 8),

                  Text(

                    'Bookmark Color',

                    style: Theme.of(context).textTheme.titleMedium?.copyWith(

                          fontWeight: FontWeight.w600,

                        ),

                  ),

                ],

              ),

              const SizedBox(height: 16),

              Wrap(

                spacing: 8,

                runSpacing: 8,

                children: FontSettingsProvider.availableBookmarkColors.map((

                  Color color,

                ) {

                  final isSelected = fontSettings.bookmarkColor == color;

                  return GestureDetector(

                    onTap: () {

                      fontSettings.setBookmarkColor(color);

                    },

                    child: CircleAvatar(

                      radius: 20,

                      backgroundColor: color,

                      child: isSelected

                          ? const Icon(Icons.check, color: Colors.white)

                          : null,

                    ),

                  );

                }).toList(),

              ),

            ],

          ),

        ),

      );

    }

  

    @override

    Widget build(BuildContext context) {

      final wide = MediaQuery.of(context).size.width > 600;

  

      final profileOrLogin = isLoggedIn

          ? _profileHeader()

          : Card(

              margin: const EdgeInsets.all(16),

              child: Padding(

                padding: const EdgeInsets.all(20),

                child: Column(

                  children: [

                    Icon(

                      Icons.person_add,

                      size: 64,

                      color: Theme.of(context).colorScheme.primary,

                    ),

                    const SizedBox(height: 16),

                    Text(

                      'Welcome to OpenBible',

                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(

                            fontWeight: FontWeight.w600,

                          ),

                    ),

                    const SizedBox(height: 8),

                    Text(

                      'Sign in to sync your notes and preferences',

                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(

                            color: Theme.of(context).colorScheme.onSurfaceVariant,

                          ),

                      textAlign: TextAlign.center,

                    ),

                    const SizedBox(height: 20),

                    FilledButton.icon(

                      onPressed: () async {

                        await Navigator.pushNamed(context, "/auth");

                        _checkAuthUser();

                      },

                      icon: const Icon(Icons.login),

                      label: const Text("Sign In"),

                      style: FilledButton.styleFrom(

                        padding: const EdgeInsets.symmetric(

                          horizontal: 24,

                          vertical: 12,

                        ),

                      ),

                    ),

                  ],

                ),

              ),

            );

  

      return Scaffold(

        appBar: AppBar(

          title: const Text("Settings"),

          centerTitle: true,

          actions: [

            IconButton(

              icon: const Icon(Icons.refresh),

              onPressed: () {

                _checkAuthUser();

                _loadPackageInfo();

              },

              tooltip: 'Refresh',

            ),

          ],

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

                    child: SingleChildScrollView(

                      child: Column(

                        children: [

                          _fontPreview(),

                          _fontFamilySelector(),

                          _fontSizeSelector(),

                          _fontWeightSelector(),

                          _bookmarkColorSelector(),

                          _appearanceSettings(),

                          _appSettings(),

                          _resetFontSettings(),

                          const SizedBox(height: 20),

                        ],

                      ),

                    ),

                  ),

                ],

              );

            } else {

              return SingleChildScrollView(

                child: Column(

                  children: [

                    profileOrLogin,

                    _fontPreview(),

                    _fontFamilySelector(),

                    _fontSizeSelector(),

                    _fontWeightSelector(),

                    _bookmarkColorSelector(),

                    _appearanceSettings(),

                    _appSettings(),

                    _resetFontSettings(),

                    const SizedBox(height: 20),

                  ],

                ),

              );

            }

          },

        ),

      );

    }

  }

  
