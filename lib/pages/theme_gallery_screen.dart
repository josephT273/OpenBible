import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:provider/provider.dart';

class ThemeGalleryScreen extends StatelessWidget {
  const ThemeGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final label = context.appThemeColors.textPrimary;

    return CupertinoPageScaffold(
      navigationBar: GlassNavigationBar(
        middle: Text('Theme Gallery'),
      ),
      child: SafeArea(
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
                bottom: 180,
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Choose your theme',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: label,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Select a theme to customize your reading experience',
              style: TextStyle(
                fontSize: 14,
                color: context.appThemeColors.textSecondary,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppThemeType.values.map((type) {
                final theme = kThemePresets[type]!;
                final isSelected = type == currentType;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    provider.setTheme(type);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: (MediaQuery.of(context).size.width - 52) / 2 - 5,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? theme.primary
                            : theme.divider,
                        width: isSelected ? 2 : 0.5,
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
                                  fontSize: 12,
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
                                CupertinoIcons.check_mark_circled_solid,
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
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'The Lord is my shepherd; I shall not want.',
                                style: TextStyle(
                                  fontSize: 10,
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
                                  fontSize: 8,
                                  color: theme.textSecondary,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 16,
                          decoration: BoxDecoration(
                            color: theme.navBarBackground,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: theme.divider.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Icon(CupertinoIcons.house_fill, size: 7,
                                  color: theme.navBarActive),
                              Icon(CupertinoIcons.book_fill, size: 7,
                                  color: theme.navBarInactive),
                              Icon(CupertinoIcons.search, size: 7,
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
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
    );
  }
}
