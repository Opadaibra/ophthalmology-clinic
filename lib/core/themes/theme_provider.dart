import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';
import '../constants/app_config.dart';
import 'app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  Color _primaryColor = AppConfig.isOrthopedic
      ? const Color(0xFF0D47A1)
      : const Color(0xFF0C3A36);
  
  Color get primaryColor => _primaryColor;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    if (!AppConfig.isOrthopedic) {
      AppColors.applyEyePalette();
      _primaryColor = AppColors.primary;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('primary_color');
      notifyListeners();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt('primary_color');
    if (colorValue != null) {
      _primaryColor = Color(colorValue);
      AppColors.primary = _primaryColor;
      notifyListeners();
    }
  }

  Future<void> updatePrimaryColor(Color newColor) async {
    if (!AppConfig.isOrthopedic) return;
    _primaryColor = newColor;
    AppColors.primary = _primaryColor;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('primary_color', newColor.value);
    
    notifyListeners();
  }
}
