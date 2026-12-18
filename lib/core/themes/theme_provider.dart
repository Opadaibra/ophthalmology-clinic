import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';
import '../constants/app_config.dart';

class ThemeProvider extends ChangeNotifier {
  Color _primaryColor = AppConfig.isGynecology
      ? const Color(0xFFC45C78)
      : AppConfig.isOrthopedic
          ? const Color(0xFF1A5276)
          : const Color(0xFF0C3A36);
  
  Color get primaryColor => _primaryColor;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    if (AppConfig.isGynecology) {
      AppColors.applyGynecologyPalette();
      _primaryColor = AppColors.primary;
      notifyListeners();
      return;
    }
    if (!AppConfig.isOrthopedic) {
      AppColors.applyEyePalette();
      _primaryColor = AppColors.primary;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('primary_color');
      notifyListeners();
      return;
    }
    AppColors.applyOrthopedicPalette();
    _primaryColor = AppColors.primary;
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt('primary_color');
    const eyeBrand = {0xFF0C3A36, 0xFF072421, 0xFF1A5C56};
    if (colorValue != null && eyeBrand.contains(colorValue)) {
      await prefs.remove('primary_color');
    } else if (colorValue != null) {
      _primaryColor = Color(colorValue);
      AppColors.primary = _primaryColor;
    }
    notifyListeners();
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
