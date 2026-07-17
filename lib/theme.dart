import 'package:flutter/material.dart';

class RanchTheme {
  // ------------------------------------------------------------
  // DYNAMIC PRIMARY COLOR (updated by main.dart)
  // ------------------------------------------------------------
  static Color dynamicPrimary = saddleBrown;

  // ------------------------------------------------------------
  // COLOR PALETTE (Black + Saddle Brown)
  // ------------------------------------------------------------
  static const Color background = Color(0xFF0F0F0F);        // deep charcoal
  static const Color surface = Color(0xFF1C1C1C);           // dark slate
  static const Color saddleBrown = Color(0xFF8B4513);       // primary accent
  static const Color saddleBrownLight = Color(0xFFA05A2C);  // lighter accent
  static const Color saddleBrownDark = Color(0xFF6A3A0F);   // darker accent

  static const Color textPrimary = Color(0xFFF2F2F2);       // warm white
  static const Color textSecondary = Color(0xFFC9C9C9);     // soft white

  static const Color borderColor = Color(0xFF5A3A1A);       // subtle saddle border

  // ------------------------------------------------------------
  // GLOBAL THEME DATA (now dynamic)
  // ------------------------------------------------------------
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      scaffoldBackgroundColor: background,
      canvasColor: background,

       dialogTheme: DialogThemeData(
  backgroundColor: RanchTheme.surface,
),
      colorScheme: ColorScheme.dark(
        primary: dynamicPrimary,          // ← dynamic
        secondary: saddleBrownLight,
        surface: surface,
        onPrimary: textPrimary,
        onSecondary: textPrimary,
        onSurface: textPrimary,
      ),

      // ------------------------------------------------------------
      // APP BAR
      // ------------------------------------------------------------
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),

      // ------------------------------------------------------------
      // TEXT
      // ------------------------------------------------------------
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textSecondary,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: saddleBrownLight,
        ),
      ),

      // ------------------------------------------------------------
      // INPUT FIELDS
      // ------------------------------------------------------------
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: const TextStyle(color: saddleBrownLight),
        hintStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: saddleBrownLight, width: 1.4),
        ),
      ),

      // ------------------------------------------------------------
      // BUTTONS
      // ------------------------------------------------------------
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: dynamicPrimary,   // ← dynamic
          foregroundColor: textPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),

      // ------------------------------------------------------------
      // TABS
      // ------------------------------------------------------------
   tabBarTheme: TabBarThemeData(
  labelColor: RanchTheme.textPrimary,
  unselectedLabelColor: RanchTheme.textSecondary,
  indicator: UnderlineTabIndicator(
    borderSide: BorderSide(color: RanchTheme.saddleBrownLight
, width: 2),
  ),
),

      // ------------------------------------------------------------
      // LIST TILES
      // ------------------------------------------------------------
      listTileTheme: ListTileThemeData(
        tileColor: surface,
        iconColor: saddleBrownLight,
        textColor: textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderColor),
        ),
      ),
    );
  }
}