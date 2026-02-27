import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors (woow Yellow) - محسّن
  static const Color primary = Color(0xFFFFC107);
  static const Color primaryDark = Color(0xFFE5B000);
  static const Color primaryLight = Color(0xFFFFF8E1);
  
  // Secondary
  static const Color secondary = Color(0xFF000000);
  
  // Accent Colors
  static const Color accent = Color(0xFF2196F3);
  static const Color accentDark = Color(0xFF1976D2);
  
  // Background
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF8F8F8);
  
  // Text - Light Mode
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textTertiary = Color(0xFF999999);
  
  // Text - Dark Mode
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFE0E0E0);
  static const Color textTertiaryDark = Color(0xFFB0B0B0);
  
  // Status
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFB8C00);
  
  // Borders & Dividers
  static const Color divider = Color(0xFFE8E8E8);
  static const Color border = Color(0xFFDEDEDE);
  
  // Borders & Dividers - Dark Mode
  static const Color dividerDark = Color(0xFF404040);
  static const Color borderDark = Color(0xFF505050);
  
  // Helper method to get text color based on brightness
  static Color getTextPrimaryColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? textPrimaryDark : textPrimary;
  }
  
  static Color getTextSecondaryColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? textSecondaryDark : textSecondary;
  }
  
  static Color getTextTertiaryColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? textTertiaryDark : textTertiary;
  }
  
  static Color getDividerColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? dividerDark : divider;
  }
  
  static Color getBorderColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? borderDark : border;
  }
}