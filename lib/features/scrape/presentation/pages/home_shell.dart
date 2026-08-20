import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:scrape_intelligence/core/layout/app_layout.dart';
import 'package:scrape_intelligence/core/theme/app_colors.dart';

import '../bloc/home/home_cubit.dart';
import '../bloc/theme/theme_cubit.dart';
import '../widgets/atmosphere.dart';
import 'heal_page.dart';
import 'scrape_page.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Atmosphere(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          minimum: const EdgeInsets.only(top: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layout = AppLayout.fromWidth(constraints.maxWidth);
              return AppLayoutScope(
                layout: layout,
                child: BlocBuilder<HomeCubit, int>(
                  builder: (context, index) {
                    return Column(
                      children: [
                        const _BrandHeader(),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 380),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: index == 0
                                ? const ScrapePage(key: ValueKey('scrape'))
                                : const HealPage(key: ValueKey('heal')),
                          ),
                        ),
                        _StudioTabs(
                          index: index,
                          onChanged: context.read<HomeCubit>().selectTab,
                        ),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final layout = AppLayoutScope.of(context);
    final titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          height: 1.35,
          leadingDistribution: TextLeadingDistribution.even,
          fontSize: layout.titleSize,
        );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        layout.headerPadding.left,
        24,
        layout.headerPadding.right,
        12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: layout.brandMarkSize,
            height: layout.brandMarkSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.gold, colors.mint],
              ),
            ),
            child: Icon(
              Icons.hub_outlined,
              color: colors.onGold,
              size: layout.isCompact ? 20 : 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 2),
                  child: Text(
                    'Scrape Intelligence',
                    overflow: TextOverflow.visible,
                    style: titleStyle,
                  ),
                ),
                Text(
                  layout.isCompact
                      ? 'Bright Data Scraper Studio'
                      : 'Into the Scrape-Verse  ·  Bright Data Scraper Studio',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        height: 1.35,
                        color: colors.muted,
                      ),
                ),
              ],
            ),
          ),
          const _ThemeToggle(),
        ],
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    return IconButton(
      key: const ValueKey('theme-toggle'),
      tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
      onPressed: context.read<ThemeCubit>().toggle,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(isDark),
        ),
      ),
    );
  }
}

class _StudioTabs extends StatelessWidget {
  const _StudioTabs({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final layout = AppLayoutScope.of(context);
    return Padding(
      padding: layout.tabPadding,
      child: Align(
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: layout.useDesktopDash ? 560 : double.infinity,
          ),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? colors.deep.withValues(alpha: 0.9)
                  : colors.panel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.line),
              boxShadow: Theme.of(context).brightness == Brightness.dark
                  ? null
                  : [
                      BoxShadow(
                        color: colors.gold.withValues(alpha: 0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
            ),
            child: Row(
              children: [
                _Tab(
                  label: 'Live scrape',
                  icon: Icons.travel_explore_rounded,
                  selected: index == 0,
                  onTap: () => onChanged(0),
                ),
                _Tab(
                  label: 'Self-heal',
                  icon: Icons.auto_fix_high_rounded,
                  selected: index == 1,
                  onTap: () => onChanged(1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedFg = isDark ? colors.gold : colors.onGold;
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? colors.gold.withValues(alpha: 0.16) : colors.gold)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: AppLayoutScope.of(context).isCompact ? 10 : 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? selectedFg : colors.muted,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                            color: selected ? selectedFg : colors.body,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
