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
                center: const Alignment(-0.82, -1.08),
                radius: 1.2,
                colors: [
                  colors.mint.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark
                        ? 0.18
                        : 0.16,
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
                center: const Alignment(1.05, 1.2),
                radius: 1.05,
                colors: [
                  colors.gold.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark
                        ? 0.07
                        : 0.12,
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
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.filled = false,
    this.icon,
  });

  final String label;
  final Color color;
  final bool filled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = filled ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: filled
            ? color.withValues(alpha: isDark ? 0.28 : 0.85)
            : color.withValues(alpha: isDark ? 0.1 : 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: filled ? 0.35 : (isDark ? 0.55 : 0.9)),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.1,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
