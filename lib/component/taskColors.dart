import 'package:flutter/material.dart';

class AppColors {
  // ========== CORE BRAND COLORS (Theme-Independent) ==========
  // These are your core brand identities. They are used to generate the themes.
  static const Color _brandPrimary = Color(0xFF2A9D8F); // Modern Teal
  static const Color _brandSecondary = Color(0xFFF4A261); // Warm Coral
  static const Color _brandError = Color(0xFFF44336); // Vibrant Red

  // ========== LIGHT THEME ==========
  static const Color lightPrimary = _brandPrimary;
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFB6E6DF); // Lighter teal
  static const Color lightOnPrimaryContainer = Color(0xFF00201C);

  static const Color lightSecondary = _brandSecondary;
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFFFDCC8); // Light peach
  static const Color lightOnSecondaryContainer = Color(0xFF2C1608);

  static const Color lightTertiary = Color(0xFF3D8CA9); // A complementary blue
  static const Color lightOnTertiary = Color(0xFFFFFFFF);

  static const Color lightBackground = Color(0xFFF8F9FA); // Very light gray
  static const Color lightOnBackground = Color(0xFF1A1C1E); // Near black
  static const Color lightSurface = Color(0xFFFFFFFF); // White
  static const Color lightOnSurface = Color(0xFF1A1C1E); // Near black
  static const Color lightSurfaceVariant = Color(0xFFDAE5E3); // Light gray-teal
  static const Color lightOnSurfaceVariant = Color(0xFF3F4947);

  static const Color lightError = _brandError;
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF410002);

  static const Color lightOutline = Color(0xFF6F7978); // Medium gray
  static const Color lightOutlineVariant = Color(0xFFBEC9C7); // Light gray
  static const Color lightShadow = Color(0x26000000); // Black with 15% opacity

  // ========== DARK THEME ==========
  static const Color darkPrimary = Color(0xFF5DD3C4); // Bright, luminous teal
  static const Color darkOnPrimary = Color(0xFF003732);
  static const Color darkPrimaryContainer = Color(0xFF005048); // Deep teal
  static const Color darkOnPrimaryContainer = Color(0xFFB6E6DF);

  static const Color darkSecondary = Color(0xFFFFB68A); // Bright coral
  static const Color darkOnSecondary = Color(0xFF48290D);
  static const Color darkSecondaryContainer = Color(0xFF633F21);
  static const Color darkOnSecondaryContainer = Color(0xFFFFDCC8);

  static const Color darkTertiary = Color(0xFF8FCDEB); // Light blue
  static const Color darkOnTertiary = Color(0xFF003545);

  static const Color darkBackground = Color(0xFF111313); // Very dark gray
  static const Color darkOnBackground = Color(0xFFE0E3E2); // Light gray
  static const Color darkSurface = Color(0xFF191C1C); // Dark gray
  static const Color darkOnSurface = Color(0xFFE0E3E2); // Light gray
  static const Color darkSurfaceVariant = Color(0xFF3F4947); // Dark gray-teal
  static const Color darkOnSurfaceVariant = Color(0xFFBEC9C7);

  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  static const Color darkOutline = Color(0xFF889392); // Medium gray-teal
  static const Color darkOutlineVariant = Color(0xFF3F4947); // Dark gray-teal
  static const Color darkShadow = Color(0x00000000); // Often no shadow or a very dark one in dark mode


  static const Color success = Color(0xFF66BB6A); // Softer, more modern green
  static const Color warning = Color(0xFFFFA726); // Softer, more modern orange
  static const Color info = Color(0xFF29B6F6); // Softer, more modern blue

  // ========== CONVENIENCE GETTERS (for simple widgets) ==========
  // Use these if you don't want to use the full Theme.of(context).colorScheme
  static Color get buttonBackground => lightPrimary; // For simple use cases
  static Color get buttonText => lightOnPrimary;
}