import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FontSettingsProvider extends ChangeNotifier {
  late Box settings;
  
  // Font settings with defaults
  String _fontFamily = 'Roboto';
  double _fontSize = 16.0;
  FontWeight _fontWeight = FontWeight.normal;
  Color _bookmarkColor = Colors.blue;

  // Available font families
  static const List<String> availableFontFamilies = [
    'Roboto',
    'Arial',
    'Times New Roman',
    'Georgia',
    'Verdana',
    'Helvetica',
    'Courier New',
    'Monaco',
    'Trebuchet MS',
    'Comic Sans MS',
  ];

  static const List<Color> availableBookmarkColors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
  ];
  
  // Available font weights
  static const List<FontWeight> availableFontWeights = [
    FontWeight.w100,
    FontWeight.w200,
    FontWeight.w300,
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
    FontWeight.w800,
    FontWeight.w900,
  ];
  
  // Font size range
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
    _fontFamily = settings.get('fontFamily', defaultValue: 'Roboto');
    _fontSize = settings.get('fontSize', defaultValue: 16.0).toDouble();
    final weightValue = settings.get('fontWeight', defaultValue: 400);
    _fontWeight = FontWeight.values.firstWhere(
      (w) => w.index == (weightValue - 100) ~/ 100,
      orElse: () => FontWeight.normal,
    );
    final colorValue = settings.get('bookmarkColor', defaultValue: Colors.blue.value);
    _bookmarkColor = Color(colorValue);
    notifyListeners();
  }
  
  // Getters
  String get fontFamily => _fontFamily;
  double get fontSize => _fontSize;
  FontWeight get fontWeight => _fontWeight;
  Color get bookmarkColor => _bookmarkColor;
  
  // Setters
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
  
  void setFontWeight(FontWeight weight) {
    if (_fontWeight != weight) {
      _fontWeight = weight;
      settings.put('fontWeight', weight.index * 100 + 100);
      notifyListeners();
    }
  }

  void setBookmarkColor(Color color) {
    if (_bookmarkColor != color) {
      _bookmarkColor = color;
      settings.put('bookmarkColor', color.value);
      notifyListeners();
    }
  }
  
  // Helper methods
  String getFontWeightName(FontWeight weight) {
    switch (weight) {
      case FontWeight.w100:
        return 'Thin';
      case FontWeight.w200:
        return 'Extra Light';
      case FontWeight.w300:
        return 'Light';
      case FontWeight.w400:
        return 'Normal';
      case FontWeight.w500:
        return 'Medium';
      case FontWeight.w600:
        return 'Semi Bold';
      case FontWeight.w700:
        return 'Bold';
      case FontWeight.w800:
        return 'Extra Bold';
      case FontWeight.w900:
        return 'Black';
      default:
        return 'Normal';
    }
  }
  
  // Reset to defaults
  void resetToDefaults() {
    setFontFamily('Roboto');
    setFontSize(16.0);
    setFontWeight(FontWeight.normal);
    setBookmarkColor(Colors.blue);
  }
}
