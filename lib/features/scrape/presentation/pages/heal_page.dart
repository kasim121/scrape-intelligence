import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:scrape_intelligence/core/config.dart';
import 'package:scrape_intelligence/core/layout/app_layout.dart';
import 'package:scrape_intelligence/core/theme/app_colors.dart';

import '../widgets/atmosphere.dart';

class HealPage extends StatefulWidget {
  const HealPage({super.key});

  @override
  State<HealPage> createState() => _HealPageState();
}

class _HealPageState extends State<HealPage> {
  var _showJson = false;

  /// Mirrors `assets/sample_run.json` so the heal tab shows the verified payload.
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
    "rating": 4.1,
    "input": {
      "url": "https://shopalto.xyz/product/aurora-wireless-headphones"
    }
  }
]
''';

  static const _fields = <_HealField>[
    _HealField('Product name', before: true, after: true),
    _HealField('Price', before: true, after: true),
    _HealField('Description', before: false, after: true),
    _HealField('Photo', before: false, after: true),
    _HealField('Rating', before: false, after: true),
  ];

  @override
  Widget build(BuildContext context) {
    final layout = AppLayoutScope.of(context);
    final steps = const [
      _HealStep(
        n: '1',
        title: 'Set up the collector',
        body: 'Created a collector for the Aurora product page.',
        detail: AppConfig.collectorId,
      ),
      _HealStep(
        n: '2',
        title: 'First run came back incomplete',
        body: 'Only the name and price were captured.',
        callout:
            'Why: the first template only asked for name and price. Heal added description, photo, and rating. The collector ID never changed.',
      ),
      _HealStep(
        n: '3',
        title: 'Healed it',
        body: 'Asked it to also grab the description, photo, and rating.',
      ),
      _HealStep(
        n: '4',
        title: 'Saved the fix',
        body: 'Confirmed the changes so future runs remember them.',
      ),
    ];

    final timeline = _HealTimeline(steps: steps);
    final changed = _WhatChangedCard(
      fields: _fields,
      showJson: _showJson,
      json: _after,
      fill: layout.useDesktopDash,
      onToggleJson: () => setState(() => _showJson = !_showJson),
    );

    if (layout.useDesktopDash) {
      return Padding(
        padding: layout.pagePadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: layout.desktopRailWidth + 24,
              child: ListView(
                children: [
                  timeline
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.06, curve: Curves.easeOutCubic),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: changed
                  .animate()
                  .fadeIn(delay: 80.ms, duration: 420.ms)
                  .slideY(begin: 0.04, delay: 80.ms),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: layout.pagePadding,
      children: [
        timeline,
        const SizedBox(height: 16),
        changed,
      ],
    );
  }
}

class _HealField {
  const _HealField(this.label, {required this.before, required this.after});

  final String label;
  final bool before;
  final bool after;
}

class _HealStep {
  const _HealStep({
    required this.n,
    required this.title,
    required this.body,
    this.detail,
    this.callout,
  });

  final String n;
  final String title;
  final String body;
  final String? detail;
  final String? callout;
}

class _HealTimeline extends StatelessWidget {
  const _HealTimeline({required this.steps});

  final List<_HealStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _HealStepRow(step: steps[i], last: i == steps.length - 1),
      ],
    );
  }
}

class _HealStepRow extends StatelessWidget {
  const _HealStepRow({required this.step, required this.last});

  final _HealStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.gold.withValues(alpha: 0.18),
                    border: Border.all(color: colors.gold.withValues(alpha: 0.7)),
                  ),
                  child: Text(
                    step.n,
                    style: TextStyle(
                      color: colors.gold,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: colors.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.body,
                    style: TextStyle(
                      color: colors.body,
                      height: 1.45,
                    ),
                  ),
                  if (step.detail != null) ...[
                    const SizedBox(height: 8),
                    SelectableText(
                      step.detail!,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: colors.muted,
                      ),
                    ),
                  ],
                  if (step.callout != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.deep.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.line),
                      ),
                      child: Text(
                        step.callout!,
                        style: TextStyle(
                          color: colors.body,
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhatChangedCard extends StatelessWidget {
  const _WhatChangedCard({
    required this.fields,
    required this.showJson,
    required this.json,
    required this.onToggleJson,
    this.fill = false,
  });

  final List<_HealField> fields;
  final bool showJson;
  final String json;
  final VoidCallback onToggleJson;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final beforeCount = fields.where((field) => field.before).length;
    final afterCount = fields.where((field) => field.after).length;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    final jsonBlock = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.deep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.line),
      ),
      child: SelectableText(
        json.trim(),
        style: TextStyle(
          fontSize: AppLayoutScope.of(context).isCompact ? 11 : 12,
          height: 1.5,
          fontFamily: 'monospace',
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFFE8EEF4)
              : colors.body,
        ),
      ),
    );

    final headerAndFields = <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What changed',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Same collector, before and after the fix.',
                  style: TextStyle(color: colors.muted, height: 1.4),
                ),
              ],
            ),
          ),
          Material(
            color: colors.deep.withValues(alpha: 0.65),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: colors.line),
            ),
            child: InkWell(
              onTap: onToggleJson,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Text(
                  showJson ? 'Hide raw JSON' : 'View raw JSON',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.body,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      if (wide)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _FieldColumn(
                title: 'Before — $beforeCount fields',
                accent: const Color(0xFFE08A8A),
                fields: fields,
                after: false,
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _FieldColumn(
                title: 'After — $afterCount fields',
                accent: colors.mint,
                fields: fields,
                after: true,
              ),
            ),
          ],
        )
      else ...[
        _FieldColumn(
          title: 'Before — $beforeCount fields',
          accent: const Color(0xFFE08A8A),
          fields: fields,
          after: false,
        ),
        const SizedBox(height: 16),
        _FieldColumn(
          title: 'After — $afterCount fields',
          accent: colors.mint,
          fields: fields,
          after: true,
        ),
      ],
    ];

    return GlowPanel(
      expand: fill,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: fill
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...headerAndFields,
                if (showJson) ...[
                  const SizedBox(height: 18),
                  Expanded(
                    child: SingleChildScrollView(
                      primary: false,
                      child: jsonBlock,
                    ),
                  ),
                ],
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...headerAndFields,
                if (showJson) ...[
                  const SizedBox(height: 18),
                  jsonBlock,
                ],
              ],
            ),
    );
  }
}

class _FieldColumn extends StatelessWidget {
  const _FieldColumn({
    required this.title,
    required this.accent,
    required this.fields,
    required this.after,
  });

  final String title;
  final Color accent;
  final List<_HealField> fields;
  final bool after;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final field in fields)
          _FieldRow(
            label: field.label,
            present: after ? field.after : field.before,
            isNew: after && field.after && !field.before,
          ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.present,
    required this.isNew,
  });

  final String label;
  final bool present;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            present ? Icons.check_rounded : Icons.remove_rounded,
            size: 18,
            color: present ? colors.mint : colors.muted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: present ? colors.body : colors.muted,
              ),
            ),
          ),
          if (isNew)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: colors.mint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'NEW',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: colors.mint,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
