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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _SectionLabel('Choose a page'),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView(
                          children: [
                            _CatalogTargets(state: state, stacked: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _RunPanel(state: state),
                      const SizedBox(height: 8),
                      const _DeveloperDetails(),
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
          children: [
            const _SectionLabel('Choose a page'),
            const SizedBox(height: 10),
            _CatalogTargets(state: state, stacked: !layout.isCompact),
            const SizedBox(height: 16),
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
            const SizedBox(height: 8),
            const _DeveloperDetails(),
          ],
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 1.6,
            fontWeight: FontWeight.w700,
            color: context.colors.muted,
          ),
    );
  }
}

class _RunPanel extends StatelessWidget {
  const _RunPanel({required this.state});

  final ScrapeState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final collected = state.showsSnapshot && !state.isRunning && state.product!.isHealed;
    final canRun = AppConfig.hasToken && !state.isRunning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (collected && !AppConfig.hasToken)
          Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Collected 5 fields  ✓',
              style: TextStyle(
                color: colors.ink,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          )
        else
          FilledButton.icon(
            onPressed: canRun
                ? () => context
                    .read<ScrapeBloc>()
                    .add(const CollectorRunRequested())
                : null,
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
            style: TextStyle(color: colors.muted, fontSize: 13),
          ),
        ],
        const SizedBox(height: 12),
        _TokenHint(hasSnapshot: state.showsSnapshot),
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
        pageUrl: state.selected.url,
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
  const _CatalogTargets({
    required this.state,
    required this.stacked,
  });

  final ScrapeState state;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (var i = 0; i < catalog.length; i++)
        _TargetChip(
          key: ValueKey(catalog[i].url),
          item: catalog[i],
          selected: catalog[i].url == state.selected.url,
          stacked: stacked,
          onTap: state.isRunning
              ? null
              : () => context.read<ScrapeBloc>().add(TargetSelected(catalog[i])),
        )
            .animate()
            .fadeIn(delay: (40 * i).ms, duration: 280.ms)
            .scaleXY(begin: 0.98, delay: (40 * i).ms),
    ];

    if (stacked) {
      return Column(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            chips[i],
          ],
        ],
      );
    }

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
}

class _TargetChip extends StatelessWidget {
  const _TargetChip({
    super.key,
    required this.item,
    required this.selected,
    required this.stacked,
    required this.onTap,
  });

  final CatalogItem item;
  final bool selected;
  final bool stacked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedFg = colors.gold;
    final radius = stacked ? 12.0 : 999.0;
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          color: selected ? selectedFg : colors.body,
        );

    return Material(
      color: selected
          ? colors.gold.withValues(alpha: isDark ? 0.1 : 0.14)
          : (isDark ? colors.deep : colors.panel),
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: stacked ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: stacked ? 14 : 14,
            vertical: stacked ? 14 : 9,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: selected ? colors.gold : colors.line,
            ),
          ),
          child: Row(
            mainAxisSize: stacked ? MainAxisSize.max : MainAxisSize.min,
            children: [
              stacked
                  ? Expanded(
                      child: Text(
                        item.name,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
                    )
                  : Text(item.name, style: labelStyle),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeveloperDetails extends StatefulWidget {
  const _DeveloperDetails();

  @override
  State<_DeveloperDetails> createState() => _DeveloperDetailsState();
}

class _DeveloperDetailsState extends State<_DeveloperDetails> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final layout = AppLayoutScope.of(context);
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Text(
                  'Developer details',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                Icon(
                  _open ? Icons.expand_more_rounded : Icons.chevron_right_rounded,
                  size: 18,
                  color: colors.muted,
                ),
              ],
            ),
          ),
        ),
        if (_open)
          GlowPanel(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'COLLECTOR ID',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.4,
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
                SelectableText(
                  AppConfig.collectorId,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: layout.collectorIdSize,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        fontFamily: 'monospace',
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'POST /dca/trigger_immediate  →  GET /dca/get_result',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        color: colors.body,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TokenHint extends StatelessWidget {
  const _TokenHint({required this.hasSnapshot});

  final bool hasSnapshot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = AppConfig.hasToken
        ? 'A Bright Data token is set for this session. Run collector calls Bright Data for the selected page — the token is never stored in this app.'
        : hasSnapshot
            ? 'This is a saved 5-field snapshot. A live scrape needs a Bright Data token — used for that request only and never stored in this app.'
            : 'This page has no saved snapshot. Add a Bright Data token to run the collector on this URL — used for that request only and never stored.';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.deep.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.lock_outline_rounded, size: 16, color: colors.muted),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.45,
                    color: colors.muted,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPill(
                  label: 'Awaiting live run',
                  color: colors.gold,
                ),
                const SizedBox(height: 16),
                Text(
                  item.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.4,
                        height: 1.15,
                        fontSize: canFill ? 30 : 24,
                      ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: canFill ? 720 : 560),
                  child: Text(
                    'No verified snapshot for this page yet. The same collector can scrape it live. Aurora Wireless Headphones is the saved 5-field example.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                          color: colors.body,
                        ),
                  ),
                ),
                const SizedBox(height: 16),
                SourceLink(label: 'View source page', url: item.url, name: item.name),
              ],
            ),
          );
          if (sideBySide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: ProductPhoto(
                    url: item.imageUrl,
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
                    url: item.imageUrl,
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
