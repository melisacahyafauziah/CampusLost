import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light, CampusColors.light);
  static ThemeData dark() => _build(Brightness.dark, CampusColors.dark);

  static ThemeData _build(Brightness brightness, CampusColors c) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.ink,
      onPrimary: c.isDark ? AppTokens.lightInk : Colors.white,
      secondary: c.muted,
      onSecondary: c.cardBg,
      error: c.isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C),
      onError: Colors.white,
      surface: c.cardBg,
      onSurface: c.ink,
      outline: c.border,
    );

    final baseText = brightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true).textTheme
        : ThemeData.light(useMaterial3: true).textTheme;

    final outfitText = GoogleFonts.outfitTextTheme(baseText).apply(
      bodyColor: c.ink,
      displayColor: c.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.pageBg,
      textTheme: outfitText.copyWith(
        displaySmall: outfitText.displaySmall?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.9,
          height: 1.08,
        ),
        headlineMedium: outfitText.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        titleLarge: outfitText.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.35,
          height: 1.2,
        ),
        titleMedium: outfitText.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          height: 1.25,
        ),
        bodyMedium: outfitText.bodyMedium?.copyWith(
          fontSize: 14,
          height: 1.45,
          color: c.muted,
        ),
        bodySmall: outfitText.bodySmall?.copyWith(
          fontSize: 12.5,
          height: 1.35,
          color: c.subtle,
        ),
        labelLarge: outfitText.labelLarge?.copyWith(
          fontWeight: FontWeight.w500,
          letterSpacing: -0.1,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.pageBg,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dividerColor: c.border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.isDark ? const Color(0xFF1A1A1A) : const Color(0xFFFFFFFF),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: c.subtle, fontSize: 14),
        labelStyle: TextStyle(color: c.muted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusControl),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusControl),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusControl),
          borderSide: BorderSide(color: c.ink, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusControl),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.isDark ? AppTokens.lightInk : Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          side: BorderSide(color: c.borderHover),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.cardBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          side: BorderSide(color: c.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.isDark ? const Color(0xFF262626) : AppTokens.lightInk,
        contentTextStyle: GoogleFonts.outfit(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      extensions: [c],
    );
  }
}
