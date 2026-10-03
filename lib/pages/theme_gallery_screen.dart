import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

class ThemeGalleryScreen extends StatelessWidget {
  const ThemeGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final label = context.appThemeColors.textPrimary;

    return Scaffold(
      appBar: const AppTopBar(
        titleText: 'Theme Gallery',
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, constraints) {
            if (constraints.maxWidth > 600) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      vertical: 32,
                      horizontal: 24,
                    ),
                    child: _buildContent(context, label),
                  ),
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.only(
                top: 16,
                left: 16,
                right: 16,
                bottom: 80,
              ),
              child: _buildContent(context, label),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Color label) {
    return Consumer<AppThemeProvider>(
      builder: (context, provider, _) {
        final currentType = provider.type;
        final activeColors = provider.colors;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Choose your theme',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: activeColors.textPrimary,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Select a theme to customize your reading experience',
              style: TextStyle(
                fontSize: 14,
                color: activeColors.textSecondary,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: AppThemeType.values.map((type) {
                final theme = kThemePresets[type]!;
                final isSelected = type == currentType;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    provider.setTheme(type);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: (MediaQuery.of(context).size.width - 44) / 2,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? theme.primary
                            : theme.divider.withValues(alpha: 0.3),
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(type.icon, size: 16, color: theme.primary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                type.displayName,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: theme.textPrimary,
                                  decoration: TextDecoration.none,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: theme.primary,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'The Lord is my shepherd; I shall not want.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.textPrimary,
                                  decoration: TextDecoration.none,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Psalm 23:1',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: theme.textSecondary,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 20,
                          decoration: BoxDecoration(
                            color: theme.navBarBackground,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: theme.divider.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Icon(Icons.home_rounded, size: 10,
                                  color: theme.navBarActive),
                              Icon(Icons.menu_book_rounded, size: 10,
                                  color: theme.navBarInactive),
                              Icon(Icons.search_rounded, size: 10,
                                  color: theme.navBarInactive),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _swatch(theme.primary),
                            const SizedBox(width: 4),
                            _swatch(theme.secondary),
                            const SizedBox(width: 4),
                            _swatch(theme.background),
                            const SizedBox(width: 4),
                            _swatch(theme.surface),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  Widget _swatch(Color color) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
    );
  }
}
