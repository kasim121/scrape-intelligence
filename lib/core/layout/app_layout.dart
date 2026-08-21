import 'dart:math' as math;

import 'package:flutter/material.dart';

enum AppBreakpoint { compact, medium, expanded }

@immutable
class AppLayout {
  const AppLayout({required this.breakpoint, required this.width});

  final AppBreakpoint breakpoint;
  final double width;

  bool get isCompact => breakpoint == AppBreakpoint.compact;
  bool get isMedium => breakpoint == AppBreakpoint.medium;
  bool get isExpanded => breakpoint == AppBreakpoint.expanded;

  EdgeInsets get pagePadding {
    if (isCompact) return const EdgeInsets.fromLTRB(14, 6, 14, 24);
    if (width >= 1400) return const EdgeInsets.fromLTRB(40, 12, 40, 32);
    if (isExpanded) return const EdgeInsets.fromLTRB(28, 10, 28, 32);
    return const EdgeInsets.fromLTRB(20, 8, 20, 28);
  }

  EdgeInsets get headerPadding {
    if (isCompact) return const EdgeInsets.fromLTRB(14, 16, 8, 8);
    if (width >= 1400) return const EdgeInsets.fromLTRB(40, 20, 28, 10);
    if (isExpanded) return const EdgeInsets.fromLTRB(28, 18, 20, 8);
    return const EdgeInsets.fromLTRB(20, 16, 16, 8);
  }

  EdgeInsets get tabPadding {
    if (isCompact) return const EdgeInsets.fromLTRB(14, 6, 14, 12);
    if (width >= 1400) return const EdgeInsets.fromLTRB(40, 8, 40, 18);
    if (isExpanded) return const EdgeInsets.fromLTRB(28, 8, 28, 18);
    return const EdgeInsets.fromLTRB(20, 8, 20, 16);
  }

  double get brandMarkSize => isCompact ? 36 : 42;
  double get titleSize => isCompact ? 22 : 28;
  double get collectorIdSize => isCompact ? 13 : 14;
  double get healTitleSize => isCompact ? 24 : 30;
  bool get healSideBySide => width >= 720;
  bool get useDesktopDash => width >= 1100;
  double get desktopRailWidth => width >= 1400 ? 340 : 300;

  factory AppLayout.fromWidth(double width) {
    final breakpoint = width < 600
        ? AppBreakpoint.compact
        : width < 1024
            ? AppBreakpoint.medium
            : AppBreakpoint.expanded;
    return AppLayout(breakpoint: breakpoint, width: width);
  }

  @override
  bool operator ==(Object other) {
    return other is AppLayout &&
        other.breakpoint == breakpoint &&
        other.width == width;
  }

  @override
  int get hashCode => Object.hash(breakpoint, width);
}

class AppLayoutScope extends InheritedWidget {
  const AppLayoutScope({
    super.key,
    required this.layout,
    required super.child,
  });

  final AppLayout layout;

  static AppLayout of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppLayoutScope>();
    return scope?.layout ??
        AppLayout.fromWidth(MediaQuery.sizeOf(context).width);
  }

  @override
  bool updateShouldNotify(AppLayoutScope oldWidget) {
    return oldWidget.layout != layout;
  }
}

@immutable
class ProductSplit {
  const ProductSplit({
    required this.sideBySide,
    required this.imageWidth,
    required this.imageHeight,
    required this.detailsPadding,
  });

  final bool sideBySide;
  final double imageWidth;
  final double imageHeight;
  final EdgeInsets detailsPadding;

  factory ProductSplit.from(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    if (width >= sideBySideMinWidth) {
      final imageWidth = math.min(width * 0.46, 440.0);
      return ProductSplit(
        sideBySide: true,
        imageWidth: imageWidth,
        imageHeight: imageWidth,
        detailsPadding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
      );
    }
    return ProductSplit(
      sideBySide: false,
      imageWidth: width,
      imageHeight: stackImageHeight(width),
      detailsPadding: EdgeInsets.fromLTRB(
        width < 400 ? 16 : 22,
        18,
        width < 400 ? 16 : 22,
        20,
      ),
    );
  }

  static const sideBySideMinWidth = 720.0;

  static double stackImageHeight(double width) {
    if (width <= 420) return width;
    return math.min(520, width * 0.7);
  }

  static bool canFill(bool fill, BoxConstraints constraints) {
    return fill &&
        constraints.maxHeight.isFinite &&
        constraints.maxHeight < 10000;
  }

  /// Full-page desktop: photo in a tall left well instead of a wide strip.
  static bool useSideBySide(bool fill, BoxConstraints constraints) {
    return canFill(fill, constraints) &&
        constraints.maxWidth >= sideBySideMinWidth;
  }
}
