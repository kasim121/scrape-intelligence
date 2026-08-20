import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:scrape_intelligence/core/config.dart';
import 'package:scrape_intelligence/core/layout/app_layout.dart';
import 'package:scrape_intelligence/core/theme/app_colors.dart';

import '../../domain/entities/catalog_item.dart';
import '../bloc/scrape/scrape_bloc.dart';
import '../bloc/scrape/scrape_event.dart';
import '../bloc/scrape/scrape_state.dart';
import '../widgets/atmosphere.dart';
import '../widgets/product_card.dart';
import '../widgets/product_skeleton.dart';

class ScrapePage extends StatelessWidget {
  const ScrapePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScrapeBloc, ScrapeState>(
      builder: (context, state) {
        final layout = AppLayoutScope.of(context);
        if (layout.useDesktopDash) {
          return Padding(
            padding: layout.pagePadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: layout.desktopRailWidth,
                  child: ListView(
                    cacheExtent: 2000,
                    children: [
                      const _CollectorBanner()
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.08, curve: Curves.easeOutCubic),
                      const SizedBox(height: 22),
                      Text(
                        'Target page',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w700,
                              color: context.colors.gold,
                            ),
                      ),
                      const SizedBox(height: 10),
                      _CatalogTargets(state: state),
                      const SizedBox(height: 20),
                      _RunPanel(state: state),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    switchInCurve: Curves.easeOutCubic,
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    child: _ResultView(
                      key: ValueKey(state.selected.url),
                      state: state,
                      fill: true,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: layout.pagePadding,
          cacheExtent: 2000,
          children: [
            const _CollectorBanner()
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.08, curve: Curves.easeOutCubic),
            SizedBox(height: layout.isCompact ? 16 : 22),
            Text(
              'Target page',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                    color: context.colors.gold,
                  ),
            ),
            const SizedBox(height: 10),
            _CatalogTargets(state: state),
            const SizedBox(height: 16),
            if (layout.isCompact) ...[
              _RunPanel(state: state),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                child: _ResultView(
                  key: ValueKey(state.selected.url),
                  state: state,
                ),
              ),
            ] else ...[
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                child: _ResultView(
                  key: ValueKey(state.selected.url),
                  state: state,
                ),
              ),
              const SizedBox(height: 16),
              _RunPanel(state: state),
            ],
          ],
        );
      },
    );
  }
}

class _RunPanel extends StatelessWidget {
  const _RunPanel({required this.state});

  final ScrapeState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: (state.isRunning || !AppConfig.hasToken)
              ? null
              : () => context
                  .read<ScrapeBloc>()
                  .add(const CollectorRunRequested()),
          icon: state.isRunning
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.play_arrow_rounded),
          label: Text(
            state.isRunning ? 'Talking to Bright Data…' : 'Run collector',
          ),
        )
            .animate()
            .fadeIn(delay: 200.ms, duration: 400.ms)
            .slideY(begin: 0.08, delay: 200.ms),
        if (state.isRunning) ...[
          const SizedBox(height: 8),
          Text(
            'A live run usually takes 30–90 seconds. Keep this tab open.',
            style: TextStyle(color: context.colors.muted, fontSize: 13),
          ),
        ],
        if (!AppConfig.hasToken) ...[
          const SizedBox(height: 12),
          const _TokenHint(),
        ],
        if (state.error != null) ...[
          const SizedBox(height: 12),
          _ErrorCard(message: state.error!),
        ],
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    super.key,
    required this.state,
    this.fill = false,
  });

  final ScrapeState state;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    if (state.showsSnapshot) {
      return ProductCard(
        product: state.product!,
        live: state.live,
        fill: fill,
      )
          .animate()
          .fadeIn(duration: 420.ms)
          .slideY(begin: 0.05, curve: Curves.easeOutCubic);
    }
    if ((state.status == ScrapeStatus.loadingSnapshot ||
            state.status == ScrapeStatus.initial) &&
        state.selected.url == catalog.first.url) {
      return ProductCardSkeleton(fill: fill);
    }
    return _PendingTargetCard(item: state.selected, fill: fill)
        .animate()
        .fadeIn(duration: 320.ms)
        .slideY(begin: 0.04);
  }
}

class _CatalogTargets extends StatelessWidget {
  const _CatalogTargets({required this.state});

  final ScrapeState state;

  @override
  Widget build(BuildContext context) {
    final compact = AppLayoutScope.of(context).isCompact;
    final chips = [
      for (var i = 0; i < catalog.length; i++)
        _TargetChip(
          key: ValueKey(catalog[i].url),
          label: catalog[i].name,
          selected: catalog[i].url == state.selected.url,
          onTap: state.isRunning
              ? null
              : () => context.read<ScrapeBloc>().add(TargetSelected(catalog[i])),
        )
            .animate()
            .fadeIn(delay: (40 * i).ms, duration: 280.ms)
            .scaleXY(begin: 0.96, delay: (40 * i).ms),
    ];

    if (compact) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < chips.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              chips[i],
            ],
          ],
        ),
      );
    }

    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }
}

class _TargetChip extends StatelessWidget {
  const _TargetChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedFg = isDark ? colors.gold : colors.onGold;
    return Material(
      color: selected
          ? (isDark ? colors.gold.withValues(alpha: 0.14) : colors.gold)
          : (isDark ? colors.deep : colors.panel),
      elevation: selected || isDark ? 0 : 1,
      shadowColor: colors.gold.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: AppLayoutScope.of(context).isCompact ? 12 : 14,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? colors.gold
                  : colors.line.withValues(alpha: isDark ? 1 : 0.95),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? selectedFg : colors.body,
                ),
          ),
        ),
      ),
    );
  }
}

class _CollectorBanner extends StatelessWidget {
  const _CollectorBanner();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final layout = AppLayoutScope.of(context);
    final mono = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: layout.collectorIdSize,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          fontFamily: 'monospace',
        );

    return GlowPanel(
      accent: colors.mint,
      glow: true,
      padding: EdgeInsets.fromLTRB(layout.isCompact ? 14 : 18, 14, 10, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'COLLECTOR ID',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                      color: colors.mint,
                    ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Copy Collector ID',
                visualDensity: VisualDensity.compact,
                onPressed: () async {
                  await Clipboard.setData(
                    const ClipboardData(text: AppConfig.collectorId),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Collector ID copied')),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SelectableText(AppConfig.collectorId, style: mono),
          ),
          const SizedBox(height: 8),
          Text(
            'POST /dca/trigger_immediate  →  GET /dca/get_result',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                  color: colors.body,
                ),
          ),
        ],
      ),
    );
  }
}

class _TokenHint extends StatelessWidget {
  const _TokenHint();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.gold.withValues(alpha: isDark ? 0.12 : 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.gold.withValues(alpha: isDark ? 0.4 : 0.7)),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_outline_rounded, size: 18, color: colors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Saved result from a real Bright Data run. Live scrape needs a token at launch — it is never stored in the app.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: isDark ? colors.gold : colors.body,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingTargetCard extends StatelessWidget {
  const _PendingTargetCard({required this.item, this.fill = false});

  final CatalogItem item;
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
                  ? const EdgeInsets.fromLTRB(32, 22, 32, 24)
                  : split.detailsPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusPill(
                    label: 'AWAITING LIVE RUN',
                    color: colors.gold,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          height: 1.15,
                          fontSize: canFill ? 28 : 22,
                        ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    item.url,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontFamily: 'monospace',
                          color: colors.muted,
                        ),
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: canFill ? 720 : 560),
                    child: Text(
                      'Same Collector ID. This shopalto page is ready to scrape. '
                      'The verified snapshot with 5 fields is Aurora Wireless Headphones.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: colors.body,
                          ),
                    ),
                  ),
                ],
              ),
            );
            if (canFill) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 6,
                    child: ProductPhoto(url: item.imageUrl, expand: true),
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
                  url: item.imageUrl,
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

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0x22FF8B8B) : const Color(0xFFFFE8E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0x66FF8B8B) : const Color(0xFFD07070),
        ),
      ),
      child: SelectableText(
        message,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFFFFB4B4)
              : const Color(0xFF8A1F1F),
          height: 1.4,
        ),
      ),
    );
  }
}
