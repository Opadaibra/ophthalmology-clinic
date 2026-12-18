import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // الألوان الأساسية
  static Color primary = const Color(0xFF1A5276);
  static Color primaryLight = const Color(0xFF2E86C1);
  static Color primaryVeryLight = const Color(0xFFD4E6F1);
  static Color primaryDark = const Color(0xFF154360);

  // خلفية التطبيق
  static Color background = const Color(0xFFF4F6F7);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static Color sidebarBackground = const Color(0xFF1A2B3C);
  static const Color gold = Color(0xFFC6A35A);
  static const Color goldLight = Color(0xFFE7D3A1);

  // ألوان النص
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF5D6D7E);
  static const Color textLight = Color(0xFF95A5A6);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ألوان الحالة
  static const Color success = Color(0xFF27AE60);
  static const Color successLight = Color(0xFFD5F5E3);
  static const Color warning = Color(0xFFF39C12);
  static const Color warningLight = Color(0xFFFEF9E7);
  static const Color danger = Color(0xFFE74C3C);
  static const Color dangerLight = Color(0xFFFDEDEC);
  static const Color info = Color(0xFF2980B9);
  static const Color infoLight = Color(0xFFD6EAF8);

  // ألوان ضغط العين (IOP)
  static const Color iopNormal = Color(0xFF27AE60);   // 10-20 طبيعي
  static const Color iopWarning = Color(0xFFF39C12);  // 21-24 مرتفع
  static const Color iopDanger = Color(0xFFE74C3C);   // 25+ خطير

  // ألوان الحدود والفواصل
  static const Color border = Color(0xFFD5D8DC);
  static const Color borderLight = Color(0xFFEBECED);
  static const Color divider = Color(0xFFECEFF1);

  // ألوان إضافية
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);
  static const Color selectedButton = Color(0xFF2E86C1);
  static const Color unselectedButton = Color(0xFFEBEEF5);
  static const Color unselectedButtonText = Color(0xFF5D6D7E);

  // ألوان العيون
  static Color odColor = const Color(0xFF1A5276);
  static Color osColor = const Color(0xFF1A8754);

  static void applyGynecologyPalette() {
    primary = const Color(0xFFC45C78);
    primaryLight = const Color(0xFFE7A0B4);
    primaryVeryLight = const Color(0xFFF8E8EE);
    primaryDark = const Color(0xFF8A3A52);
    background = const Color(0xFFFBF6F4);
    sidebarBackground = const Color(0xFF8A3A52);
    odColor = const Color(0xFFC45C78);
    osColor = const Color(0xFF8A3A52);
  }

  static void applyOrthopedicPalette() {
    primary = const Color(0xFF1A5276);
    primaryLight = const Color(0xFF2E86C1);
    primaryVeryLight = const Color(0xFFD4E6F1);
    primaryDark = const Color(0xFF154360);
    background = const Color(0xFFF4F6F7);
    sidebarBackground = const Color(0xFF1A2B3C);
    odColor = const Color(0xFF1A5276);
    osColor = const Color(0xFF1A8754);
  }

  static void applyEyePalette() {
    primary = const Color(0xFF0C3A36);
    primaryLight = const Color(0xFF1A5C56);
    primaryVeryLight = const Color(0xFFE6F2F0);
    primaryDark = const Color(0xFF072421);
    background = const Color(0xFFF7F4EE);
    sidebarBackground = const Color(0xFF0C3A36);
    odColor = const Color(0xFF8A6A32);
    osColor = const Color(0xFF1F6F68);
  }
}
