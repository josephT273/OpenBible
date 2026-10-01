import 'package:flutter/material.dart';

/// Defines the shape of the spotlight cutout for a walkthrough step.
enum WalkthroughShape {
  /// Rounded rectangle matching the widget bounds plus padding.
  roundedRectangle,

  /// Circle centered on the widget bounds (e.g., for round action buttons).
  circle,

  /// Oval fitting the widget bounds plus padding.
  oval,
}

/// Preferred vertical position of the tooltip relative to the target widget.
enum TooltipPosition {
  /// Automatically places the tooltip where there is more available space.
  auto,

  /// Force placement above the target widget (clamped to screen boundaries).
  top,

  /// Force placement below the target widget (clamped to screen boundaries).
  bottom,
}

/// A single step in an in-app feature walkthrough.
class WalkthroughStep {
  /// The [GlobalKey] attached to the widget to be spotlighted.
  final GlobalKey targetKey;

  /// Header title for the tooltip card.
  final String title;

  /// Descriptive explanation of what the highlighted feature does.
  final String description;

  /// Optional icon to display next to the step title.
  final IconData? icon;

  /// Padding around the target widget for the spotlight cutout.
  final EdgeInsets padding;

  /// Border radius of the spotlight cutout (for [WalkthroughShape.roundedRectangle]).
  final double borderRadius;

  /// Shape of the spotlight cutout.
  final WalkthroughShape shape;

  /// Preferred placement of the tooltip card.
  final TooltipPosition preferredPosition;

  /// Optional callback invoked when the user taps directly on the spotlighted area.
  final VoidCallback? onTargetTap;

  const WalkthroughStep({
    required this.targetKey,
    required this.title,
    required this.description,
    this.icon,
    this.padding = const EdgeInsets.all(8.0),
    this.borderRadius = 12.0,
    this.shape = WalkthroughShape.roundedRectangle,
    this.preferredPosition = TooltipPosition.auto,
    this.onTargetTap,
  });
}
