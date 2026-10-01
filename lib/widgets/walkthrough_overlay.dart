import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:openbible/models/walkthrough_step.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

/// Interactive spotlight overlay widget that highlights controls one by one
/// with smooth morphing, pulsating glow, auto-scrolling, and Material 3 tooltips.
class WalkthroughOverlay extends StatefulWidget {
  final List<WalkthroughStep> steps;
  final VoidCallback onDismiss;
  final VoidCallback? onComplete;
  final VoidCallback? onSkip;

  const WalkthroughOverlay({
    super.key,
    required this.steps,
    required this.onDismiss,
    this.onComplete,
    this.onSkip,
  });

  @override
  State<WalkthroughOverlay> createState() => _WalkthroughOverlayState();
}

class _WalkthroughOverlayState extends State<WalkthroughOverlay>
    with TickerProviderStateMixin {
  int _currentIndex = 0;

  Rect? _previousRect;
  Rect? _targetRect;
  double _previousRadius = 12.0;
  double _targetRadius = 12.0;

  late final AnimationController _morphController;
  late final Animation<double> _morphAnimation;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  bool _isTransitioning = false;

  @override
  void initState() {
    super.initState();

    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _morphAnimation = CurvedAnimation(
      parent: _morphController,
      curve: Curves.easeInOutCubic,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOutSine,
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initFirstStep();
    });
  }

  @override
  void dispose() {
    _morphController.dispose();
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _initFirstStep() async {
    if (widget.steps.isEmpty) {
      widget.onDismiss();
      return;
    }
    await _moveToStep(0, animateMorph: false);
  }

  Rect? _measureStepRect(WalkthroughStep step) {
    final context = step.targetKey.currentContext;
    if (context == null || !context.mounted) return null;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    if (box.size.width <= 0 || box.size.height <= 0) return null;

    final pos = box.localToGlobal(Offset.zero);
    if (pos.dx.isNaN || pos.dy.isNaN || pos.dx.isInfinite || pos.dy.isInfinite) {
      return null;
    }
    final size = box.size;
    final p = step.padding;

    final rect = Rect.fromLTWH(
      pos.dx - p.left,
      pos.dy - p.top,
      size.width + p.horizontal,
      size.height + p.vertical,
    );

    if (step.shape == WalkthroughShape.circle) {
      final center = rect.center;
      final radius = math.max(rect.width, rect.height) / 2;
      return Rect.fromCircle(center: center, radius: radius);
    }
    return rect;
  }

  Future<void> _ensureVisible(WalkthroughStep step) async {
    final context = step.targetKey.currentContext;
    if (context != null && context.mounted) {
      final scrollable = Scrollable.maybeOf(context);
      if (scrollable != null) {
        final renderObject = context.findRenderObject();
        if (renderObject != null) {
          final viewport = RenderAbstractViewport.maybeOf(renderObject);
          if (viewport != null) {
            final offsetToReveal = viewport.getOffsetToReveal(
              renderObject,
              0.5,
            );
            final currentOffset = scrollable.position.pixels;
            if ((offsetToReveal.offset - currentOffset).abs() > 40) {
              await Scrollable.ensureVisible(
                context,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                alignment: 0.5,
              );
              await Future.delayed(const Duration(milliseconds: 80));
            }
          }
        }
      }
    }
  }

  Future<void> _moveToStep(int stepIndex, {bool animateMorph = true}) async {
    if (stepIndex < 0 || stepIndex >= widget.steps.length) return;
    _isTransitioning = true;

    final step = widget.steps[stepIndex];

    // Fade out tooltip while transitioning
    if (animateMorph) {
      await _fadeController.reverse();
    }

    // Auto-scroll to target if needed
    await _ensureVisible(step);

    // Measure new target bounds
    var measured = _measureStepRect(step);
    if (measured == null) {
      // Retry once after a frame if widget was just rendered/scrolled
      await Future.delayed(const Duration(milliseconds: 80));
      measured = _measureStepRect(step);
    }

    if (measured == null && stepIndex == 0) {
      // If the target widget isn't rendered or is in an inactive tab/screen,
      // cancel gracefully rather than showing a misplaced spotlight.
      widget.onDismiss();
      return;
    }

    final fallbackRect = Rect.fromCenter(
      center: Offset(
        MediaQuery.of(context).size.width / 2,
        MediaQuery.of(context).size.height / 3,
      ),
      width: 180,
      height: 60,
    );

    final targetRect = measured ?? fallbackRect;
    final targetRadius = step.shape == WalkthroughShape.circle
        ? targetRect.width / 2
        : step.borderRadius;

    if (!mounted) return;

    setState(() {
      _currentIndex = stepIndex;
      _previousRect = _targetRect ?? targetRect;
      _targetRect = targetRect;
      _previousRadius = _targetRadius;
      _targetRadius = targetRadius;
    });

    if (animateMorph) {
      _morphController.forward(from: 0.0);
    } else {
      _morphController.value = 1.0;
    }

    await _fadeController.forward();
    _isTransitioning = false;
  }

  void _next() {
    if (_isTransitioning) return;
    if (_currentIndex < widget.steps.length - 1) {
      _moveToStep(_currentIndex + 1);
    } else {
      _complete();
    }
  }

  void _back() {
    if (_isTransitioning || _currentIndex <= 0) return;
    _moveToStep(_currentIndex - 1);
  }

  void _skip() {
    widget.onSkip?.call();
    widget.onDismiss();
  }

  void _complete() {
    widget.onComplete?.call();
    widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenSize = MediaQuery.of(context).size;

    AppThemeColors? themeColors;
    try {
      themeColors = context.appThemeColors;
    } catch (_) {
      themeColors = null;
    }

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          widget.onSkip?.call();
          widget.onDismiss();
        }
      },
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedBuilder(
        animation: Listenable.merge([
          _morphAnimation,
          _pulseAnimation,
          _fadeAnimation,
        ]),
        builder: (context, _) {
          final t = _morphAnimation.value;
          final currentRect = (_previousRect != null && _targetRect != null)
              ? Rect.lerp(_previousRect, _targetRect, t)!
              : (_targetRect ?? Rect.zero);

          final currentRadius = math.max(
            2.0,
            (_previousRadius + (_targetRadius - _previousRadius) * t),
          );

          final currentStep = widget.steps.isNotEmpty
              ? widget.steps[_currentIndex.clamp(0, widget.steps.length - 1)]
              : null;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Custom spotlight painter
              CustomPaint(
                painter: _SpotlightPainter(
                  targetRect: currentRect,
                  borderRadius: currentRadius,
                  overlayColor: Colors.black.withValues(alpha: 0.76),
                  pulseValue: _pulseAnimation.value,
                  pulseColor: colorScheme.primary,
                  shape:
                      currentStep?.shape ?? WalkthroughShape.roundedRectangle,
                ),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    // Prevent accidental background dismiss; user can tap Skip or Next
                  },
                ),
              ),

              // Interactive cutout tap target
              if (currentRect != Rect.zero)
                Positioned.fromRect(
                  rect: currentRect,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () {
                      if (currentStep?.onTargetTap != null) {
                        currentStep!.onTargetTap!();
                      }
                      _next();
                    },
                  ),
                ),

              // Tooltip card with smooth fade
              if (currentStep != null && currentRect != Rect.zero)
                _buildTooltipCard(
                  context,
                  currentStep,
                  currentRect,
                  screenSize,
                  colorScheme,
                  themeColors,
                ),
            ],
          );
        },
      ),
    ),
  );
}

  Widget _buildTooltipCard(
    BuildContext context,
    WalkthroughStep step,
    Rect targetRect,
    Size screenSize,
    ColorScheme colorScheme,
    AppThemeColors? themeColors,
  ) {
    final theme = Theme.of(context);
    final isLastStep = _currentIndex == widget.steps.length - 1;

    // Pure, solid 100% opaque theme colors for crystal-clear readability
    final cardBg =
        (themeColors?.cardBackground ?? colorScheme.surfaceContainerLow)
            .withValues(alpha: 1.0);
    final cardBorder =
        (themeColors?.divider ?? colorScheme.outlineVariant)
            .withValues(alpha: 1.0);
    final textPrimary =
        themeColors?.textPrimary ?? colorScheme.onSurface;
    final textSecondary =
        themeColors?.textSecondary ?? colorScheme.onSurfaceVariant;
    final primaryColor =
        themeColors?.primary ?? colorScheme.primary;

    final availableBelow = screenSize.height - targetRect.bottom - 24;
    final availableAbove = targetRect.top - 24;

    bool isBelow;
    if (step.preferredPosition == TooltipPosition.top) {
      isBelow = false;
    } else if (step.preferredPosition == TooltipPosition.bottom) {
      isBelow = true;
    } else {
      isBelow = (availableBelow >= 180 || availableBelow >= availableAbove);
    }

    final cardWidth = math.min(350.0, screenSize.width - 32.0);
    double cardLeft = targetRect.center.dx - (cardWidth / 2);
    cardLeft = cardLeft.clamp(16.0, screenSize.width - cardWidth - 16.0);

    // Arrow pointer offset relative to card
    final arrowX = (targetRect.center.dx - cardLeft).clamp(
      20.0,
      cardWidth - 20.0,
    );

    return Positioned(
      left: cardLeft,
      top: isBelow
          ? (targetRect.bottom + 10.0).clamp(16.0, screenSize.height - 240.0)
          : null,
      bottom: !isBelow
          ? (screenSize.height - targetRect.top + 10.0).clamp(
              16.0,
              screenSize.height - 240.0,
            )
          : null,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SizedBox(
          width: cardWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upward arrow pointer (with 1px overlap to prevent subpixel gap)
              if (isBelow)
                Transform.translate(
                  offset: const Offset(0, 1),
                  child: Padding(
                    padding: EdgeInsets.only(left: arrowX - 7.0),
                    child: CustomPaint(
                      size: const Size(14, 7),
                      painter: _ArrowPainter(
                        color: cardBg,
                        borderColor: cardBorder,
                        isPointingUp: true,
                      ),
                    ),
                  ),
                ),

              // Card body with pure solid background and clean border
              Material(
                color: cardBg,
                elevation: 10,
                shadowColor: Colors.black.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: cardBorder,
                    width: 1.2,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Step counter pill & Skip action
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: primaryColor.withValues(alpha: 0.25),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Step ${_currentIndex + 1} of ${widget.steps.length}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: primaryColor,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: _skip,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Text(
                                'Skip',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Title with optional icon
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (step.icon != null) ...[
                            Icon(step.icon, size: 20, color: primaryColor),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Text(
                              step.title,
                              style: (theme.textTheme.titleMedium ??
                                      const TextStyle())
                                  .copyWith(
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Description
                      Text(
                        step.description,
                        style: (theme.textTheme.bodyMedium ??
                                const TextStyle())
                            .copyWith(
                          color: textSecondary,
                          height: 1.45,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Bottom action row: Progress indicators & Navigation buttons
                      Row(
                        children: [
                          // Step progress dots
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children:
                                List.generate(widget.steps.length, (idx) {
                              final isActive = idx == _currentIndex;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.only(right: 5),
                                width: isActive ? 16 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? primaryColor
                                      : cardBorder.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              );
                            }),
                          ),
                          const Spacer(),

                          // Back button
                          if (_currentIndex > 0) ...[
                            IconButton.filledTonal(
                              visualDensity: VisualDensity.compact,
                              iconSize: 18,
                              onPressed: _back,
                              icon: const Icon(Icons.arrow_back_rounded),
                              tooltip: 'Back',
                            ),
                            const SizedBox(width: 8),
                          ],

                          // Next / Done button
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              backgroundColor: primaryColor,
                              foregroundColor: colorScheme.onPrimary,
                            ),
                            onPressed: isLastStep ? _complete : _next,
                            icon: Icon(
                              isLastStep
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 16,
                            ),
                            label: Text(isLastStep ? 'Done' : 'Next'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Downward arrow pointer (with 1px overlap to prevent subpixel gap)
              if (!isBelow)
                Transform.translate(
                  offset: const Offset(0, -1),
                  child: Padding(
                    padding: EdgeInsets.only(left: arrowX - 7.0),
                    child: CustomPaint(
                      size: const Size(14, 7),
                      painter: _ArrowPainter(
                        color: cardBg,
                        borderColor: cardBorder,
                        isPointingUp: false,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter for the darkened background cutout and smooth pulsating glow ring.
class _SpotlightPainter extends CustomPainter {
  final Rect targetRect;
  final double borderRadius;
  final Color overlayColor;
  final double pulseValue;
  final Color pulseColor;
  final WalkthroughShape shape;

  _SpotlightPainter({
    required this.targetRect,
    required this.borderRadius,
    required this.overlayColor,
    required this.pulseValue,
    required this.pulseColor,
    required this.shape,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = overlayColor;
    final fullRect = Offset.zero & size;

    final path = Path()..fillType = PathFillType.evenOdd;
    path.addRect(fullRect);

    if (shape == WalkthroughShape.circle) {
      final center = targetRect.center;
      final radius = math.max(targetRect.width, targetRect.height) / 2;
      path.addOval(Rect.fromCircle(center: center, radius: radius));
    } else if (shape == WalkthroughShape.oval) {
      path.addOval(targetRect);
    } else {
      path.addRRect(
        RRect.fromRectAndRadius(targetRect, Radius.circular(borderRadius)),
      );
    }

    canvas.drawPath(path, backgroundPaint);

    // Target crisp border highlight
    final borderPaint = Paint()
      ..color = pulseColor.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    if (shape == WalkthroughShape.circle) {
      final center = targetRect.center;
      final radius = math.max(targetRect.width, targetRect.height) / 2;
      canvas.drawCircle(center, radius, borderPaint);

      // Pulsing outer halo
      final pulsePaint = Paint()
        ..color = pulseColor.withValues(alpha: (1.0 - pulseValue) * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(center, radius + (pulseValue * 7.0), pulsePaint);
    } else if (shape == WalkthroughShape.oval) {
      canvas.drawOval(targetRect, borderPaint);

      final pulsePaint = Paint()
        ..color = pulseColor.withValues(alpha: (1.0 - pulseValue) * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawOval(targetRect.inflate(pulseValue * 6.0), pulsePaint);
    } else {
      final rrect = RRect.fromRectAndRadius(
        targetRect,
        Radius.circular(borderRadius),
      );
      canvas.drawRRect(rrect, borderPaint);

      final pulsePaint = Paint()
        ..color = pulseColor.withValues(alpha: (1.0 - pulseValue) * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      final pulseRRect = RRect.fromRectAndRadius(
        targetRect.inflate(pulseValue * 6.0),
        Radius.circular(borderRadius + (pulseValue * 3.0)),
      );
      canvas.drawRRect(pulseRRect, pulsePaint);
    }
  }

  @override
  bool shouldRepaint(_SpotlightPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.pulseColor != pulseColor ||
        oldDelegate.shape != shape;
  }
}

/// Small arrow triangle connecting the tooltip card to the spotlighted widget.
class _ArrowPainter extends CustomPainter {
  final Color color;
  final Color borderColor;
  final bool isPointingUp;

  _ArrowPainter({
    required this.color,
    required this.borderColor,
    required this.isPointingUp,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final fillPath = Path();
    final strokePath = Path();

    if (isPointingUp) {
      fillPath.moveTo(0, size.height);
      fillPath.lineTo(size.width / 2, 0);
      fillPath.lineTo(size.width, size.height);
      fillPath.close();

      strokePath.moveTo(0, size.height);
      strokePath.lineTo(size.width / 2, 0);
      strokePath.lineTo(size.width, size.height);
    } else {
      fillPath.moveTo(0, 0);
      fillPath.lineTo(size.width / 2, size.height);
      fillPath.lineTo(size.width, 0);
      fillPath.close();

      strokePath.moveTo(0, 0);
      strokePath.lineTo(size.width / 2, size.height);
      strokePath.lineTo(size.width, 0);
    }

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(strokePath, borderPaint);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.isPointingUp != isPointingUp;
}
