import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';
import 'app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  Color _primaryColor = const Color(0xFF0D47A1); // اللون الافتراضي (أزرق داكن)
  
  Color get primaryColor => _primaryColor;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt('primary_color');
    if (colorValue != null) {
      _primaryColor = Color(colorValue);
      AppColors.primary = _primaryColor;
      notifyListeners();
    }
  }

  Future<void> updatePrimaryColor(Color newColor) async {
    _primaryColor = newColor;
    AppColors.primary = _primaryColor;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('primary_color', newColor.value);
    
    notifyListeners();
  }
}
