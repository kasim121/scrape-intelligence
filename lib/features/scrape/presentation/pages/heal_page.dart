import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:scrape_intelligence/core/config.dart';
import 'package:scrape_intelligence/core/layout/app_layout.dart';
import 'package:scrape_intelligence/core/theme/app_colors.dart';

import '../widgets/atmosphere.dart';

class HealPage extends StatelessWidget {
  const HealPage({super.key});

  static const _before = '''
[
  {
    "product_name": "Aurora Wireless Headphones",
    "price": { "value": 172.4, "currency": "USD" }
  }
]
''';

  static const _after = '''
[
  {
    "product_name": "Aurora Wireless Headphones",
    "price": {
      "value": 172.4,
      "currency": "USD",
      "symbol": "\$"
    },
    "description": "Over-ear wireless headphones with 40 mm drivers, 32 hours of battery, and memory-foam cups that disappear on long sessions. Asoft matte finish keeps fingerprints off and the folding hinge makes them easy to toss in a bag.",
    "image_url": "https://loremflickr.com/800/800/headphones,audio?lock=0011&v=134",
    "rating": 4.1
  }
]
''';

  @override
  Widget build(BuildContext context) {
    final layout = AppLayoutScope.of(context);
    final intro = <Widget>[
      Text(
        'Self-heal proof',
        style: TextStyle(
          fontSize: layout.healTitleSize,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      )
          .animate()
          .fadeIn(duration: 400.ms)
          .slideY(begin: 0.06, curve: Curves.easeOutCubic),
      const SizedBox(height: 8),
      Text(
        'The collector started with two fields. After heal + approve + auto-save, the same Collector ID returned five fields. Nothing in this Flutter app changed.',
        style: TextStyle(height: 1.5, color: context.colors.body),
      ),
      const SizedBox(height: 22),
      const _Step(
        n: '1',
        title: 'Create',
        body:
            'bdata scraper create shopalto product page → ${AppConfig.collectorId}',
      ),
      const _Step(
        n: '2',
        title: 'Run',
        body: 'Only product_name and price came back.',
      ),
      const _Step(
        n: '3',
        title: 'Heal',
        body:
            'Asked Scraper Studio to add description, image_url, and rating in place.',
      ),
      const _Step(
        n: '4',
        title: 'Approve + save',
        body:
            'bdata scraper heal … --auto-approve --auto-save  then completed save_new_template.',
      ),
    ];

    if (layout.useDesktopDash) {
      return Padding(
        padding: layout.pagePadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: layout.desktopRailWidth,
              child: ListView(children: intro),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _JsonPane(
                      title: 'BEFORE  ·  2 fields',
                      json: _before,
                      accent: const Color(0xFFFF8B8B),
                      fill: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _JsonPane(
                      title: 'AFTER  ·  5 fields',
                      json: _after,
                      accent: context.colors.mint,
                      fill: true,
                    ),
                  ),
                ],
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
        ...intro,
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = AppLayout.fromWidth(constraints.maxWidth).healSideBySide;
            final before = _JsonPane(
              title: 'BEFORE  ·  2 fields',
              json: _before,
              accent: const Color(0xFFFF8B8B),
            );
            final after = _JsonPane(
              title: 'AFTER  ·  5 fields',
              json: _after,
              accent: context.colors.mint,
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: before),
                  const SizedBox(width: 12),
                  Expanded(child: after),
                ],
              );
            }
            return Column(children: [before, const SizedBox(height: 12), after]);
          },
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.n,
    required this.title,
    required this.body,
  });

  final String n;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [colors.gold, const Color(0xFFD7A63A)],
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.gold.withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Text(
              n,
              style: TextStyle(
                color: colors.onGold,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GlowPanel(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: TextStyle(
                      color: colors.body,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JsonPane extends StatelessWidget {
  const _JsonPane({
    required this.title,
    required this.json,
    required this.accent,
    this.fill = false,
  });

  final String title;
  final String json;
  final Color accent;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SelectableText(
        json.trim(),
        style: TextStyle(
          fontSize: AppLayoutScope.of(context).isCompact ? 11 : 12,
          height: 1.5,
          fontFamily: 'monospace',
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFFE8EEF4)
              : context.colors.body,
        ),
      ),
    );

    return GlowPanel(
      accent: accent,
      glow: true,
      expand: fill,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                fontFamily: 'monospace',
                color: accent,
              ),
            ),
          ),
          if (fill)
            Expanded(
              child: SingleChildScrollView(child: body),
            )
          else
            body,
        ],
      ),
    );
  }
}
