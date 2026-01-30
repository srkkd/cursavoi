import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  Locale _locale = const Locale('kk'); // Default Kazakh
  bool _isDarkMode = false;
  late final SharedPreferences _prefs;

  Locale get locale => _locale;
  bool get isDarkMode => _isDarkMode;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();
    final langCode = _prefs.getString('language_code') ?? 'kk';
    _locale = Locale(langCode);
    _isDarkMode = _prefs.getBool('is_dark_mode') ?? false; 
    _isGridView = _prefs.getBool('is_grid_view') ?? false;
    _textScale = _prefs.getDouble('text_scale') ?? 1.0;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    await _prefs.setString('language_code', locale.languageCode);
  }

  Future<void> toggleTheme(bool isDark) async {
    _isDarkMode = isDark;
    notifyListeners();
    await _prefs.setBool('is_dark_mode', isDark);
  }

  bool _isGridView = false;
  bool get isGridView => _isGridView;

  Future<void> toggleGridView(bool isGrid) async {
    _isGridView = isGrid;
    notifyListeners();
    await _prefs.setBool('is_grid_view', isGrid);
  }

  double _textScale = 1.0;
  double get textScale => _textScale;

  Future<void> setTextScale(double scale) async {
    _textScale = scale;
    notifyListeners();
    await _prefs.setDouble('text_scale', scale);
  }
}
