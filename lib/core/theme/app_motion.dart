import 'package:flutter/material.dart';

@immutable
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({
    required this.fast,
    required this.medium,
    required this.slow,
    required this.emphasized,
  });

  final Duration fast;
  final Duration medium;
  final Duration slow;
  final Curve emphasized;

  static const standard = AppMotion(
    fast: Duration(milliseconds: 180),
    medium: Duration(milliseconds: 420),
    slow: Duration(milliseconds: 700),
    emphasized: Curves.easeOutCubic,
  );

  @override
  AppMotion copyWith({
    Duration? fast,
    Duration? medium,
    Duration? slow,
    Curve? emphasized,
  }) {
    return AppMotion(
      fast: fast ?? this.fast,
      medium: medium ?? this.medium,
      slow: slow ?? this.slow,
      emphasized: emphasized ?? this.emphasized,
    );
  }

  @override
  AppMotion lerp(ThemeExtension<AppMotion>? other, double t) {
    if (other is! AppMotion) return this;
    return t < 0.5 ? this : other;
  }
}
