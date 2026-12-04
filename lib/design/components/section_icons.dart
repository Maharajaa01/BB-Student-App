import 'package:material_ui/material_ui.dart';

import '../../core/widgets/context_ext.dart';
import '../theme/app_tokens.dart';
import 'press_scale.dart';
import 'surfaces.dart';

/// One area of the app as an icon: its name, glyph and colour.
class SectionItem {
  const SectionItem(this.label, this.icon, this.hue);

  final String label;
  final IconData icon;
  final Color hue;
}

/// A row of coloured section icons, all visible at once (no scrolling).
///
/// With [selected] it is a switcher (Academics): that icon fills with its
/// colour. Without, every icon is a shortcut (Home).
class SectionIconRow extends StatelessWidget {
  const SectionIconRow({super.key, required this.items, required this.onTap, this.selected});

  final List<SectionItem> items;
  final ValueChanged<int> onTap;
  final int? selected;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(6),
      radius: Radii.lg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labelStyle = _sharedLabelStyle(context, constraints.maxWidth / items.length - 6);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _SectionIcon(
                    item: items[i],
                    selected: i == selected,
                    labelStyle: labelStyle,
                    tabHint: selected == null
                        ? null
                        : MaterialLocalizations.of(context).tabLabel(tabIndex: i + 1, tabCount: items.length),
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// One label size for every icon, small enough for the longest label, so
  /// "Performance" is not drawn smaller than "Tests". Never below 82%: one
  /// very long word (large text, Tamil) then shrinks on its own instead.
  TextStyle _sharedLabelStyle(BuildContext context, double room) {
    final base = context.text.labelMedium!.copyWith(fontWeight: FontWeight.w700);
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final item in items) {
      final painter = TextPainter(
        text: TextSpan(text: item.label, style: base),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    final fit = widest > room ? (room / widest).clamp(0.82, 1.0) : 1.0;
    return base.copyWith(fontSize: base.fontSize! * fit);
  }
}

class _SectionIcon extends StatelessWidget {
  const _SectionIcon({
    required this.item,
    required this.selected,
    required this.labelStyle,
    required this.onTap,
    this.tabHint,
  });

  final SectionItem item;
  final bool selected;
  final TextStyle labelStyle;
  final VoidCallback onTap;
  final String? tabHint;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = item.hue;
    // Amber is too light for a white glyph.
    final onHue = hue == p.yellow ? const Color(0xFF231A00) : Colors.white;
    final duration = Motion.of(context, Motion.normal);

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      hint: tabHint,
      excludeSemantics: true,
      child: PressScale(
        scale: 0.94,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.md),
          child: AnimatedContainer(
            duration: duration,
            curve: Motion.standard,
            padding: const EdgeInsets.fromLTRB(2, 10, 2, 8),
            decoration: BoxDecoration(
              color: selected ? p.tint(hue) : Colors.transparent,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: duration,
                  curve: Motion.standard,
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: selected ? hue : p.tint(hue),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: selected && !p.isDark
                        ? [BoxShadow(color: hue.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))]
                        : null,
                  ),
                  child: Icon(item.icon, size: 24, color: selected ? onHue : p.ink(hue)),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    softWrap: false,
                    style: labelStyle.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected ? p.ink(hue) : p.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
