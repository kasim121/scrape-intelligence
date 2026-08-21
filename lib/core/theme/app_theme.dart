import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_motion.dart';

ThemeData buildLightTheme() => _buildTheme(AppPalette.light, Brightness.light);

ThemeData buildDarkTheme() => _buildTheme(AppPalette.dark, Brightness.dark);

ThemeData _buildTheme(AppPalette palette, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final onSurface = isDark ? Colors.white : const Color(0xFF1A1F26);

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: palette.gold,
    onPrimary: palette.onGold,
    secondary: palette.mint,
    onSecondary: isDark ? palette.ink : Colors.white,
    surface: palette.panel,
    onSurface: onSurface,
    error: const Color(0xFFD64545),
    onError: Colors.white,
    outline: palette.line,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: Colors.transparent,
  );

  final textTheme = GoogleFonts.outfitTextTheme(base.textTheme).apply(
    bodyColor: onSurface,
    displayColor: onSurface,
  );

  TextStyle serif(TextStyle? style, {FontWeight? weight}) {
    return GoogleFonts.fraunces(
      textStyle: style,
      fontWeight: weight ?? FontWeight.w600,
    );
  }

  final displayTheme = textTheme.copyWith(
    displaySmall: serif(textTheme.displaySmall, weight: FontWeight.w600),
    headlineLarge: serif(textTheme.headlineLarge, weight: FontWeight.w600),
    headlineMedium: serif(textTheme.headlineMedium, weight: FontWeight.w600),
    headlineSmall: serif(textTheme.headlineSmall, weight: FontWeight.w600),
    titleLarge: serif(textTheme.titleLarge, weight: FontWeight.w600),
  );

  return base.copyWith(
    textTheme: displayTheme,
    extensions: [palette, AppMotion.standard],
    dividerColor: palette.line,
    iconTheme: IconThemeData(color: onSurface),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: onSurface,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: palette.panel.withValues(alpha: isDark ? 0.94 : 1),
      elevation: 0,
      margin: EdgeInsets.zero,
      shadowColor: isDark ? Colors.black : const Color(0x33000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: palette.line,
          width: isDark ? 1 : 1.2,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.gold,
        foregroundColor: palette.onGold,
        disabledBackgroundColor:
            isDark ? palette.gold.withValues(alpha: 0.22) : palette.gold,
        disabledForegroundColor:
            isDark ? palette.gold : palette.onGold,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        side: isDark
            ? BorderSide.none
            : BorderSide(color: palette.gold, width: 1.2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.panel,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: onSurface),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.gold),
  );
}
