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
          minimum: const EdgeInsets.only(top: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layout = AppLayout.fromWidth(constraints.maxWidth);
              return AppLayoutScope(
                layout: layout,
                child: BlocBuilder<HomeCubit, int>(
                  builder: (context, index) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _BrandHeader(),
                        _StudioTabs(
                          index: index,
                          onChanged: context.read<HomeCubit>().selectTab,
                        ),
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
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final layout = AppLayoutScope.of(context);
    final titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          height: 1.15,
          fontSize: layout.titleSize,
        );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        layout.headerPadding.left,
        layout.isCompact ? 8 : 16,
        layout.headerPadding.right,
        4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: layout.brandMarkSize,
            height: layout.brandMarkSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: colors.mint,
            ),
            child: Icon(
              Icons.hub_outlined,
              color: colors.ink,
              size: layout.isCompact ? 20 : 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scrape Intelligence',
                  overflow: TextOverflow.visible,
                  style: titleStyle,
                ),
                const SizedBox(height: 2),
                Text(
                  'Turn any web page into structured data',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        color: colors.body,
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
    final helper = index == 0
        ? 'Pull fresh data from a page right now.'
        : 'Fix a collector that’s missing fields — automatically.';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        layout.tabPadding.left,
        10,
        layout.tabPadding.right,
        4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _ModeChip(
                label: 'Live scrape',
                icon: Icons.search_rounded,
                selected: index == 0,
                onTap: () => onChanged(0),
              ),
              _ModeChip(
                label: 'Self-heal',
                icon: Icons.auto_fix_high_rounded,
                selected: index == 1,
                onTap: () => onChanged(1),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            helper,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.muted,
                  height: 1.35,
                ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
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
    final selectedFg = colors.gold;
    return Material(
      color: selected
          ? colors.gold.withValues(alpha: isDark ? 0.12 : 0.16)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? colors.gold : colors.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? selectedFg : colors.muted,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected ? selectedFg : colors.body,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
