import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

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

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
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

  void _showAboutDialog(BuildContext context, bool isDark) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text("About"),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'App Name: $appName',
              style: TextStyle(decoration: TextDecoration.none),
            ),
            Text(
              'Package: $packageName',
              style: TextStyle(decoration: TextDecoration.none),
            ),
            Text(
              'Version: $version',
              style: TextStyle(decoration: TextDecoration.none),
            ),
            Text(
              'Build: $buildNumber',
              style: TextStyle(decoration: TextDecoration.none),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(
    BuildContext context,
    FontSettingsProvider fontSettings,
  ) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Reset Font Settings'),
        content: const Text(
          'Are you sure you want to reset all font settings to default?',
          style: TextStyle(decoration: TextDecoration.none),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              fontSettings.resetToDefaults();
              Navigator.pop(context);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showFontFamilyPicker(
    BuildContext context,
    FontSettingsProvider fontSettings,
    bool isDark,
  ) {
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final onSurfaceVariant = isDark
        ? kDarkOnSurfaceVariant
        : kLightOnSurfaceVariant;

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        color: surface,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Select Font',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: onSurface,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              Container(height: 0.5, color: CupertinoColors.separator),
              ...FontSettingsProvider.availableFonts.map((font) {
                final isSelected = fontSettings.fontFamily == font['name'];
                return GestureDetector(
                  onTap: () {
                    fontSettings.setFontFamily(font['name']!);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: CupertinoColors.separator,
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? CupertinoIcons.checkmark_circle_fill
                              : CupertinoIcons.circle,
                          color: isSelected ? primary : onSurfaceVariant,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          font['name']!,
                          style: TextStyle(
                            fontSize: 16,
                            color: onSurface,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required List<Widget> children,
    required bool isDark,
  }) {
    final surface = isDark ? kDarkSurface : kLightSurface;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CupertinoColors.separator.withValues(alpha: 0.5),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    required bool isDark,
    bool isDestructive = false,
  }) {
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark
        ? kDarkOnSurfaceVariant
        : kLightOnSurfaceVariant;
    final iconColor = isDestructive ? kLightError : primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      color: isDestructive ? kLightError : onSurface,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: onSurfaceVariant,
                        decoration: TextDecoration.none,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing,
            if (onTap != null && trailing == null)
              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFontPreview(FontSettingsProvider fontSettings, bool isDark) {
    final surface = isDark ? kDarkSurface : kLightSurface;
    final surfaceVariant = isDark ? kDarkSurfaceVariant : kLightSurfaceVariant;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark
        ? kDarkOnSurfaceVariant
        : kLightOnSurfaceVariant;
    final primary = isDark ? kDarkPrimary : kLightPrimary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CupertinoColors.separator.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.textformat, color: primary),
              const SizedBox(width: 8),
              Text(
                'Font Preview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceVariant,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: CupertinoColors.separator.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The Lord is my shepherd; I shall not want.',
                  style: TextStyle(
                    fontSize: fontSettings.fontSize + 2,
                    fontWeight: fontSettings.fontWeight,
                    color: onSurface,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Psalm 23:1',
                  style: TextStyle(
                    fontSize: fontSettings.fontSize - 2,
                    fontWeight: FontWeight.w400,
                    color: onSurfaceVariant,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFontSizeSlider(FontSettingsProvider fontSettings, bool isDark) {
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark
        ? kDarkOnSurfaceVariant
        : kLightOnSurfaceVariant;
    final primary = isDark ? kDarkPrimary : kLightPrimary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CupertinoColors.separator.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.textformat_size, color: primary),
              const SizedBox(width: 8),
              Text(
                'Font Size',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                  decoration: TextDecoration.none,
                ),
              ),
              const Spacer(),
              Text(
                '${fontSettings.fontSize.round()}px',
                style: TextStyle(
                  fontSize: 14,
                  color: primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CupertinoSlider(
            value: fontSettings.fontSize,
            min: FontSettingsProvider.minFontSize,
            max: FontSettingsProvider.maxFontSize,
            divisions:
                ((FontSettingsProvider.maxFontSize -
                            FontSettingsProvider.minFontSize) /
                        0.5)
                    .round(),
            activeColor: primary,
            onChanged: (double value) => fontSettings.setFontSize(value),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Small',
                style: TextStyle(
                  fontSize: 13,
                  color: onSurfaceVariant,
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'Large',
                style: TextStyle(
                  fontSize: 13,
                  color: onSurfaceVariant,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFontWeightSelector(
    FontSettingsProvider fontSettings,
    bool isDark,
  ) {
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final onPrimary = isDark ? kDarkOnPrimary : kLightOnPrimary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CupertinoColors.separator.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.bold, color: primary),
              const SizedBox(width: 8),
              Text(
                'Font Weight',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                  decoration: TextDecoration.none,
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
              return GestureDetector(
                onTap: () => fontSettings.setFontWeight(weight),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primary
                        : CupertinoColors.separator.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    fontSettings.getFontWeightName(weight),
                    style: TextStyle(
                      fontWeight: weight,
                      color: isSelected ? onPrimary : onSurface,
                      fontSize: 13,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarkColorSelector(
    FontSettingsProvider fontSettings,
    bool isDark,
  ) {
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final primary = isDark ? kDarkPrimary : kLightPrimary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CupertinoColors.separator.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.paintbrush, color: primary),
              const SizedBox(width: 8),
              Text(
                'Bookmark Color',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                  decoration: TextDecoration.none,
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
                onTap: () => fontSettings.setBookmarkColor(color),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    border: isSelected
                        ? Border.all(color: CupertinoColors.white, width: 3)
                        : null,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.5),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(
                          CupertinoIcons.checkmark,
                          color: CupertinoColors.white,
                          size: 18,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;

    final content = [
      _buildFontPreview(fontSettings, isDark),
      // Font Family
      _buildSectionCard(
        isDark: isDark,
        children: [
          _buildRow(
            icon: CupertinoIcons.textformat,
            title: 'Font Family',
            subtitle: fontSettings.fontFamily,
            onTap: () => _showFontFamilyPicker(context, fontSettings, isDark),
            isDark: isDark,
          ),
        ],
      ),
      _buildFontSizeSlider(fontSettings, isDark),
      _buildFontWeightSelector(fontSettings, isDark),
      _buildBookmarkColorSelector(fontSettings, isDark),
      // Appearance
      _buildSectionCard(
        isDark: isDark,
        children: [
          _buildRow(
            icon: CupertinoIcons.moon_fill,
            title: 'Dark Mode',
            subtitle: 'Toggle between light and dark theme',
            trailing: CupertinoSwitch(
              value: themeProvider.isDarkMode,
              onChanged: themeProvider.toggleTheme,
              activeTrackColor: primary,
            ),
            isDark: isDark,
          ),
        ],
      ),
      // Bible Manager
      _buildSectionCard(
        isDark: isDark,
        children: [
          _buildRow(
            icon: CupertinoIcons.book_fill,
            title: 'Bible Manager',
            subtitle: 'Download and manage Bible versions',
            onTap: () => Navigator.pushNamed(context, "/manager"),
            isDark: isDark,
          ),
        ],
      ),
      // App info
      _buildSectionCard(
        isDark: isDark,
        children: [
          _buildRow(
            icon: CupertinoIcons.info_circle,
            title: 'About',
            subtitle: 'App version and information',
            onTap: () => _showAboutDialog(context, isDark),
            isDark: isDark,
          ),
          Container(height: 0.5, color: CupertinoColors.separator),
          _buildRow(
            icon: CupertinoIcons.question_circle,
            title: 'Help & Support',
            subtitle: 'Get help and contact support',
            onTap: () {},
            isDark: isDark,
          ),
        ],
      ),
      // Reset
      _buildSectionCard(
        isDark: isDark,
        children: [
          _buildRow(
            icon: CupertinoIcons.arrow_counterclockwise,
            title: 'Reset Font Settings',
            subtitle: 'Restore default font settings',
            onTap: () => _showResetDialog(context, fontSettings),
            isDark: isDark,
            isDestructive: true,
          ),
        ],
      ),
      const SizedBox(height: 20),
    ];

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: const Text("Settings")),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (_, constraints) {
            if (constraints.maxWidth > 600) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: Column(children: content),
                    ),
                  ),
                ],
              );
            }
            return SingleChildScrollView(child: Column(children: content));
          },
        ),
      ),
    );
  }
}
