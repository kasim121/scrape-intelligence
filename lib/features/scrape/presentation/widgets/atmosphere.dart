import 'package:flutter/material.dart';

import 'package:scrape_intelligence/core/theme/app_colors.dart';

class Atmosphere extends StatelessWidget {
  const Atmosphere({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: ColoredBox(color: colors.ink)),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.85, -1.05),
                radius: 1.15,
                colors: [
                  colors.gold.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark
                        ? 0.16
                        : 0.22,
                  ),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(1.1, 1.15),
                radius: 1.05,
                colors: [
                  colors.mint.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark
                        ? 0.08
                        : 0.14,
                  ),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class GlowPanel extends StatelessWidget {
  const GlowPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.accent,
    this.glow = false,
    this.expand = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? accent;
  final bool glow;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = accent ?? colors.line;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      height: expand ? double.infinity : null,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.panel.withValues(alpha: isDark ? 0.92 : 1),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: border.withValues(alpha: glow ? (isDark ? 0.55 : 0.9) : 0.85),
        ),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: border.withValues(alpha: isDark ? 0.14 : 0.22),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ]
            : [
                BoxShadow(
                  color: isDark
                      ? const Color(0x66000000)
                      : const Color(0x24000000),
                  blurRadius: isDark ? 24 : 18,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: child,
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.12 : 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: isDark ? 0.45 : 0.9)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w800,
          fontFamily: 'monospace',
          color: color,
        ),
      ),
    );
  }
}
