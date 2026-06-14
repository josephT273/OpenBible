import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/theme/colors.dart';

class FontSettingsProvider extends ChangeNotifier {
  late Box settings;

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

  FontSettingsProvider() {
    initialize();
  }

  Future<void> initialize() async {
    settings = await Hive.openBox('settings');
    _loadSettings();
  }

  void _loadSettings() {
    _fontFamily = settings.get('fontFamily', defaultValue: 'Batangas');
    _fontSize = settings.get('fontSize', defaultValue: 16.0).toDouble();
    final weightValue = settings.get('fontWeight', defaultValue: 400);
    _fontWeight = FontWeight.values.firstWhere(
      (w) => w.value == weightValue - 100,
      orElse: () => FontWeight.normal,
    );
    final colorValue = settings.get(
      'bookmarkColor',
      defaultValue: kBookmarkBlue.toARGB32(),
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
      settings.put('fontFamily', family);
      notifyListeners();
    }
  }

  void setFontSize(double size) {
    if (_fontSize != size) {
      _fontSize = size.clamp(minFontSize, maxFontSize);
      settings.put('fontSize', _fontSize);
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
    settings.put('fontSize', _fontSize);
  }

  void setFontWeight(FontWeight weight) {
    if (_fontWeight != weight) {
      _fontWeight = weight;
      settings.put('fontWeight', weight.value + 100);
      notifyListeners();
    }
  }

  void setBookmarkColor(Color color) {
    if (_bookmarkColor != color) {
      _bookmarkColor = color;
      settings.put('bookmarkColor', color.toARGB32());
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
