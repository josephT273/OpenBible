
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

class FloatingTabBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTab;
  final List<FloatingTabItem> items;

  const FloatingTabBar({
    super.key,
    required this.currentIndex,
    required this.onTab,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return Container(
      decoration: BoxDecoration(
        color: themeColors.navBarBackground,
        border: Border(
          top: BorderSide(
            color: themeColors.divider.withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final isSelected = currentIndex == i;
              return Expanded(
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onTab(i);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            item.icon,
                            size: AppIconSize.medium,
                            color: isSelected
                                ? themeColors.navBarActive
                                : themeColors.navBarInactive,
                          ),
                          if (item.badge != null)
                            Positioned(
                              right: -8,
                              top: -4,
                              child: _badge(item.badge!),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: AppFontSize.micro,
                          fontWeight: isSelected
                              ? AppFontWeight.semibold
                              : AppFontWeight.regular,
                          color: isSelected
                              ? themeColors.navBarActive
                              : themeColors.navBarInactive,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      decoration: BoxDecoration(
        color: CupertinoColors.systemYellow,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

class FloatingTabItem {
  final IconData icon;
  final String label;
  final String? badge;

  const FloatingTabItem({
    required this.icon,
    required this.label,
    this.badge,
  });
}
