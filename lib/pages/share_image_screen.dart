import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gal/gal.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

enum ImageTheme {
  oceanBlue,
  sunsetOrange,
  forestGreen,
  royalPurple,
  goldBlack,
  roseGold,
  emeraldGold,
  crimsonNight,
  lavenderDusk,
  vintageParchment,
  electricTeal,
  minimalWhite,
  amoledDark,
}

enum CardLayout {
  modern,
  classic,
  editorial,
  framed,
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
  CardLayout _selectedLayout = CardLayout.modern;
  ImageFormat _selectedFormat = ImageFormat.square;
  String _selectedFont = 'Batangas';
  double _selectedFontSize = 20;
  TextAlign _textAlign = TextAlign.center;
  bool _showWatermark = true;
  int _activeTabIndex = 0;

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
        return ImageTheme.vintageParchment;
      case AppThemeType.desertSand:
        return ImageTheme.sunsetOrange;
      case AppThemeType.burgundy:
        return ImageTheme.crimsonNight;
    }
  }

  void _initParticles() {
    _particles.clear();
    for (int i = 0; i < 14; i++) {
      _particles.add(
        _Particle(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          size: _random.nextDouble() * 3.5 + 1.5,
          speed: _random.nextDouble() * 0.25 + 0.08,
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
      case ImageTheme.roseGold:
        return [
          const Color(0xFF2B101E),
          const Color(0xFF5A1E3C),
          const Color(0xFF9E4770),
          const Color(0xFFF7B2BD),
        ];
      case ImageTheme.emeraldGold:
        return [
          const Color(0xFF041C15),
          const Color(0xFF0B3C2E),
          const Color(0xFF176B53),
          const Color(0xFFE5C07B),
        ];
      case ImageTheme.crimsonNight:
        return [
          const Color(0xFF1F080C),
          const Color(0xFF4A101A),
          const Color(0xFF8B1E32),
          const Color(0xFFFF8FA3),
        ];
      case ImageTheme.lavenderDusk:
        return [
          const Color(0xFF110E26),
          const Color(0xFF28234D),
          const Color(0xFF554D8A),
          const Color(0xFFA69EE3),
        ];
      case ImageTheme.vintageParchment:
        return [
          const Color(0xFF2A2015),
          const Color(0xFF4E3D2A),
          const Color(0xFF8C7355),
          const Color(0xFFD9C5A0),
        ];
      case ImageTheme.electricTeal:
        return [
          const Color(0xFF041820),
          const Color(0xFF0A3442),
          const Color(0xFF116982),
          const Color(0xFF00E5FF),
        ];
      case ImageTheme.minimalWhite:
        return [
          const Color(0xFFF8F9FA),
          const Color(0xFFE9ECEF),
          const Color(0xFFDEE2E6),
          const Color(0xFFCED4DA),
        ];
      case ImageTheme.amoledDark:
        return [
          const Color(0xFF000000),
          const Color(0xFF080808),
          const Color(0xFF121212),
          const Color(0xFF222222),
        ];
    }
  }

  Color get _textColor {
    switch (_selectedTheme) {
      case ImageTheme.minimalWhite:
        return const Color(0xFF1A1A1A);
      case ImageTheme.vintageParchment:
        return const Color(0xFFF5EFEB);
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
      case ImageTheme.roseGold:
        return const Color(0xFFF7B2BD);
      case ImageTheme.emeraldGold:
        return const Color(0xFFE5C07B);
      case ImageTheme.crimsonNight:
        return const Color(0xFFFF8FA3);
      case ImageTheme.lavenderDusk:
        return const Color(0xFFA69EE3);
      case ImageTheme.vintageParchment:
        return const Color(0xFFD9C5A0);
      case ImageTheme.electricTeal:
        return const Color(0xFF00E5FF);
      case ImageTheme.minimalWhite:
        return const Color(0xFF555555);
      case ImageTheme.amoledDark:
        return const Color(0xFF6BB8E8);
    }
  }

  String _getThemeName(ImageTheme theme) {
    switch (theme) {
      case ImageTheme.oceanBlue:
        return 'Ocean Blue';
      case ImageTheme.sunsetOrange:
        return 'Sunset Amber';
      case ImageTheme.forestGreen:
        return 'Pine Forest';
      case ImageTheme.royalPurple:
        return 'Royal Violet';
      case ImageTheme.goldBlack:
        return 'Gold Obsidian';
      case ImageTheme.roseGold:
        return 'Rose Gold';
      case ImageTheme.emeraldGold:
        return 'Emerald';
      case ImageTheme.crimsonNight:
        return 'Crimson';
      case ImageTheme.lavenderDusk:
        return 'Lavender';
      case ImageTheme.vintageParchment:
        return 'Parchment';
      case ImageTheme.electricTeal:
        return 'Cyber Teal';
      case ImageTheme.minimalWhite:
        return 'Clean White';
      case ImageTheme.amoledDark:
        return 'OLED Dark';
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
    return Scaffold(
      appBar: AppTopBar(
        titleText: "Share Verse Image",
        actions: [
          IconButton(
            icon: Icon(
              _showWatermark
                  ? Icons.branding_watermark_rounded
                  : Icons.branding_watermark_outlined,
              size: 20,
            ),
            tooltip: _showWatermark ? 'Watermark On' : 'Watermark Off',
            onPressed: () => setState(() => _showWatermark = !_showWatermark),
          ),
        ],
      ),
      body: Column(
        children: [
          // Canvas Preview
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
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

          // Customization Console Panel
          _buildCustomizationPanel(),
        ],
      ),
    );
  }

  Widget _buildCard() {
    final size = MediaQuery.of(context).size;
    final cardWidth = min(size.width - 32, 380.0);
    final minHeight = cardWidth / _aspectRatio;

    return Container(
      width: cardWidth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: _buildGradientBackground()),
          Positioned.fill(child: _buildParticles()),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: _buildLayoutContent(),
          ),
          if (_showWatermark) _buildWatermark(),
        ],
      ),
    );
  }

  Widget _buildGradientBackground() {
    final colors = _themeColors;
    final t = _gradientAnimController.value;

    return CustomPaint(
      size: Size.infinite,
      painter: _GradientPainter(colors: colors, animationValue: t),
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

  Widget _buildLayoutContent() {
    switch (_selectedLayout) {
      case CardLayout.modern:
        return _buildModernLayout();
      case CardLayout.classic:
        return _buildClassicLayout();
      case CardLayout.editorial:
        return _buildEditorialLayout();
      case CardLayout.framed:
        return _buildFramedLayout();
    }
  }

  Widget _buildModernLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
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
              fontFamily: _selectedFont == 'System Default' ? null : _selectedFont,
              fontWeight: FontWeight.w600,
              height: 1.6,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 44,
            height: 2.5,
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.verseReference,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: _selectedFontSize * 0.65,
              color: _accentColor,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassicLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 38),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.format_quote_rounded,
            size: 36,
            color: _accentColor.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Text(
            widget.verseText,
            textAlign: _textAlign,
            style: TextStyle(
              fontSize: _selectedFontSize,
              color: _textColor,
              fontFamily: _selectedFont == 'System Default' ? null : _selectedFont,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
              height: 1.65,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 24, height: 1, color: _accentColor.withValues(alpha: 0.5)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  widget.verseReference,
                  style: TextStyle(
                    fontSize: _selectedFontSize * 0.68,
                    color: _accentColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              Container(width: 24, height: 1, color: _accentColor.withValues(alpha: 0.5)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditorialLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _accentColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              widget.verseReference.toUpperCase(),
              style: TextStyle(
                fontSize: (_selectedFontSize * 0.55).clamp(11.0, 14.0),
                fontWeight: FontWeight.bold,
                color: _accentColor,
                letterSpacing: 1.2,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.verseText,
            textAlign: _textAlign,
            style: TextStyle(
              fontSize: _selectedFontSize * 1.05,
              color: _textColor,
              fontFamily: _selectedFont == 'System Default' ? null : _selectedFont,
              fontWeight: FontWeight.w700,
              height: 1.5,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFramedLayout() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _accentColor.withValues(alpha: 0.45),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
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
                fontFamily: _selectedFont == 'System Default' ? null : _selectedFont,
                fontWeight: FontWeight.w600,
                height: 1.6,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: _accentColor.withValues(alpha: 0.5), width: 1),
                  bottom: BorderSide(color: _accentColor.withValues(alpha: 0.5), width: 1),
                ),
              ),
              child: Text(
                widget.verseReference,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: _selectedFontSize * 0.65,
                  color: _accentColor,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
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
          fontSize: 13,
          color: _textColor.withValues(alpha: 0.35),
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  Widget _buildCustomizationPanel() {
    final colors = context.appThemeColors;
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.divider.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Segmented Tab Selector
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.all(3),
                child: Row(
                  children: [
                    _tabButton(0, Icons.palette_outlined, 'Color', primary, colors),
                    _tabButton(1, Icons.dashboard_customize_outlined, 'Style', primary, colors),
                    _tabButton(2, Icons.text_fields_rounded, 'Type', primary, colors),
                    _tabButton(3, Icons.aspect_ratio_rounded, 'Canvas', primary, colors),
                  ],
                ),
              ),
            ),

            // Tab Content
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64, maxHeight: 110),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _buildActiveTabContent(colors, primary),
              ),
            ),

            // Save and Share Action Buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text("Save Image"),
                      onPressed: _saveToDevice,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text("Share Verse"),
                      onPressed: _captureAndShare,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(int index, IconData icon, String label, Color primary, AppThemeColors colors) {
    final isSelected = _activeTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeTabIndex = index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? colors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? primary : colors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? primary : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTabContent(AppThemeColors colors, Color primary) {
    switch (_activeTabIndex) {
      case 0:
        return _buildThemeSelector(primary, colors);
      case 1:
        return _buildLayoutSelector(primary, colors);
      case 2:
        return _buildTypographySelector(primary, colors);
      case 3:
        return _buildCanvasSelector(primary, colors);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildThemeSelector(Color primary, AppThemeColors colors) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: ImageTheme.values.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (_, i) {
        final theme = ImageTheme.values[i];
        final gradientColors = _themeColorsForTheme(theme);
        final isSelected = _selectedTheme == theme;
        return InkWell(
          onTap: () => setState(() => _selectedTheme = theme),
          borderRadius: BorderRadius.circular(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: isSelected
                      ? Border.all(color: primary, width: 2.5)
                      : Border.all(color: colors.divider.withValues(alpha: 0.3)),
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 20, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                _getThemeName(theme),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? primary : colors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Color> _themeColorsForTheme(ImageTheme theme) {
    switch (theme) {
      case ImageTheme.oceanBlue:
        return [const Color(0xFF1A3A5C), const Color(0xFF2D6A9F)];
      case ImageTheme.sunsetOrange:
        return [const Color(0xFF5C1A1A), const Color(0xFFD47324)];
      case ImageTheme.forestGreen:
        return [const Color(0xFF1A4A1A), const Color(0xFF2D7A3A)];
      case ImageTheme.royalPurple:
        return [const Color(0xFF3B1A6B), const Color(0xFF7B3FBF)];
      case ImageTheme.goldBlack:
        return [const Color(0xFF1A1A0A), const Color(0xFFD4AF37)];
      case ImageTheme.roseGold:
        return [const Color(0xFF5A1E3C), const Color(0xFF9E4770)];
      case ImageTheme.emeraldGold:
        return [const Color(0xFF0B3C2E), const Color(0xFF176B53)];
      case ImageTheme.crimsonNight:
        return [const Color(0xFF4A101A), const Color(0xFF8B1E32)];
      case ImageTheme.lavenderDusk:
        return [const Color(0xFF28234D), const Color(0xFF554D8A)];
      case ImageTheme.vintageParchment:
        return [const Color(0xFF4E3D2A), const Color(0xFF8C7355)];
      case ImageTheme.electricTeal:
        return [const Color(0xFF0A3442), const Color(0xFF00E5FF)];
      case ImageTheme.minimalWhite:
        return [const Color(0xFFE9ECEF), const Color(0xFFCED4DA)];
      case ImageTheme.amoledDark:
        return [const Color(0xFF080808), const Color(0xFF222222)];
    }
  }

  Widget _buildLayoutSelector(Color primary, AppThemeColors colors) {
    return Row(
      children: CardLayout.values.map((layout) {
        final isSelected = _selectedLayout == layout;
        final name = switch (layout) {
          CardLayout.modern => 'Modern',
          CardLayout.classic => 'Classic',
          CardLayout.editorial => 'Editorial',
          CardLayout.framed => 'Framed',
        };
        final icon = switch (layout) {
          CardLayout.modern => Icons.view_headline_rounded,
          CardLayout.classic => Icons.format_quote_rounded,
          CardLayout.editorial => Icons.newspaper_rounded,
          CardLayout.framed => Icons.crop_square_rounded,
        };

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: () => setState(() => _selectedLayout = layout),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? primary.withValues(alpha: 0.12) : colors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? primary : colors.divider.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 22, color: isSelected ? primary : colors.textSecondary),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? primary : colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTypographySelector(Color primary, AppThemeColors colors) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Font Family List
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _fonts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final font = _fonts[i];
              final isSelected = _selectedFont == font;
              return ChoiceChip(
                label: Text(
                  font,
                  style: TextStyle(
                    fontFamily: font == 'System Default' ? null : font,
                    fontSize: 12,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => setState(() => _selectedFont = font),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // Size & Alignment Control
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.text_fields, size: 16, color: colors.textSecondary),
                  Expanded(
                    child: Slider(
                      value: _selectedFontSize,
                      min: 14,
                      max: 32,
                      divisions: 9,
                      label: '${_selectedFontSize.toInt()}',
                      onChanged: (val) => setState(() => _selectedFontSize = val),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                switch (_textAlign) {
                  TextAlign.left => Icons.format_align_left_rounded,
                  TextAlign.center => Icons.format_align_center_rounded,
                  TextAlign.right => Icons.format_align_right_rounded,
                  _ => Icons.format_align_center_rounded,
                },
                size: 20,
                color: colors.textPrimary,
              ),
              tooltip: 'Alignment',
              onPressed: () => setState(() {
                _textAlign = switch (_textAlign) {
                  TextAlign.left => TextAlign.center,
                  TextAlign.center => TextAlign.right,
                  TextAlign.right => TextAlign.left,
                  _ => TextAlign.center,
                };
              }),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCanvasSelector(Color primary, AppThemeColors colors) {
    return Row(
      children: ImageFormat.values.map((f) {
        final isSelected = _selectedFormat == f;
        final label = switch (f) {
          ImageFormat.square => 'Square 1:1',
          ImageFormat.portrait => 'Portrait 4:5',
          ImageFormat.story => 'Story 9:16',
        };
        final icon = switch (f) {
          ImageFormat.square => Icons.crop_square_rounded,
          ImageFormat.portrait => Icons.crop_portrait_rounded,
          ImageFormat.story => Icons.smartphone_rounded,
        };

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: () => setState(() => _selectedFormat = f),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? primary.withValues(alpha: 0.12) : colors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? primary : colors.divider.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 20, color: isSelected ? primary : colors.textSecondary),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? primary : colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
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
        AppDialog.show(
          context,
          title: const Text('Error'),
          content: Text('Failed to save: $e'),
          actions: [
            AppDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      }
    }
  }

  Future<void> _captureAndShare() async {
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

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: widget.verseReference,
          title: 'Bible Verse',
        ),
      );
    } catch (e) {
      if (mounted) {
        AppDialog.show(
          context,
          title: const Text('Error'),
          content: Text('Failed to share image: $e'),
          actions: [
            AppDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      }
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
