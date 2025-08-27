import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  ThemeData get themeData => _isDarkMode ? _darkTheme : _lightTheme;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  DecorationImage get backgroundImage => _isDarkMode
      ? const DecorationImage(
          image: AssetImage('assets/image/backgroundDark.jpg'),
          fit: BoxFit.cover,
        )
      : const DecorationImage(
          image: AssetImage('assets/image/background.jpg'),
          fit: BoxFit.cover,
        );

  // Light Theme
  static final ThemeData _lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF1976D2), // Blue
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFBBDEFB),
      onPrimaryContainer: Color(0xFF000000),
      secondary: Color(0xFF4CAF50), // Green
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFC8E6C9),
      onSecondaryContainer: Color(0xFF000000),
      tertiary: Color(0xFFFF9800), // Orange
      onTertiary: Color(0xFFFFFFFF),
      background: Color(0xFFFFFFFF), // White
      onBackground: Color(0xFF000000),
      surface: Color(0xFFF5F5F5), // Light gray
      onSurface: Color(0xFF000000),
      surfaceVariant: Color(0xFFE0E0E0),
      onSurfaceVariant: Color(0xFF424242),
      error: Color(0xFFD32F2F),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFCDD2),
      onErrorContainer: Color(0xFF000000),
      outline: Color(0xFFB0BEC5),
      outlineVariant: Color(0xFFCFD8DC),
      shadow: Color(0xFF000000),
    ),
    scaffoldBackgroundColor: Color(0xFFFFFFFF),
    cardColor: Color(0xFFF5F5F5),
    // FIXED: CardTheme without const keyword
    // cardTheme: CardTheme(
    //   color: Color(0xFFF5F5F5),
    //   surfaceTintColor: Colors.transparent,
    //   elevation: 2,
    //   margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    // ),
    textTheme: _getTextTheme(_lightColorScheme),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightColorScheme.primary,
        foregroundColor: _lightColorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _lightColorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _lightColorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _lightColorScheme.primary, width: 2),
      ),
      fillColor: _lightColorScheme.surfaceVariant,
      filled: true,
    ),
  );

  // Dark Theme
  static final ThemeData _darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF42A5F5), // Lighter blue
      onPrimary: Color(0xFF000000),
      primaryContainer: Color(0xFF1976D2),
      onPrimaryContainer: Color(0xFFFFFFFF),
      secondary: Color(0xFF66BB6A), // Lighter green
      onSecondary: Color(0xFF000000),
      secondaryContainer: Color(0xFF388E3C),
      onSecondaryContainer: Color(0xFFFFFFFF),
      tertiary: Color(0xFFFFB300), // Lighter orange
      onTertiary: Color(0xFF000000),
      background: Color.fromARGB(255, 206, 238, 238), // Lighter dark gray (was darker, e.g., 0xFF121212)
      onBackground: Color(0xFFE0E0E0),
      surface: Color.fromARGB(255, 72, 86, 167), // Lighter dark surface
      onSurface: Color(0xFFE0E0E0),
      surfaceVariant: Color(0xFF455A64),
      onSurfaceVariant: Color(0xFFB0BEC5),
      error: Color(0xFFEF5350),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFB71C1C),
      onErrorContainer: Color(0xFFFFFFFF),
      outline: Color(0xFF78909C),
      outlineVariant: Color(0xFF546E7A),
      shadow: Color(0xFF000000),
    ),
    scaffoldBackgroundColor: Color(0xFF1C2526),
    cardColor: Color(0xFF2E3B3E),
    // FIXED: CardTheme without const keyword
    // cardTheme: CardTheme(
    //   color: Color(0xFF2E3B3E),
    //   surfaceTintColor: Colors.transparent,
    //   elevation: 2,
    //   margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    // ),
    textTheme: _getTextTheme(_darkColorScheme),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkColorScheme.primary,
        foregroundColor: _darkColorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _darkColorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _darkColorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _darkColorScheme.primary, width: 2),
      ),
      fillColor: _darkColorScheme.surfaceContainerHighest,
      filled: true,
    ),
  );

  // Helper ColorScheme references for the text theme
  static const ColorScheme _lightColorScheme = ColorScheme.light(
    primary: Color(0xFF1976D2),
    onPrimary: Color(0xFFFFFFFF),
    onBackground: Color(0xFF000000),
    onSurface: Color(0xFF000000),
    onSurfaceVariant: Color(0xFF424242),
    outlineVariant: Color(0xFFCFD8DC),
    surfaceVariant: Color(0xFFE0E0E0),
  );

  static const ColorScheme _darkColorScheme = ColorScheme.dark(
    primary: Color(0xFF42A5F5),
    onPrimary: Color(0xFF000000),
    onBackground: Color(0xFFE0E0E0),
    onSurface: Color(0xFFE0E0E0),
    onSurfaceVariant: Color(0xFFB0BEC5),
    outlineVariant: Color(0xFF546E7A),
    surfaceVariant: Color(0xFF455A64),
  );

  // Dynamic TextTheme method that uses the ColorScheme
  static TextTheme _getTextTheme(ColorScheme colorScheme) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: colorScheme.onBackground,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: colorScheme.onBackground,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: colorScheme.primary,
      ),
      headlineLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: colorScheme.onBackground,
      ),
      headlineMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: colorScheme.onBackground,
      ),
      headlineSmall: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: colorScheme.onBackground,
      ),
      titleLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: colorScheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: colorScheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: colorScheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: colorScheme.onPrimary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: colorScheme.onPrimary,
      ),
      labelSmall: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: colorScheme.onPrimary,
      ),
    );
  }
}