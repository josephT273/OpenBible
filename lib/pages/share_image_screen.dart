import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gal/gal.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/glass_dialog.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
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
  double _selectedFontSize = 20;
  TextAlign _textAlign = TextAlign.center;
  bool _showWatermark = true;

  late AnimationController _gradientAnimController;
  late AnimationController _particleAnimController;
  final List<_Particle> _particles = [];
  final Random _random = Random();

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedTheme = _themeFromAppTheme();
    if (mounted) setState(() {});
  }

  ImageTheme _themeFromAppTheme() {
    final appTheme = context.read<AppThemeProvider>().type;
    switch (appTheme) {
      case AppThemeType.oceanBlue:
        return ImageTheme.oceanBlue;
      case AppThemeType.forest:
        return ImageTheme.forestGreen;
      case AppThemeType.royalPurple:
        return ImageTheme.royalPurple;
      case AppThemeType.classicDark:
      case AppThemeType.midnightNavy:
        return ImageTheme.amoledDark;
      case AppThemeType.classicLight:
      case AppThemeType.slateMinimal:
        return ImageTheme.minimalWhite;
      case AppThemeType.sepia:
      case AppThemeType.parchment:
      case AppThemeType.desertSand:
        return ImageTheme.sunsetOrange;
      case AppThemeType.burgundy:
        return ImageTheme.goldBlack;
    }
  }

  void _initParticles() {
    _particles.clear();
    for (int i = 0; i < 12; i++) {
      _particles.add(
        _Particle(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          size: _random.nextDouble() * 4 + 2,
          speed: _random.nextDouble() * 0.3 + 0.1,
          opacity: _random.nextDouble() * 0.4 + 0.1,
        ),
      );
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
      navigationBar: GlassNavigationBar(middle: Text("Share")),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 80),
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
          _buildCustomizationPanel(),
        ],
      ),
    );
  }

  Widget _buildCard() {
    final size = MediaQuery.of(context).size;
    final cardWidth = min(size.width - 32, 400.0);
    final minHeight = cardWidth / _aspectRatio;

    return Container(
      width: cardWidth,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
          children: [
            Positioned.fill(child: _buildGradientBackground()),
            Positioned.fill(child: _buildParticles()),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: _buildVerseContent(),
            ),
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
        painter: _GradientPainter(colors: colors, animationValue: t),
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.verseText,
            textAlign: _textAlign,
            style: TextStyle(
              fontSize: _selectedFontSize,
              color: _textColor,
              fontFamily: _selectedFont == 'System Default'
                  ? null
                  : _selectedFont,
              fontWeight: FontWeight.w600,
              height: 1.6,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 20),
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
        ],
      ),
    );
  }

  Widget _buildWatermark() {
    return Positioned(
      bottom: 12,
      left: 16,
      child: Text(
        'OpenBible',
        style: TextStyle(
          fontSize: 14,
          color: _textColor.withValues(alpha: 0.3),
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  Widget _buildCustomizationPanel() {
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final surface = context.appThemeColors.background;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        border: Border(
          top: BorderSide(
            color: context.appThemeColors.divider.withValues(alpha: 0.3),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _saveToDevice,
                    child: Row(
                      children: [
                        Icon(CupertinoIcons.floppy_disk),
                        SizedBox(width: 10),
                        Text(
                          "Save",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _captureAndShare,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(CupertinoIcons.share),
                        SizedBox(width: 10),
                        Text(
                          "Share",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),

              _buildSectionLabel('Theme', secondaryLabel),
              const SizedBox(height: 8),
              _buildThemeRow(),
              const SizedBox(height: 10),
              _buildSectionLabel('Format', secondaryLabel),
              const SizedBox(height: 8),
              _buildFormatRow(label, secondaryLabel),
              const SizedBox(height: 10),
              _buildSectionLabel('Font', secondaryLabel),
              const SizedBox(height: 8),
              _buildFontChips(label),
              const SizedBox(height: 10),
              _buildToolRow(label, secondaryLabel),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text, Color secondaryLabel) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        color: secondaryLabel,
        decoration: TextDecoration.none,
      ),
    );
  }

  Widget _buildThemeRow() {
    return SizedBox(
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
                    ? Border.all(
                        color: CupertinoTheme.of(context).primaryColor,
                        width: 2.5,
                      )
                    : Border.all(
                        color: context.appThemeColors.divider.withValues(
                          alpha: 0.3,
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFormatRow(Color label, Color secondaryLabel) {
    return Row(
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
                  : context.appThemeColors.cardBackground,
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
    );
  }

  Widget _buildFontChips(Color label) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _fonts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final font = _fonts[i];
          final isSelected = _selectedFont == font;
          return GestureDetector(
            onTap: () => setState(() => _selectedFont = font),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? CupertinoTheme.of(context).primaryColor
                    : context.appThemeColors.cardBackground,
                borderRadius: BorderRadius.circular(18),
                border: isSelected
                    ? null
                    : Border.all(
                        color: context.appThemeColors.divider.withValues(
                          alpha: 0.3,
                        ),
                      ),
              ),
              child: Text(
                font,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontFamily: font == 'System Default' ? null : font,
                  color: isSelected
                      ? CupertinoTheme.of(context).primaryContrastingColor
                      : label,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildToolRow(Color label, Color secondaryLabel) {
    return Row(
      children: [
        Expanded(
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            borderRadius: BorderRadius.circular(10),
            color: context.appThemeColors.cardBackground,
            onPressed: () {
              setState(() {
                _selectedFontSize = switch (_selectedFontSize) {
                  16 => 20,
                  20 => 24,
                  24 => 28,
                  28 => 32,
                  32 => 16,
                  _ => 20,
                };
              });
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Size',
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryLabel,
                    decoration: TextDecoration.none,
                  ),
                ),
                Text(
                  '${_selectedFontSize.toInt()}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        CupertinoButton(
          padding: const EdgeInsets.all(10),
          borderRadius: BorderRadius.circular(10),
          color: context.appThemeColors.cardBackground,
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
          color: context.appThemeColors.cardBackground,
          onPressed: () => setState(() => _showWatermark = !_showWatermark),
          child: Icon(
            _showWatermark
                ? CupertinoIcons.photo_on_rectangle
                : CupertinoIcons.photo,
            size: 18,
            color: _showWatermark
                ? CupertinoTheme.of(context).primaryColor
                : context.appThemeColors.navBarInactive,
          ),
        ),
      ],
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

  Future<void> _saveToDevice() async {
    try {
      final boundary =
          _repaintKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/bible_verse_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(byteData.buffer.asUint8List());

      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final granted = await Gal.requestAccess();
        if (!granted) {
          if (mounted) {
            Fluttertoast.showToast(msg: 'Permission denied to save image');
          }
          return;
        }
      }

      await Gal.putImage(file.path);
      if (mounted) {
        Fluttertoast.showToast(msg: 'Saved to gallery');
      }
    } catch (e) {
      if (mounted) {
        GlassDialog.show(
          context,
          title: const Text('Error'),
          content: Text('Failed to save: $e'),
          actions: [
            GlassDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      }
    } finally {}
  }

  Future<void> _captureAndShare() async {
    try {
      final boundary =
          _repaintKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      await boundary.toImage(pixelRatio: 3.0);
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/bible_verse_${DateTime.now().millisecondsSinceEpoch}.png',
      );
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
        GlassDialog.show(
          context,
          title: const Text('Error'),
          content: Text('Failed to share image: $e'),
          actions: [
            GlassDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      }
    } finally {}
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
        center: Alignment(animationValue * 0.5, 0.5 + animationValue * 0.3),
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
  bool shouldRepaint(_ParticlePainter oldDelegate) => oldDelegate.time != time;
}
