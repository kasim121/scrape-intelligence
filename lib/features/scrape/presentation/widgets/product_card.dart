import 'package:flutter/material.dart';

import 'package:scrape_intelligence/core/layout/app_layout.dart';
import 'package:scrape_intelligence/core/theme/app_colors.dart';

import '../../domain/entities/product.dart';
import 'atmosphere.dart';
import 'external_link_dialog.dart';
import 'product_skeleton.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.live = false,
    this.fill = false,
    this.pageUrl,
  });

  final Product product;
  final bool live;
  final bool fill;
  final String? pageUrl;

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
                ? const EdgeInsets.fromLTRB(28, 22, 28, 24)
                : split.detailsPadding,
            child: _ProductDetails(
              product: product,
              live: live,
              compact: split.imageHeight < 300 && !canFill,
              hero: canFill,
              pageUrl: pageUrl ?? product.url,
            ),
          );
          if (sideBySide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: ProductPhoto(
                    url: product.imageUrl,
                    expand: true,
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: SingleChildScrollView(child: details),
                ),
              ],
            );
          }
          if (split.sideBySide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: split.imageWidth,
                  height: split.imageHeight,
                  child: ProductPhoto(
                    url: product.imageUrl,
                    width: split.imageWidth,
                    height: split.imageHeight,
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(child: details),
              ],
            );
          }
          if (canFill) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: ProductPhoto(url: product.imageUrl, expand: true),
                ),
                Expanded(
                  flex: 6,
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
    this.fit = BoxFit.contain,
  });

  final String? url;
  final double? height;
  final double? width;
  final bool expand;
  final BoxFit fit;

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
              fit: fit,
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

class SourceLink extends StatelessWidget {
  const SourceLink({
    super.key,
    required this.label,
    required this.url,
    required this.name,
  });

  final String label;
  final String url;
  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: () => confirmOpenExternalLink(
        context,
        destination: name,
        url: url,
      ),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.open_in_new_rounded, size: 15, color: colors.mint),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: colors.mint,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating >= i - 0.5
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
            size: 18,
            color: colors.gold,
          ),
        const SizedBox(width: 8),
        Text(
          '${rating.toStringAsFixed(1)} out of 5',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.muted,
              ),
        ),
      ],
    );
  }
}

class _ProductDetails extends StatelessWidget {
  const _ProductDetails({
    required this.product,
    required this.live,
    required this.compact,
    required this.pageUrl,
    this.hero = false,
  });

  final Product product;
  final bool live;
  final bool compact;
  final bool hero;
  final String pageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final description = product.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusPill(
              label: live ? 'Live collector' : 'Verified snapshot',
              color: live ? colors.mint : colors.gold,
              icon: Icons.check_rounded,
            ),
            if (product.isHealed)
              StatusPill(
                label: '5 of 5 fields',
                color: const Color(0xFF1F6B4F),
                filled: true,
              ),
          ],
        ),
        if (product.rating != null) ...[
          const SizedBox(height: 16),
          StarRating(rating: product.rating!),
        ],
        const SizedBox(height: 12),
        Text(
          product.name,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: compact
                    ? 24
                    : hero
                        ? 34
                        : 28,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
                height: 1.12,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          product.displayPrice,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: compact ? 22 : 28,
                fontWeight: FontWeight.w600,
                color: colors.gold,
                height: 1.1,
              ),
        ),
        if (description != null) ...[
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: hero ? 720 : 560),
            child: _ExpandableDescription(
              text: description,
              style: TextStyle(
                height: 1.55,
                fontSize: 15,
                color: colors.body,
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        SourceLink(
          label: 'View source page',
          url: pageUrl.isNotEmpty ? pageUrl : product.url,
          name: product.name,
        ),
      ],
    );
  }
}

class _ExpandableDescription extends StatefulWidget {
  const _ExpandableDescription({
    required this.text,
    required this.style,
  });

  final String text;
  final TextStyle style;

  static const collapsedLines = 3;

  @override
  State<_ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<_ExpandableDescription> {
  var _expanded = false;

  bool _exceedsCollapsedLines(double maxWidth, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      maxLines: _ExpandableDescription.collapsedLines,
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout(maxWidth: maxWidth);
    final overflows = painter.didExceedMaxLines;
    painter.dispose();
    return overflows;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final overflows = _exceedsCollapsedLines(
          constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width,
          MediaQuery.textScalerOf(context),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              maxLines: !overflows || _expanded
                  ? null
                  : _ExpandableDescription.collapsedLines,
              overflow: !overflows || _expanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: widget.style,
            ),
            if (overflows) ...[
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded ? 'Show less' : 'Show more',
                  style: TextStyle(
                    color: colors.mint,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
