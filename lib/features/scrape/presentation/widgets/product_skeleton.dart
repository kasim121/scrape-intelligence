import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:scrape_intelligence/core/layout/app_layout.dart';
import 'package:scrape_intelligence/core/theme/app_colors.dart';

class ShimmerBlock extends StatelessWidget {
  const ShimmerBlock({
    super.key,
    required this.width,
    required this.height,
    this.radius = 10,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Shimmer.fromColors(
      baseColor: colors.shimmerBase,
      highlightColor: colors.shimmerHighlight,
      period: const Duration(milliseconds: 1100),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colors.panel,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class FillShimmer extends StatelessWidget {
  const FillShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ShimmerBlock(
          width: constraints.maxWidth,
          height: constraints.maxHeight.isFinite ? constraints.maxHeight : 200,
          radius: 0,
        );
      },
    );
  }
}

class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key, this.fill = false});

  final bool fill;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final canFill = ProductSplit.canFill(fill, constraints);
          final sideBySide = ProductSplit.useSideBySide(fill, constraints);
          final split = ProductSplit.from(constraints);
          final details = Padding(
            padding: canFill
                ? const EdgeInsets.fromLTRB(32, 22, 32, 24)
                : split.detailsPadding,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBlock(width: 140, height: 18),
                SizedBox(height: 18),
                ShimmerBlock(width: 240, height: 28),
                SizedBox(height: 14),
                ShimmerBlock(width: 120, height: 22),
                SizedBox(height: 18),
                ShimmerBlock(width: double.infinity, height: 12),
                SizedBox(height: 8),
                ShimmerBlock(width: double.infinity, height: 12),
                SizedBox(height: 8),
                ShimmerBlock(width: 220, height: 12),
              ],
            ),
          );
          if (sideBySide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(flex: 5, child: FillShimmer()),
                Expanded(flex: 6, child: details),
              ],
            );
          }
          if (split.sideBySide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBlock(
                  width: split.imageWidth,
                  height: split.imageHeight,
                  radius: 0,
                ),
                Expanded(child: details),
              ],
            );
          }
          if (canFill) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(flex: 5, child: FillShimmer()),
                Expanded(flex: 6, child: details),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShimmerBlock(
                width: constraints.maxWidth,
                height: split.imageHeight,
                radius: 0,
              ),
              details,
            ],
          );
        },
      ),
    );
    return fill ? SizedBox.expand(child: card) : card;
  }
}

