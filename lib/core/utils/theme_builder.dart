import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smollan_movie_verse/core/utils/helper.dart';

class ThemeBuilder extends StatefulWidget {
  final Widget Function(
    BuildContext context,
    Brightness brightness,
    Color uiColor,
    Color textColor,
  ) builder;

  const ThemeBuilder({super.key, required this.builder});

  @override
  ThemeBuilderState createState() => ThemeBuilderState();

  static ThemeBuilderState of(BuildContext context) {
    return context.findAncestorStateOfType<ThemeBuilderState>()!;
  }
}

class ThemeBuilderState extends State<ThemeBuilder> {
  CustomTheme _currentTheme = CustomTheme.light;
  Brightness brightness = Brightness.light;
  Color uiColor = const Color.fromRGBO(238, 238, 238, 1);
  Color textColor = Colors.black;

 
  // Light = 0
  // Dark = 1
  // Black = 2

  Future<CustomTheme> _getThemeFromSharePref() async {
    final prefs = await SharedPreferences.getInstance();
    final themeNo = prefs.getInt(baseTheme);
    if (themeNo == null || themeNo == 0) {
      return CustomTheme.light;
    }
    if (themeNo == 1) {
      return CustomTheme.dark;
    } else {
      return CustomTheme.black;
    }
  }

  @override
  void initState() {
    super.initState();
   
    _getThemeFromSharePref().then((theme) {
      if (mounted && _currentTheme != theme) {
        setState(() {
          _currentTheme = theme;
          _setThemeColors(_currentTheme);
        });
      }
    });
  }



  void _setThemeColors(CustomTheme theme) {
    switch (theme) {
      case CustomTheme.light:
        brightness = Brightness.light;
      
        uiColor = const Color.fromRGBO(238, 238, 238, 1);
        textColor = Colors.black;
        _currentTheme = CustomTheme.light;
        break;
      case CustomTheme.dark:
        brightness = Brightness.dark;
        uiColor = const Color.fromRGBO(33, 33, 33, 1);
        textColor = Colors.white;
        _currentTheme = CustomTheme.dark;
        break;
      case CustomTheme.black:
        brightness = Brightness.dark;
        uiColor = Colors.black;
        textColor = Colors.white;
        _currentTheme = CustomTheme.black;
        break;
    }
  }

  bool isLightTheme() {
    return _currentTheme == CustomTheme.light;
  }

  bool isDarkTheme() {
    return _currentTheme == CustomTheme.dark;
  }

  bool isBlackTheme() {
    return _currentTheme == CustomTheme.black;
  }

  void changeTheme(CustomTheme selectedTheme) {
    setState(() {
      _setThemeColors(selectedTheme);
    });
  }

  CustomTheme getCurrentTheme() {
    return _currentTheme;
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, brightness, uiColor, textColor);
  }
}
