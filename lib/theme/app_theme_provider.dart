import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Theme Types ─────────────────────────────────────────────────────────────
// Add new theme names here
enum AppThemeType { dark, light, midnight, sunset, analog }

// ─── Theme Provider ──────────────────────────────────────────────────────────
class AppThemeProvider extends ChangeNotifier {
  AppThemeType _currentTheme = AppThemeType.analog;

  AppThemeType get currentTheme => _currentTheme;

  void setTheme(AppThemeType theme) {
    _currentTheme = theme;
    notifyListeners();
  }
}

// ─── Theme Colors ────────────────────────────────────────────────────────────
class ThemeColors {
  final Color primary;
  final Color primaryContainer;
  final Color onPrimary;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color secondaryContainer;
  final Color onSecondary;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color tertiaryContainer;
  final Color onTertiary;
  final Color onTertiaryContainer;
  final Color surface;
  final Color surfaceBright;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color surfaceContainerLow;
  final Color surfaceContainerLowest;
  final Color surfaceDim;
  final Color surfaceVariant;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color onBackground;
  final Color outline;
  final Color outlineVariant;
  final Color error;
  final Color errorContainer;
  final Color onError;
  final Color onErrorContainer;
  final Color inverseSurface;
  final Color inverseOnSurface;
  final Color inversePrimary;
  final Color background;
  final Brightness brightness;

  const ThemeColors({
    required this.primary,
    required this.primaryContainer,
    required this.onPrimary,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.onSecondary,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.tertiaryContainer,
    required this.onTertiary,
    required this.onTertiaryContainer,
    required this.surface,
    required this.surfaceBright,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.surfaceContainerLow,
    required this.surfaceContainerLowest,
    required this.surfaceDim,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.onBackground,
    required this.outline,
    required this.outlineVariant,
    required this.error,
    required this.errorContainer,
    required this.onError,
    required this.onErrorContainer,
    required this.inverseSurface,
    required this.inverseOnSurface,
    required this.inversePrimary,
    required this.background,
    required this.brightness,
  });
}

// ─── Theme Definitions ───────────────────────────────────────────────────────
// To add a new theme:
// 1. Add its name to AppThemeType enum above
// 2. Add a case in getColors() below
// 3. Add a static const ThemeColors definition at the bottom
class HifiThemeData {
  static ThemeColors getColors(AppThemeType type) {
    switch (type) {
      case AppThemeType.dark:
        return _darkTheme;
      case AppThemeType.light:
        return _lightTheme;
      case AppThemeType.midnight:
        return _midnightTheme;
      case AppThemeType.sunset:
        return _sunsetTheme;
      case AppThemeType.analog:
        return _analogTheme;
    }
  }

  static ThemeData getTheme(AppThemeType type) {
    return _buildTheme(getColors(type));
  }

  // ─── Theme Builder (shared by all themes) ────────────────────────────────
  static ThemeData _buildTheme(ThemeColors c) {
    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      colorScheme: ColorScheme(
        brightness: c.brightness,
        primary: c.primary,
        onPrimary: c.onPrimary,
        primaryContainer: c.primaryContainer,
        onPrimaryContainer: c.onPrimaryContainer,
        secondary: c.secondary,
        onSecondary: c.onSecondary,
        secondaryContainer: c.secondaryContainer,
        onSecondaryContainer: c.onSecondaryContainer,
        tertiary: c.tertiary,
        onTertiary: c.onTertiary,
        tertiaryContainer: c.tertiaryContainer,
        onTertiaryContainer: c.onTertiaryContainer,
        error: c.error,
        onError: c.onError,
        errorContainer: c.errorContainer,
        onErrorContainer: c.onErrorContainer,
        surface: c.surface,
        onSurface: c.onSurface,
        onSurfaceVariant: c.onSurfaceVariant,
        outline: c.outline,
        outlineVariant: c.outlineVariant,
        surfaceContainerHighest: c.surfaceContainerHighest,
        surfaceContainerHigh: c.surfaceContainerHigh,
        surfaceContainer: c.surfaceContainer,
        surfaceContainerLow: c.surfaceContainerLow,
        surfaceContainerLowest: c.surfaceContainerLowest,
        surfaceBright: c.surfaceBright,
        inverseSurface: c.inverseSurface,
        inversePrimary: c.inversePrimary,
        shadow: Colors.black,
      ),
      scaffoldBackgroundColor: c.surface,
      textTheme: _textTheme(c),
      iconTheme: IconThemeData(color: c.onSurface),
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: c.surfaceContainerHigh,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        hintStyle: GoogleFonts.inter(
          color: c.outlineVariant.withAlpha(128),
          fontSize: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primaryContainer,
          foregroundColor: c.onPrimaryContainer,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  static TextTheme _textTheme(ThemeColors c) {
    return TextTheme(
      displayLarge: GoogleFonts.spaceGrotesk(
        fontSize: 57,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        fontSize: 45,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ),
      displaySmall: GoogleFonts.spaceGrotesk(
        fontSize: 36,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ),
      headlineLarge: GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 28,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ),
      headlineSmall: GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w500,
        color: c.onSurface,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: c.onSurface,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: c.onSurface,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: c.onSurfaceVariant,
      ),
      labelLarge: GoogleFonts.spaceGrotesk(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: c.onSurface,
      ),
      labelMedium: GoogleFonts.spaceGrotesk(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: c.onSurface,
      ),
      labelSmall: GoogleFonts.spaceGrotesk(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: c.onSurface,
      ),
    );
  }

  // ─── Theme Color Definitions ─────────────────────────────────────────────
  static const _darkTheme = ThemeColors(
    primary: Color(0xFFffb786),
    primaryContainer: Color(0xFFd37b38),
    onPrimary: Color(0xFF502400),
    onPrimaryContainer: Color(0xFF461f00),
    secondary: Color(0xFFd4c78f),
    secondaryContainer: Color(0xFF4f471b),
    onSecondary: Color(0xFF383006),
    onSecondaryContainer: Color(0xFFc2b57f),
    tertiary: Color(0xFFffba38),
    tertiaryContainer: Color(0xFFc08600),
    onTertiary: Color(0xFF432c00),
    onTertiaryContainer: Color(0xFF3a2600),
    surface: Color(0xFF1a1209),
    surfaceBright: Color(0xFF42372d),
    surfaceContainer: Color(0xFF271e15),
    surfaceContainerHigh: Color(0xFF32281f),
    surfaceContainerHighest: Color(0xFF3e3329),
    surfaceContainerLow: Color(0xFF231a11),
    surfaceContainerLowest: Color(0xFF150c05),
    surfaceDim: Color(0xFF1a1209),
    surfaceVariant: Color(0xFF3e3329),
    onSurface: Color(0xFFf2dfd1),
    onSurfaceVariant: Color(0xFFdbc2b0),
    onBackground: Color(0xFFf2dfd1),
    outline: Color(0xFFa38c7c),
    outlineVariant: Color(0xFF554336),
    error: Color(0xFFffb4ab),
    errorContainer: Color(0xFF93000a),
    onError: Color(0xFF690005),
    onErrorContainer: Color(0xFFffdad6),
    inverseSurface: Color(0xFFf2dfd1),
    inverseOnSurface: Color(0xFF392e25),
    inversePrimary: Color(0xFF944a05),
    background: Color(0xFF1a1209),
    brightness: Brightness.dark,
  );

  static const _lightTheme = ThemeColors(
    primary: Color(0xFF8b6914),
    primaryContainer: Color(0xFFd4c78f),
    onPrimary: Color(0xFFffffff),
    onPrimaryContainer: Color(0xFF2b2000),
    secondary: Color(0xFF5c5c4a),
    secondaryContainer: Color(0xFFe2e1c9),
    onSecondary: Color(0xFF2e2e1f),
    onSecondaryContainer: Color(0xFF191910),
    tertiary: Color(0xFF3b6552),
    tertiaryContainer: Color(0xFFbdecd5),
    onTertiary: Color(0xFFffffff),
    onTertiaryContainer: Color(0xFF002116),
    surface: Color(0xFFf5f0e8),
    surfaceBright: Color(0xFFfefcf7),
    surfaceContainer: Color(0xFFefe9df),
    surfaceContainerHigh: Color(0xFFe9e3d6),
    surfaceContainerHighest: Color(0xFFe3ddd0),
    surfaceContainerLow: Color(0xFFf2ece3),
    surfaceContainerLowest: Color(0xFFfdfbf8),
    surfaceDim: Color(0xFFd9d4ca),
    surfaceVariant: Color(0xFFe3ddd0),
    onSurface: Color(0xFF1e1b16),
    onSurfaceVariant: Color(0xFF4a4640),
    onBackground: Color(0xFF1e1b16),
    outline: Color(0xFF7b7669),
    outlineVariant: Color(0xFFccc6ba),
    error: Color(0xFFba1a1a),
    errorContainer: Color(0xFFffdad6),
    onError: Color(0xFFffffff),
    onErrorContainer: Color(0xFF410002),
    inverseSurface: Color(0xFF33302d),
    inverseOnSurface: Color(0xFFf8f0e6),
    inversePrimary: Color(0xFFf6be66),
    background: Color(0xFFf5f0e8),
    brightness: Brightness.light,
  );

  static const _midnightTheme = ThemeColors(
    primary: Color(0xFF6366f1),
    primaryContainer: Color(0xFF4338ca),
    onPrimary: Color(0xFFffffff),
    onPrimaryContainer: Color(0xFFe0e0ff),
    secondary: Color(0xFFa5b4fc),
    secondaryContainer: Color(0xFF3b4568),
    onSecondary: Color(0xFF0c1464),
    onSecondaryContainer: Color(0xFFe0e1ff),
    tertiary: Color(0xFF22d3ee),
    tertiaryContainer: Color(0xFF0891b2),
    onTertiary: Color(0xFF003644),
    onTertiaryContainer: Color(0xFFcff5ff),
    surface: Color(0xFF0a0a15),
    surfaceBright: Color(0xFF16162a),
    surfaceContainer: Color(0xFF101020),
    surfaceContainerHigh: Color(0xFF1a1a2e),
    surfaceContainerHighest: Color(0xFF242440),
    surfaceContainerLow: Color(0xFF0c0c18),
    surfaceContainerLowest: Color(0xFF050508),
    surfaceDim: Color(0xFF0a0a15),
    surfaceVariant: Color(0xFF242440),
    onSurface: Color(0xFFe0e0f0),
    onSurfaceVariant: Color(0xFFa0a0c0),
    onBackground: Color(0xFFe0e0f0),
    outline: Color(0xFF6060a0),
    outlineVariant: Color(0xFF303060),
    error: Color(0xFFf87171),
    errorContainer: Color(0xFF991b1b),
    onError: Color(0xFF1a0505),
    onErrorContainer: Color(0xFFfee2e2),
    inverseSurface: Color(0xFFe0e0f0),
    inverseOnSurface: Color(0xFF0a0a15),
    inversePrimary: Color(0xFF4338ca),
    background: Color(0xFF0a0a15),
    brightness: Brightness.dark,
  );

  static const _sunsetTheme = ThemeColors(
    primary: Color(0xFFf97316),
    primaryContainer: Color(0xFFc2410c),
    onPrimary: Color(0xFFffffff),
    onPrimaryContainer: Color(0xFFffccb0),
    secondary: Color(0xFFfbbf24),
    secondaryContainer: Color(0xFF92400e),
    onSecondary: Color(0xFF3d2300),
    onSecondaryContainer: Color(0xFFfeddb3),
    tertiary: Color(0xFFec4899),
    tertiaryContainer: Color(0xFF9d1749),
    onTertiary: Color(0xFFffffff),
    onTertiaryContainer: Color(0xFFfce7f3),
    surface: Color(0xFF1f1110),
    surfaceBright: Color(0xFF3d2420),
    surfaceContainer: Color(0xFF2a1818),
    surfaceContainerHigh: Color(0xFF352222),
    surfaceContainerHighest: Color(0xFF422c2a),
    surfaceContainerLow: Color(0xFF221515),
    surfaceContainerLowest: Color(0xFF150a08),
    surfaceDim: Color(0xFF1f1110),
    surfaceVariant: Color(0xFF422c2a),
    onSurface: Color(0xFFf5e6e0),
    onSurfaceVariant: Color(0xFFd4c0b8),
    onBackground: Color(0xFFf5e6e0),
    outline: Color(0xFFa08078),
    outlineVariant: Color(0xFF5a3f38),
    error: Color(0xFFfca5a5),
    errorContainer: Color(0xFF991b1b),
    onError: Color(0xFF1a0505),
    onErrorContainer: Color(0xFFfee2e2),
    inverseSurface: Color(0xFFf5e6e0),
    inverseOnSurface: Color(0xFF1f1110),
    inversePrimary: Color(0xFFc2410c),
    background: Color(0xFF1f1110),
    brightness: Brightness.dark,
  );

  static const _analogTheme = ThemeColors(
    primary: Color(0xFF7e5700),
    primaryContainer: Color(0xFFffba38),
    onPrimary: Color(0xFFffffff),
    onPrimaryContainer: Color(0xFF281900),
    secondary: Color(0xFF5d5e5e),
    secondaryContainer: Color(0xFFe3e2e2),
    onSecondary: Color(0xFFffffff),
    onSecondaryContainer: Color(0xFF1a1c1c),
    tertiary: Color(0xFF006684),
    tertiaryContainer: Color(0xFFb5ebff),
    onTertiary: Color(0xFFffffff),
    onTertiaryContainer: Color(0xFF001f28),
    surface: Color(0xFFfcf8f7),
    surfaceBright: Color(0xFFfcf8f7),
    surfaceContainer: Color(0xFFf1efee),
    surfaceContainerHigh: Color(0xFFebe9e8),
    surfaceContainerHighest: Color(0xFFe5e2e1),
    surfaceContainerLow: Color(0xFFf7f3f2),
    surfaceContainerLowest: Color(0xFFffffff),
    surfaceDim: Color(0xFFded9d8),
    surfaceVariant: Color(0xFFede1d1),
    onSurface: Color(0xFF1b1b1c),
    onSurfaceVariant: Color(0xFF504537),
    onBackground: Color(0xFF1b1b1c),
    outline: Color(0xFF817667),
    outlineVariant: Color(0xFFd3c4b1),
    error: Color(0xFFba1a1a),
    errorContainer: Color(0xFFffdad6),
    onError: Color(0xFFffffff),
    onErrorContainer: Color(0xFF410002),
    inverseSurface: Color(0xFF303031),
    inverseOnSurface: Color(0xFFf4f0ef),
    inversePrimary: Color(0xFFffba38),
    background: Color(0xFFfcf8f7),
    brightness: Brightness.light,
  );
}
