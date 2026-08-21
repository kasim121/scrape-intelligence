import 'package:flutter/material.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.ink,
    required this.deep,
    required this.panel,
    required this.line,
    required this.gold,
    required this.mint,
    required this.muted,
    required this.body,
    required this.onGold,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  final Color ink;
  final Color deep;
  final Color panel;
  final Color line;
  final Color gold;
  final Color mint;
  final Color muted;
  final Color body;
  final Color onGold;
  final Color shimmerBase;
  final Color shimmerHighlight;

  static const dark = AppPalette(
    ink: Color(0xFF080B0A),
    deep: Color(0xFF0E1312),
    panel: Color(0xFF151A18),
    line: Color(0xFF2C3532),
    gold: Color(0xFFD4A574),
    mint: Color(0xFF7DDBB8),
    muted: Color(0xFF8B9691),
    body: Color(0xFFD5DDD8),
    onGold: Color(0xFF14110C),
    shimmerBase: Color(0xFF1A221F),
    shimmerHighlight: Color(0xFF2C3833),
  );

  static const light = AppPalette(
    ink: Color(0xFFF3EEE4),
    deep: Color(0xFFE2DAC8),
    panel: Color(0xFFFFFDF9),
    line: Color(0xFFB7AB94),
    gold: Color(0xFF7A5610),
    mint: Color(0xFF0B6B50),
    muted: Color(0xFF4E4940),
    body: Color(0xFF2A3038),
    onGold: Color(0xFFFFFDF8),
    shimmerBase: Color(0xFFD8D0C0),
    shimmerHighlight: Color(0xFFF5F0E6),
  );

  @override
  AppPalette copyWith({
    Color? ink,
    Color? deep,
    Color? panel,
    Color? line,
    Color? gold,
    Color? mint,
    Color? muted,
    Color? body,
    Color? onGold,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppPalette(
      ink: ink ?? this.ink,
      deep: deep ?? this.deep,
      panel: panel ?? this.panel,
      line: line ?? this.line,
      gold: gold ?? this.gold,
      mint: mint ?? this.mint,
      muted: muted ?? this.muted,
      body: body ?? this.body,
      onGold: onGold ?? this.onGold,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
