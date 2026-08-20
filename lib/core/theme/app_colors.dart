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
    ink: Color(0xFF070B10),
    deep: Color(0xFF0C1218),
    panel: Color(0xFF141C24),
    line: Color(0xFF2A3846),
    gold: Color(0xFFF0C35A),
    mint: Color(0xFF70F0C8),
    muted: Color(0xFF8A97A3),
    body: Color(0xFFC5D0DA),
    onGold: Color(0xFF070B10),
    shimmerBase: Color(0xFF1A242E),
    shimmerHighlight: Color(0xFF2E3C4A),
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
