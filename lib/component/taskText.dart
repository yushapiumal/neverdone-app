// import 'package:flutter/material.dart';
// // We don't import the old AppColors anymore!

// class ThemedTextStyles {

//   // Display Text
//   static TextStyle displayLarge(BuildContext context) => TextStyle(
//     fontSize: 32,
//     fontWeight: FontWeight.bold,
//     color: Theme.of(context).colorScheme.onBackground,
//   );

//   static TextStyle displayMedium(BuildContext context) => TextStyle(
//     fontSize: 28,
//     fontWeight: FontWeight.bold,
//     color: Theme.of(context).colorScheme.onBackground,
//   );

//   static TextStyle displaySmall(BuildContext context) => TextStyle(
//     fontSize: 24,
//     fontWeight: FontWeight.bold,
//     color: Theme.of(context).colorScheme.primary, // Use primary color
//   );

//   // Headline Text
//   static TextStyle headlineLarge(BuildContext context) => TextStyle(
//     fontSize: 20,
//     fontWeight: FontWeight.bold,
//     color: Theme.of(context).colorScheme.onBackground,
//   );

//   static TextStyle headlineMedium(BuildContext context) => TextStyle(
//     fontSize: 18,
//     fontWeight: FontWeight.bold,
//     color: Theme.of(context).colorScheme.onBackground,
//   );
  
//   // ... Continue this pattern for ALL your old TextStyles, replacing AppColors.textPrimary with Theme.of(context).colorScheme.onSurface/onBackground

//   // Title Text
//   static TextStyle titleLarge(BuildContext context) => TextStyle(
//     fontSize: 16,
//     fontWeight: FontWeight.w500,
//     color: Theme.of(context).colorScheme.onSurface,
//   );

//   // Body Text
//   static TextStyle bodyLarge(BuildContext context) => TextStyle(
//     fontSize: 16,
//     fontWeight: FontWeight.normal,
//     color: Theme.of(context).colorScheme.onSurface,
//   );

//   static TextStyle bodySmall(BuildContext context) => TextStyle(
//     fontSize: 12,
//     fontWeight: FontWeight.normal,
//     color: Theme.of(context).colorScheme.onSurfaceVariant, // Similar to textSecondary
//   );

//   // Label Text - Used for text on TOP of colored surfaces (like buttons)
//   static TextStyle labelLarge(BuildContext context) => TextStyle(
//     fontSize: 14,
//     fontWeight: FontWeight.w500,
//     color: Theme.of(context).colorScheme.onPrimary, // This is crucial
//   );

//   // Special Text Styles
//   static TextStyle cardTitle(BuildContext context) => headlineMedium(context).copyWith(
//       color: Theme.of(context).colorScheme.primary);

//   static TextStyle cardValue(BuildContext context) => displaySmall(context).copyWith(
//       color: Theme.of(context).colorScheme.primary);

//   static TextStyle cardLabel(BuildContext context) => bodySmall(context).copyWith(
//       color: Theme.of(context).colorScheme.onSurfaceVariant);

//   static TextStyle statusActive(BuildContext context) => bodyMedium(context).copyWith(
//       color: Theme.of(context).colorScheme.primary); // Or use a success color if defined in scheme

//   static TextStyle statusInactive(BuildContext context) => bodyMedium(context).copyWith(
//       color: Theme.of(context).colorScheme.error);
// }