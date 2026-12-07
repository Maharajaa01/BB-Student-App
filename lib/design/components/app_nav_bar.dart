import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class AppNavItem {
  const AppNavItem({required this.icon, required this.selectedIcon, required this.label});

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// The bottom tab bar, on paper: the selected tab sits in a pill of the
/// Home hero's fountain-pen ink that slides from tab to tab. Labels always
/// stay on one line (long or large text shrinks to fit), so icons never
/// shift out of line. Four tabs fit at 320 px.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.items, required this.selectedIndex, required this.onSelected});

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Height of the bar above the safe area.
  static const height = 68.0;

  static const _pillWidth = 60.0;
  static const _pillHeight = 34.0;
  static const _pillTop = 8.0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final duration = Motion.of(context, Motion.slow);
    return DecoratedBox(
      // Lifts the bar off the scrolling page without a heavy edge.
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: p.shadow.withValues(alpha: p.isDark ? 0.35 : 0.07),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Material(
        color: p.surface,
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: p.hairline))),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: height,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final tab = constraints.maxWidth / items.length;
                  final pill = _pillWidth.clamp(0.0, tab - 8);
                  return Stack(
                    children: [
                      AnimatedPositionedDirectional(
                        duration: duration,
                        curve: Motion.emphasized,
                        start: tab * selectedIndex + (tab - pill) / 2,
                        top: _pillTop,
                        width: pill,
                        height: _pillHeight,
                        child: _InkPill(palette: p),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < items.length; i++)
                            Expanded(
                              child: _NavButton(
                                item: items[i],
                                selected: i == selectedIndex,
                                onTap: () => onSelected(i),
                                palette: p,
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The selected tab's backdrop: the hero's ink gradient, with a soft pool of
/// the same blue beneath it.
class _InkPill extends StatelessWidget {
  const _InkPill({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final colors = p.isDark
        ? [p.highlighter, const Color(0xFFFFCF40)]
        : const [Color(0xFF0B0B0B), Color(0xFF1F1F23)];
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.pill),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        boxShadow: [
          BoxShadow(
            color: p.highlighter.withValues(alpha: p.isDark ? 0.38 : 0.24),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap, required this.palette});

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final duration = Motion.of(context, Motion.normal);
    final labelColor = selected ? (p.isDark ? p.highlighter : p.textPrimary) : p.textSecondary;
    final selectedIconColor = p.isDark ? p.onHighlighter : p.highlighter;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: Padding(
          padding: const EdgeInsets.only(top: AppNavBar._pillTop),
          child: Column(
            children: [
              SizedBox(
                height: AppNavBar._pillHeight,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: Motion.spring,
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: Tween(begin: 0.7, end: 1.0).animate(animation),
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: Icon(
                      selected ? item.selectedIcon : item.icon,
                      key: ValueKey(selected),
                      color: selected ? selectedIconColor : p.textSecondary,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SizedBox(
                  height: scaler.scale(17),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: Motion.standard,
                      style: Theme.of(context).textTheme.labelMedium!.copyWith(
                            color: labelColor,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            letterSpacing: selected ? 0.1 : 0,
                          ),
                      child: Text(item.label, maxLines: 1, softWrap: false, textScaler: scaler),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
