import 'package:flutter/material.dart';

class AppTheme {
  // Theme Colors
  static const Color primaryColor = Color(0xFF5B6BFF);
  static const Color secondaryColor = Color(0xFF6C7DFF);
  static const Color accentColor = Color(0xFFFF6B6B);

  // Light Theme
  static const Color lightBackgroundColor = Color(0xFFFAFBFF);
  static const Color lightCardColor = Colors.white;
  static const Color lightTextColor = Color(0xFF1A1A2E);
  static const Color lightTextSecondaryColor = Color(0xFF6B7280);
  static const Color lightDividerColor = Color(0xFFE5E7EB);

  static const List<Color> habitColors = [
    Color(0xFF5B6BFF), // Blue
    Color(0xFFFF6B6B), // Red
    Color(0xFF4ECDC4), // Teal
    Color(0xFFFFD93D), // Yellow
    Color(0xFF6BCB77), // Green
    Color(0xFF9D84B7), // Purple
    Color(0xFFFF8C42), // Orange
    Color(0xFF2E86AB), // Dark Blue
  ];

  static const List<String> habitIcons = [
    'fitness', // Fitness Center
    'book', // Books
    'running', // Running
    'smile', // Smile
    'apple', // Apple
    'cup', // Local Drink
    'moon', // Nights Stay
    'game', // Sports Esports
    'edit', // Edit
    'music', // Music Note
    'leaf', // Eco
    'brush', // Brush
  ];

  static ThemeData getTheme(String themeMode) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: lightBackgroundColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackgroundColor,
        foregroundColor: lightTextColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: lightTextColor,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: lightCardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: lightDividerColor, width: 1),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: lightTextColor,
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
        displayMedium: TextStyle(
          color: lightTextColor,
          fontSize: 28,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: lightTextColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: lightTextColor,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: lightTextColor,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: TextStyle(
          color: lightTextSecondaryColor,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        error: accentColor,
        surface: lightCardColor,
      ),
    );
  }

  // Getters for backward compatibility
  static Color get backgroundColor => lightBackgroundColor;
  static Color get cardColor => lightCardColor;
  static Color get textColor => lightTextColor;
  static Color get textSecondaryColor => lightTextSecondaryColor;
  static Color get dividerColor => lightDividerColor;
}
