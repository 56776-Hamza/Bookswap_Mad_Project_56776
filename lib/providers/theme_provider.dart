import 'package:flutter/material.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// ThemeProvider: Manages app-wide Light / Dark Mode theme switching
/// Fully integrated with DatabaseService for local preference storage.
/// ---------------------------------------------------------------------------
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeProvider() {
    _loadThemeFromDatabase();
  }

  /// Loads saved theme mode preference from DatabaseService
  Future<void> _loadThemeFromDatabase() async {
    final db = await DatabaseService.instance;
    final isDark = await db.getThemeMode();
    if (isDark != null) {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    }
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Toggles theme mode based on switch value & persists to DatabaseService
  Future<void> toggleTheme(bool isOn) async {
    _themeMode = isOn ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final db = await DatabaseService.instance;
    await db.saveThemeMode(isOn);
  }

  /// Directly sets theme mode & persists
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final db = await DatabaseService.instance;
    await db.saveThemeMode(mode == ThemeMode.dark);
  }
}
