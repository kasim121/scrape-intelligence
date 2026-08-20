import 'package:flutter/material.dart';

import 'package:scrape_intelligence/core/layout/app_layout.dart';
import 'package:scrape_intelligence/core/theme/app_colors.dart';

import '../../domain/entities/product.dart';
import 'atmosphere.dart';
import 'product_skeleton.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.live = false,
    this.fill = false,
  });

  final Product product;
  final bool live;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final card = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.gold.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.1
                  : 0.2,
            ),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final canFill = ProductSplit.canFill(fill, constraints);
            final split = ProductSplit.from(constraints);
            final details = Padding(
              padding: canFill
                  ? const EdgeInsets.fromLTRB(28, 24, 28, 24)
                  : split.detailsPadding,
              child: _ProductDetails(
                product: product,
                live: live,
                compact: split.imageHeight < 300 && !canFill,
                hero: canFill,
              ),
            );
            if (canFill) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 6,
                    child: ProductPhoto(url: product.imageUrl, expand: true),
                  ),
                  Expanded(
                    flex: 5,
                    child: SingleChildScrollView(child: details),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProductPhoto(
                  url: product.imageUrl,
                  width: constraints.maxWidth,
                  height: split.imageHeight,
                ),
                details,
              ],
            );
          },
        ),
      ),
    );
    return fill ? SizedBox.expand(child: card) : card;
  }
}

class ProductPhoto extends StatelessWidget {
  const ProductPhoto({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.expand = false,
  });

  final String? url;
  final double? height;
  final double? width;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final photo = url == null
        ? ColoredBox(
            color: context.colors.deep,
            child: const Center(
              child: Icon(Icons.image_not_supported_outlined, size: 40),
            ),
          )
        : ColoredBox(
            color: context.colors.deep,
            child: Image.network(
              url!,
              fit: BoxFit.contain,
              alignment: Alignment.center,
              width: expand ? double.infinity : width,
              height: expand ? double.infinity : height,
              gaplessPlayback: true,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                if (expand) return const FillShimmer();
                return ShimmerBlock(
                  width: width ?? double.infinity,
                  height: height ?? 200,
                  radius: 0,
                );
              },
              errorBuilder: (context, _, _) => ColoredBox(
                color: context.colors.deep,
                child: const Center(
                  child: Icon(Icons.broken_image_outlined, size: 40),
                ),
              ),
            ),
          );

    if (expand) return SizedBox.expand(child: photo);
    return SizedBox(width: width, height: height, child: photo);
  }
}

class _ProductDetails extends StatelessWidget {
  const _ProductDetails({
    required this.product,
    required this.live,
    required this.compact,
    this.hero = false,
  });

  final Product product;
  final bool live;
  final bool compact;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusPill(
              label: live ? 'LIVE COLLECTOR' : 'VERIFIED SNAPSHOT',
              color: live ? colors.mint : colors.gold,
            ),
            if (product.isHealed)
              StatusPill(label: '5 FIELDS', color: colors.mint),
            if (product.rating != null)
              StatusPill(
                label: '${product.rating} ★',
                color: colors.gold,
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          product.name,
          style: TextStyle(
            fontSize: compact ? 22 : hero ? 30 : 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          product.priceLabel,
          style: TextStyle(
            fontSize: compact ? 20 : hero ? 24 : 22,
            fontWeight: FontWeight.w700,
            fontFamily: 'monospace',
            color: colors.gold,
          ),
        ),
        if (product.description != null) ...[
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: hero ? 720 : 560),
            child: Text(
              product.description!,
              style: TextStyle(
                height: 1.5,
                fontSize: 15,
                color: colors.body,
              ),
            ),
          ),
        ],
        if (product.url.isNotEmpty) ...[
          const SizedBox(height: 16),
          SelectableText(
            product.url,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'monospace',
              color: colors.muted,
            ),
          ),
        ],
      ],
    );
  }
}
