import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  // This returns the correct theme based on the toggle
  ThemeData get currentTheme => _isDarkMode ? _darkTheme : _lightTheme;

  void toggleTheme(bool value) {
    _isDarkMode = value;
    notifyListeners(); // This tells the app to rebuild with the new colors
  }

  // Define your Light Theme
  static final _lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF1B5E20),
    scaffoldBackgroundColor: const Color(0xFFF8FBF9),
    colorScheme: const ColorScheme.light(primary: Color(0xFF1B5E20)),
  );

  // Define your Dark Theme (Black)
  static final _darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: Colors.green,
    scaffoldBackgroundColor: Colors.black, // Makes the background pure black
    colorScheme: const ColorScheme.dark(
      primary: Colors.green,
      surface: Color(0xFF121212), // Dark grey for cards
    ),
  );
}