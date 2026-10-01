import 'package:flutter/material.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

class FontSettingsScreen extends StatelessWidget {
  const FontSettingsScreen({super.key});

  void _showResetDialog(BuildContext context, FontSettingsProvider fontSettings) {
    showDialog(
      context: context,
      builder: (ctx) => AppDialog(
        title: const Text('Reset Font Settings'),
        content: const Text(
          'Are you sure you want to reset all font settings to their default values?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              fontSettings.resetToDefaults();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Font settings reset to defaults'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Scaffold(
      appBar: AppTopBar(
        titleText: 'Font & Typography',
        actions: [
          IconButton(
            icon: const Icon(Icons.restore_rounded),
            tooltip: 'Reset to defaults',
            onPressed: () => _showResetDialog(context, fontSettings),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // 1. Live Scripture Preview Card
            AppCard(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 20, color: primary),
                      const SizedBox(width: 8),
                      Text(
                        'Live Reading Preview',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: label,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${fontSettings.fontSize.toStringAsFixed(1)} pt · ${fontSettings.fontFamily}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.appThemeColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'In the beginning God created the heavens and the earth.',
                          style: TextStyle(
                            fontFamily: fontSettings.getFontFamily(),
                            fontSize: fontSettings.fontSize,
                            fontWeight: fontSettings.fontWeight,
                            height: 1.5,
                            color: label,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Genesis 1:1',
                          style: TextStyle(
                            fontFamily: fontSettings.getFontFamily(),
                            fontSize: (fontSettings.fontSize * 0.8).clamp(12.0, 22.0),
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 2. Font Family Selection
            AppCard(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.font_download_outlined, size: 20, color: primary),
                      const SizedBox(width: 8),
                      Text(
                        'Font Family',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: label,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Column(
                    children: FontSettingsProvider.availableFonts.map((font) {
                      final name = font['name']!;
                      final isSelected = fontSettings.fontFamily == name;
                      final isSystem = name == 'System';
                      final effectiveFamily = isSystem ? null : name;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colorScheme.primaryContainer.withValues(alpha: 0.35)
                              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? primary
                                : colorScheme.outlineVariant.withValues(alpha: 0.3),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          title: Text(
                            name,
                            style: TextStyle(
                              fontFamily: effectiveFamily,
                              fontSize: 16,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? primary : label,
                            ),
                          ),
                          subtitle: Text(
                            'The grace of the Lord Jesus Christ be with you.',
                            style: TextStyle(
                              fontFamily: effectiveFamily,
                              fontSize: 13,
                              color: secondaryLabel,
                            ),
                          ),
                          trailing: Icon(
                            isSelected
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: isSelected ? primary : secondaryLabel,
                          ),
                          onTap: () => fontSettings.setFontFamily(name),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // 3. Font Size Slider & Controls
            AppCard(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.format_size_rounded, size: 20, color: primary),
                          const SizedBox(width: 8),
                          Text(
                            'Text Size',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: label,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${fontSettings.fontSize.toStringAsFixed(1)} pt',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        icon: const Icon(Icons.remove_rounded, size: 18),
                        tooltip: 'Decrease size',
                        onPressed: fontSettings.fontSize > FontSettingsProvider.minFontSize
                            ? () {
                                final next = (fontSettings.fontSize - 1.0)
                                    .clamp(FontSettingsProvider.minFontSize, FontSettingsProvider.maxFontSize);
                                fontSettings.setFontSize(next);
                              }
                            : null,
                      ),
                      Expanded(
                        child: Slider(
                          value: fontSettings.fontSize,
                          min: FontSettingsProvider.minFontSize,
                          max: FontSettingsProvider.maxFontSize,
                          divisions: ((FontSettingsProvider.maxFontSize -
                                      FontSettingsProvider.minFontSize) /
                                  0.5)
                              .round(),
                          onChanged: (v) => fontSettings.setFontSize(v),
                        ),
                      ),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.add_rounded, size: 18),
                        tooltip: 'Increase size',
                        onPressed: fontSettings.fontSize < FontSettingsProvider.maxFontSize
                            ? () {
                                final next = (fontSettings.fontSize + 1.0)
                                    .clamp(FontSettingsProvider.minFontSize, FontSettingsProvider.maxFontSize);
                                fontSettings.setFontSize(next);
                              }
                            : null,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'A (Small)',
                          style: TextStyle(fontSize: 12, color: secondaryLabel),
                        ),
                        Text(
                          'Default (16 pt)',
                          style: TextStyle(fontSize: 12, color: secondaryLabel),
                        ),
                        Text(
                          'A (Large)',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: secondaryLabel),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 4. Font Weight Selector
            AppCard(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_bold_rounded, size: 20, color: primary),
                      const SizedBox(width: 8),
                      Text(
                        'Font Weight',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: label,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: FontSettingsProvider.availableFontWeights.map((weight) {
                      final isSelected = fontSettings.fontWeight == weight;
                      final weightName = fontSettings.getFontWeightName(weight);

                      return FilterChip(
                        selected: isSelected,
                        label: Text(
                          weightName,
                          style: TextStyle(
                            fontWeight: weight,
                            fontSize: 13,
                          ),
                        ),
                        onSelected: (_) => fontSettings.setFontWeight(weight),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
