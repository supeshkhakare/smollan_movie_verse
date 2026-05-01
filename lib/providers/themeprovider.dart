import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smollan_movie_verse/core/utils/helper.dart';

class ThemeProvider with ChangeNotifier {
  static const String boxName = 'settings';
  static const String themeKey = 'currentTheme';

  CustomTheme _currentTheme = CustomTheme.black;

  ThemeProvider() {
    _loadTheme();
  }

  CustomTheme get currentTheme => _currentTheme;

  bool get isDark => _currentTheme == CustomTheme.dark || _currentTheme == CustomTheme.black;

  void toggleTheme() {
    if (_currentTheme == CustomTheme.light) {
      _currentTheme = CustomTheme.black;
    } else {
      _currentTheme = CustomTheme.light;
    }
    _saveTheme();
    notifyListeners();
  }

  void _loadTheme() {
    final box = Hive.box(boxName);
    final themeIndex = box.get(themeKey, defaultValue: CustomTheme.black.index);
    _currentTheme = CustomTheme.values[themeIndex];
    notifyListeners();
  }

  void _saveTheme() {
    final box = Hive.box(boxName);
    box.put(themeKey, _currentTheme.index);
  }

  ThemeData get themeData {
    if (_currentTheme == CustomTheme.light) {
      return ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      );
    } else {
      return ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _currentTheme == CustomTheme.black ? Colors.black : const Color(0xFF121212),
        appBarTheme: AppBarTheme(
          backgroundColor: _currentTheme == CustomTheme.black ? Colors.black : const Color(0xFF121212),
          elevation: 0,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
          surface: _currentTheme == CustomTheme.black ? Colors.black : const Color(0xFF121212),
        ),
      );
    }
  }
}
