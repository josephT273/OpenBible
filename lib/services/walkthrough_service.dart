import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/models/walkthrough_step.dart';
import 'package:openbible/widgets/walkthrough_overlay.dart';

/// Metadata for registered walkthrough tours, used for replay and settings management.
class WalkthroughTourInfo {
  final String id;
  final String title;
  final String description;
  final IconData icon;

  const WalkthroughTourInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });
}

/// Central service managing in-app feature walkthroughs, local persistence,
/// and smooth spotlight overlay presentation.
class WalkthroughService {
  static const String _boxName = 'settings';
  static const String _prefix = 'walkthrough_completed_';

  /// Predefined feature tour identifiers.
  static const String tourHome = 'home_screen_tour';
  static const String tourBible = 'bible_screen_tour';

  /// Registered tours available to replay from Settings/Help.
  static const List<WalkthroughTourInfo> availableTours = [
    WalkthroughTourInfo(
      id: tourHome,
      title: 'Home Screen Tour',
      description: 'Daily verses, streak progress, reading plans & study hub.',
      icon: Icons.home_rounded,
    ),
    WalkthroughTourInfo(
      id: tourBible,
      title: 'Bible Reader Tour',
      description: 'Book & chapter picker, split-screen reading, font sizing & references.',
      icon: Icons.menu_book_rounded,
    ),
  ];

  static OverlayEntry? _activeEntry;

  /// Whether a feature walkthrough is currently displayed on screen.
  static bool get isRunning => _activeEntry != null;

  static Future<Box> _getBox() => Hive.openBox(_boxName);

  /// Checks if the given feature walkthrough has already been completed or skipped.
  static Future<bool> isCompleted(String featureId) async {
    final box = await _getBox();
    return (box.get('$_prefix$featureId', defaultValue: false) as bool);
  }

  /// Marks the walkthrough as completed so it will not auto-trigger again.
  static Future<void> markCompleted(String featureId) async {
    final box = await _getBox();
    await box.put('$_prefix$featureId', true);
  }

  /// Resets the completion status for a specific feature walkthrough.
  static Future<void> reset(String featureId) async {
    final box = await _getBox();
    await box.put('$_prefix$featureId', false);
  }

  /// Resets all feature walkthroughs so they will show again on next screen visit.
  static Future<void> resetAll() async {
    final box = await _getBox();
    for (final tour in availableTours) {
      await box.put('$_prefix${tour.id}', false);
    }
    // Also scan all keys with prefix
    for (final key in box.keys) {
      if (key is String && key.startsWith(_prefix)) {
        await box.put(key, false);
      }
    }
  }

  /// Dismisses any currently running walkthrough overlay.
  static void dismissActive() {
    _activeEntry?.remove();
    _activeEntry = null;
  }

  /// Shows the walkthrough only if the user has not completed it yet.
  ///
  /// Waits for [initialDelay] so the page can finish building and lay out its widgets.
  static Future<bool> showIfFirstTime(
    BuildContext context, {
    required String featureId,
    required List<WalkthroughStep> steps,
    Duration initialDelay = const Duration(milliseconds: 650),
    VoidCallback? onComplete,
    VoidCallback? onSkip,
  }) async {
    if (await isCompleted(featureId)) {
      return false;
    }

    await Future.delayed(initialDelay);
    if (!context.mounted || isRunning) return false;

    // Check completion again after delay
    if (await isCompleted(featureId)) {
      return false;
    }

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      return false;
    }

    await show(
      context,
      featureId: featureId,
      steps: steps,
      onComplete: onComplete,
      onSkip: onSkip,
    );
    return true;
  }

  /// Directly displays the walkthrough overlay regardless of prior completion.
  static Future<void> show(
    BuildContext context, {
    required String featureId,
    required List<WalkthroughStep> steps,
    VoidCallback? onComplete,
    VoidCallback? onSkip,
  }) async {
    if (!context.mounted || steps.isEmpty) return;

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;

    dismissActive();

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => Material(
        type: MaterialType.transparency,
        child: WalkthroughOverlay(
          steps: steps,
          onDismiss: () {
            entry.remove();
            if (_activeEntry == entry) {
              _activeEntry = null;
            }
          },
          onComplete: () async {
            await markCompleted(featureId);
            onComplete?.call();
          },
          onSkip: () async {
            await markCompleted(featureId);
            onSkip?.call();
          },
        ),
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }
}
