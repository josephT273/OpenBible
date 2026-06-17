import 'dart:math';
import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum ImageTheme {
  oceanBlue,
  sunsetOrange,
  forestGreen,
  royalPurple,
  goldBlack,
  minimalWhite,
  amoledDark,
}

enum ImageFormat { portrait, square, story }

class ShareImageScreen extends StatefulWidget {
  final String verseText;
  final String verseReference;
  final String book;
  final int chapter;

  const ShareImageScreen({
    super.key,
    required this.verseText,
    required this.verseReference,
    required this.book,
    required this.chapter,
  });

  @override
  State<ShareImageScreen> createState() => _ShareImageScreenState();
}

class _ShareImageScreenState extends State<ShareImageScreen>
    with TickerProviderStateMixin {
  final GlobalKey _repaintKey = GlobalKey();
  ImageTheme _selectedTheme = ImageTheme.oceanBlue;
  ImageFormat _selectedFormat = ImageFormat.square;
  String _selectedFont = 'Batangas';
  double _selectedFontSize = 20; // ignore: prefer_final_fields
  TextAlign _textAlign = TextAlign.center;
  bool _showWatermark = true;

  late AnimationController _gradientAnimController;
  late AnimationController _particleAnimController;
  final List<_Particle> _particles = [];
  final Random _random = Random();

  bool _showCustomization = false;
  bool _isCapturing = false;

  static const List<String> _fonts = [
    'Batangas',
    'Benaiah',
    'System Default',
    'Times New Roman',
    'Georgia',
  ];

  @override
  void initState() {
    super.initState();
    _gradientAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _particleAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _initParticles();
  }

  void _initParticles() {
    _particles.clear();
    for (int i = 0; i < 12; i++) {
      _particles.add(_Particle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: _random.nextDouble() * 4 + 2,
        speed: _random.nextDouble() * 0.3 + 0.1,
        opacity: _random.nextDouble() * 0.4 + 0.1,
      ));
    }
  }

  @override
  void dispose() {
    _gradientAnimController.dispose();
    _particleAnimController.dispose();
    super.dispose();
  }

  List<Color> get _themeColors {
    switch (_selectedTheme) {
      case ImageTheme.oceanBlue:
        return [
          const Color(0xFF0A1628),
          const Color(0xFF1A3A5C),
          const Color(0xFF2D6A9F),
          const Color(0xFF6BB8E8),
        ];
      case ImageTheme.sunsetOrange:
        return [
          const Color(0xFF1A0A0A),
          const Color(0xFF5C1A1A),
          const Color(0xFFD47324),
          const Color(0xFFFFB347),
        ];
      case ImageTheme.forestGreen:
        return [
          const Color(0xFF0A1A0A),
          const Color(0xFF1A4A1A),
          const Color(0xFF2D7A3A),
          const Color(0xFF6BBF6B),
        ];
      case ImageTheme.royalPurple:
        return [
          const Color(0xFF1A0A2E),
          const Color(0xFF3B1A6B),
          const Color(0xFF7B3FBF),
          const Color(0xFFC084FC),
        ];
      case ImageTheme.goldBlack:
        return [
          const Color(0xFF0A0A0A),
          const Color(0xFF1A1A0A),
          const Color(0xFF4A380A),
          const Color(0xFFD4AF37),
        ];
      case ImageTheme.minimalWhite:
        return [
          const Color(0xFFF5F5F5),
          const Color(0xFFE8E8E8),
          const Color(0xFFDDDDDD),
          const Color(0xFFCCCCCC),
        ];
      case ImageTheme.amoledDark:
        return [
          const Color(0xFF000000),
          const Color(0xFF0A0A0A),
          const Color(0xFF1A1A1A),
          const Color(0xFF2A2A2A),
        ];
    }
  }

  Color get _textColor {
    switch (_selectedTheme) {
      case ImageTheme.minimalWhite:
        return const Color(0xFF1A1A1A);
      case ImageTheme.amoledDark:
        return const Color(0xFFEDEDED);
      default:
        return const Color(0xFFFFFFFF);
    }
  }

  Color get _accentColor {
    switch (_selectedTheme) {
      case ImageTheme.oceanBlue:
        return const Color(0xFF6BB8E8);
      case ImageTheme.sunsetOrange:
        return const Color(0xFFFFB347);
      case ImageTheme.forestGreen:
        return const Color(0xFF6BBF6B);
      case ImageTheme.royalPurple:
        return const Color(0xFFC084FC);
      case ImageTheme.goldBlack:
        return const Color(0xFFD4AF37);
      case ImageTheme.minimalWhite:
        return const Color(0xFF8B8B8B);
      case ImageTheme.amoledDark:
        return const Color(0xFF6BB8E8);
    }
  }

  double get _aspectRatio {
    switch (_selectedFormat) {
      case ImageFormat.portrait:
        return 4 / 5;
      case ImageFormat.square:
        return 1;
      case ImageFormat.story:
        return 9 / 16;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: const Icon(CupertinoIcons.xmark, size: 22),
        ),
        middle: const Text('Share as Image'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _captureAndShare,
          child: _isCapturing
              ? const CupertinoActivityIndicator()
              : const Icon(CupertinoIcons.share, size: 22),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: GestureDetector(
                    onTap: () => setState(
                        () => _showCustomization = !_showCustomization),
                    child: RepaintBoundary(
                      key: _repaintKey,
                      child: AnimatedBuilder(
                        animation: Listenable.merge([
                          _gradientAnimController,
                          _particleAnimController,
                        ]),
                        builder: (context, _) {
                          return _buildCard();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_showCustomization) _buildCustomizationPanel(),
        ],
      ),
    );
  }

  Widget _buildCard() {
    final size = MediaQuery.of(context).size;
    final cardWidth = min(size.width - 32, 400.0);
    final cardHeight = cardWidth / _aspectRatio;

    return Container(
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          _buildGradientBackground(),
          _buildParticles(),
          _buildVerseContent(),
          if (_showWatermark) _buildWatermark(),
        ],
      ),
    );
  }

  Widget _buildGradientBackground() {
    final colors = _themeColors;
    final t = _gradientAnimController.value;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      child: CustomPaint(
        size: Size.infinite,
        painter: _GradientPainter(
          colors: colors,
          animationValue: t,
        ),
      ),
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _particleAnimController,
      builder: (context, _) {
        return CustomPaint(
          size: Size.infinite,
          painter: _ParticlePainter(
            particles: _particles,
            time: _particleAnimController.value,
            accentColor: _accentColor,
          ),
        );
      },
    );
  }

  Widget _buildVerseContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          const Spacer(flex: 2),
          Flexible(
            child: SingleChildScrollView(
              child: Text(
                widget.verseText,
                textAlign: _textAlign,
                style: TextStyle(
                  fontSize: _selectedFontSize,
                  color: _textColor,
                  fontFamily: _selectedFont == 'System Default' ? null : _selectedFont,
                  fontWeight: FontWeight.w600,
                  height: 1.6,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
          const Spacer(flex: 1),
          Container(
            width: 40,
            height: 2,
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.verseReference,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: _selectedFontSize * 0.65,
              color: _accentColor,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              decoration: TextDecoration.none,
            ),
          ),
          const Spacer(flex: 1),
        ],
      ),
    );
  }

  Widget _buildWatermark() {
    return Positioned(
      bottom: 12,
      right: 16,
      child: Text(
        'OpenBible',
        style: TextStyle(
          fontSize: 10,
          color: _textColor.withValues(alpha: 0.3),
          fontWeight: FontWeight.w400,
          letterSpacing: 1.5,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  Widget _buildCustomizationPanel() {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final surface = CupertinoColors.systemGroupedBackground.resolveFrom(context);

    return Container(
      decoration: BoxDecoration(
        color: surface,
        border: Border(
          top: BorderSide(
            color: CupertinoColors.separator.withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Theme',
                  style: TextStyle(fontSize: 13, color: secondaryLabel, decoration: TextDecoration.none)),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ImageTheme.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final theme = ImageTheme.values[i];
                    final colors = _themeColorsForIndex(i);
                    final isSelected = _selectedTheme == theme;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTheme = theme),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: colors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: isSelected
                              ? Border.all(color: CupertinoTheme.of(context).primaryColor, width: 2.5)
                              : Border.all(color: CupertinoColors.separator.withValues(alpha: 0.3)),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Text('Format',
                  style: TextStyle(fontSize: 13, color: secondaryLabel, decoration: TextDecoration.none)),
              const SizedBox(height: 8),
              Row(
                children: ImageFormat.values.map((f) {
                  final isSelected = _selectedFormat == f;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: f == ImageFormat.values.first ? 0 : 4,
                        right: f == ImageFormat.values.last ? 0 : 4,
                      ),
                      child: CupertinoButton(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        borderRadius: BorderRadius.circular(10),
                        color: isSelected
                            ? CupertinoTheme.of(context).primaryColor
                            : CupertinoColors.tertiarySystemGroupedBackground.resolveFrom(context),
                        onPressed: () => setState(() => _selectedFormat = f),
                        child: Text(
                          f.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? CupertinoTheme.of(context).primaryContrastingColor
                                : label,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildFontPicker(label),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _themeColorsForIndex(int i) {
    switch (i) {
      case 0:
        return [const Color(0xFF1A3A5C), const Color(0xFF2D6A9F)];
      case 1:
        return [const Color(0xFF5C1A1A), const Color(0xFFD47324)];
      case 2:
        return [const Color(0xFF1A4A1A), const Color(0xFF2D7A3A)];
      case 3:
        return [const Color(0xFF3B1A6B), const Color(0xFF7B3FBF)];
      case 4:
        return [const Color(0xFF1A1A0A), const Color(0xFFD4AF37)];
      case 5:
        return [const Color(0xFFE8E8E8), const Color(0xFFCCCCCC)];
      case 6:
        return [const Color(0xFF0A0A0A), const Color(0xFF2A2A2A)];
      default:
        return [const Color(0xFF1A3A5C), const Color(0xFF2D6A9F)];
    }
  }

  Widget _buildFontPicker(Color label) {
    return Row(
      children: [
        Expanded(
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            borderRadius: BorderRadius.circular(10),
            color: CupertinoColors.tertiarySystemGroupedBackground.resolveFrom(context),
            onPressed: () => _showFontPicker(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedFont,
                  style: TextStyle(fontSize: 14, color: label, decoration: TextDecoration.none),
                ),
                Icon(CupertinoIcons.chevron_down, size: 14, color: CupertinoColors.inactiveGray),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        CupertinoButton(
          padding: const EdgeInsets.all(10),
          borderRadius: BorderRadius.circular(10),
          color: CupertinoColors.tertiarySystemGroupedBackground.resolveFrom(context),
          onPressed: () => setState(() {
            _textAlign = switch (_textAlign) {
              TextAlign.left => TextAlign.center,
              TextAlign.center => TextAlign.right,
              TextAlign.right => TextAlign.left,
              _ => TextAlign.center,
            };
          }),
          child: Icon(
            switch (_textAlign) {
              TextAlign.left => CupertinoIcons.text_alignleft,
              TextAlign.center => CupertinoIcons.text_aligncenter,
              TextAlign.right => CupertinoIcons.text_alignright,
              _ => CupertinoIcons.text_aligncenter,
            },
            size: 18,
            color: label,
          ),
        ),
        const SizedBox(width: 4),
        CupertinoButton(
          padding: const EdgeInsets.all(10),
          borderRadius: BorderRadius.circular(10),
          color: CupertinoColors.tertiarySystemGroupedBackground.resolveFrom(context),
          onPressed: () {
            setState(() {
              _showWatermark = !_showWatermark;
            });
          },
          child: Icon(
            _showWatermark ? CupertinoIcons.photo_on_rectangle : CupertinoIcons.photo,
            size: 18,
            color: _showWatermark
                ? CupertinoTheme.of(context).primaryColor
                : CupertinoColors.inactiveGray,
          ),
        ),
      ],
    );
  }

  void _showFontPicker() {
    final label = CupertinoColors.label.resolveFrom(context);
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('Select Font'),
        actions: _fonts.map((font) {
          return CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _selectedFont = font);
            },
            child: Text(font, style: TextStyle(color: label, decoration: TextDecoration.none)),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<void> _captureAndShare() async {
    setState(() => _isCapturing = true);
    try {
      final boundary =
          _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      await boundary.toImage(pixelRatio: 3.0);
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/bible_verse_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: widget.verseReference,
          title: 'Bible Verse',
        ),
      );
    } catch (e) {
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('Error'),
            content: Text('Failed to share image: $e'),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }
}

class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double opacity;

  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

class _GradientPainter extends CustomPainter {
  final List<Color> colors;
  final double animationValue;

  _GradientPainter({required this.colors, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: colors,
        begin: Alignment(animationValue * 0.3, animationValue * 0.2),
        end: Alignment(1 - animationValue * 0.3, 1 - animationValue * 0.2),
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paint);

    final overlayPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          colors.last.withValues(alpha: 0.15),
          colors.last.withValues(alpha: 0),
        ],
        center: Alignment(
          animationValue * 0.5,
          0.5 + animationValue * 0.3,
        ),
        radius: 0.8,
      ).createShader(rect);
    canvas.drawRect(rect, overlayPaint);
  }

  @override
  bool shouldRepaint(_GradientPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue ||
      oldDelegate.colors != colors;
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double time;
  final Color accentColor;

  _ParticlePainter({
    required this.particles,
    required this.time,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final yOffset = (p.y + time * p.speed) % 1.0;
      final xPos = p.x * size.width;
      final yPos = yOffset * size.height;

      final paint = Paint()
        ..color = accentColor.withValues(alpha: p.opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(Offset(xPos, yPos), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) =>
      oldDelegate.time != time;
}
