import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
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
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.xlBr,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: (isDark
                      ? CupertinoColors.systemGrey6
                      : CupertinoColors.tertiarySystemBackground)
                  .resolveFrom(context)
                  .withValues(alpha: 0.85),
              borderRadius: AppRadius.xlBr,
              border: Border.all(
                color: CupertinoColors.separator.withValues(alpha: 0.15),
              ),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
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
                                  ? CupertinoTheme.of(context).primaryColor
                                  : CupertinoColors.secondaryLabel
                                      .resolveFrom(context),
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
                                ? CupertinoTheme.of(context).primaryColor
                                : CupertinoColors.secondaryLabel
                                    .resolveFrom(context),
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
