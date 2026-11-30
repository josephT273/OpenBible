import 'package:flutter/material.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/theme/colors.dart';

class FontSettingsProvider extends ChangeNotifier {
  String _fontFamily = 'Batangas';
  double _fontSize = 16.0;
  FontWeight _fontWeight = FontWeight.normal;
  Color _bookmarkColor = kBookmarkBlue;

  static const List<Map<String, String>> availableFonts = [
    {'name': 'Batangas', 'file': 'Batangas Bold 700.otf'},
    {'name': 'Benaiah', 'file': 'Benaiah.otf'},
    {'name': 'Benaiah (TTF)', 'file': 'Benaiah.ttf'},
    {'name': 'System Default', 'file': ''},
    {'name': 'Roboto', 'file': ''},
    {'name': 'Arial', 'file': ''},
    {'name': 'Times New Roman', 'file': ''},
  ];

  static const List<Color> availableBookmarkColors = kAvailableBookmarkColors;

  static const List<FontWeight> availableFontWeights = [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w700,
  ];

  static const double minFontSize = 12.0;
  static const double maxFontSize = 24.0;

  SettingsService get _settings => SettingsService.instance;

  FontSettingsProvider() {
    initialize();
  }

  void initialize() {
    _loadSettings();
  }

  void _loadSettings() {
    _fontFamily = _settings.getString('fontFamily') ?? 'Batangas';
    _fontSize = _settings.getDouble('fontSize', 16.0);
    final weightValue = _settings.getInt('fontWeight', 400);
    _fontWeight = FontWeight.values.firstWhere(
      (w) => w.value == weightValue - 100,
      orElse: () => FontWeight.normal,
    );
    final colorValue = _settings.getInt(
      'bookmarkColor',
      kBookmarkBlue.toARGB32(),
    );
    _bookmarkColor = Color(colorValue);
    notifyListeners();
  }

  String? getFontFamily() {
    if (_fontFamily == 'System Default' || _fontFamily.isEmpty) return null;
    return _fontFamily;
  }

  String get fontFamily => _fontFamily;
  double get fontSize => _fontSize;
  FontWeight get fontWeight => _fontWeight;
  Color get bookmarkColor => _bookmarkColor;

  void setFontFamily(String family) {
    if (_fontFamily != family) {
      _fontFamily = family;
      _settings.put('fontFamily', family);
      notifyListeners();
    }
  }

  void setFontSize(double size) {
    if (_fontSize != size) {
      _fontSize = size.clamp(minFontSize, maxFontSize);
      _settings.put('fontSize', _fontSize);
      notifyListeners();
    }
  }

  void setFontSizePreview(double size) {
    final clamped = size.clamp(minFontSize, maxFontSize);
    if (_fontSize != clamped) {
      _fontSize = clamped;
      notifyListeners();
    }
  }

  void saveFontSize() {
    _settings.put('fontSize', _fontSize);
  }

  void setFontWeight(FontWeight weight) {
    if (_fontWeight != weight) {
      _fontWeight = weight;
      _settings.put('fontWeight', weight.value + 100);
      notifyListeners();
    }
  }

  void setBookmarkColor(Color color) {
    if (_bookmarkColor != color) {
      _bookmarkColor = color;
      _settings.put('bookmarkColor', color.toARGB32());
      notifyListeners();
    }
  }

  String getFontWeightName(FontWeight weight) {
    switch (weight) {
      case FontWeight.w400:
        return 'Normal';
      case FontWeight.w500:
        return 'Medium';
      case FontWeight.w700:
        return 'Bold';
      default:
        return 'Normal';
    }
  }

  void resetToDefaults() {
    setFontFamily('Batangas');
    setFontSize(16.0);
    setFontWeight(FontWeight.normal);
    setBookmarkColor(kBookmarkBlue);
  }
}
