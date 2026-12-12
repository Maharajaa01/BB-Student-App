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
  const SectionIconRow({super.key, required this.items, required this.onTap, this.selected, this.perRow});

  final List<SectionItem> items;
  final ValueChanged<int> onTap;
  final int? selected;

  /// Icons per row; more items wrap onto further rows. Defaults to all in one row.
  final int? perRow;

  @override
  Widget build(BuildContext context) {
    final columns = (perRow ?? items.length).clamp(1, items.length);
    final rows = (items.length / columns).ceil();
    return AppSurface(
      padding: const EdgeInsets.all(6),
      radius: Radii.lg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = constraints.maxWidth / columns;
          // Small phones (320–360 wide): the condensed cut, a smaller tile and
          // a gap between slots, so "Performance" and "Behaviour" never touch.
          final compact = slot < _compactSlot;
          final gap = compact ? _compactGap : 0.0;
          final labelStyle = _sharedLabelStyle(context, slot - gap * 2 - 4, compact: compact);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var r = 0; r < rows; r++)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var c = 0; c < columns; c++)
                      Expanded(
                        child: r * columns + c < items.length
                            ? Padding(
                                padding: EdgeInsets.symmetric(horizontal: gap),
                                child: _buildIcon(context, r * columns + c, labelStyle, compact),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildIcon(BuildContext context, int i, TextStyle labelStyle, bool compact) => _SectionIcon(
        item: items[i],
        selected: i == selected,
        labelStyle: labelStyle,
        compact: compact,
        tabHint: selected == null
            ? null
            : MaterialLocalizations.of(context).tabLabel(tabIndex: i + 1, tabCount: items.length),
        onTap: () => onTap(i),
      );

  /// Below this slot width the row switches to its compact form.
  static const _compactSlot = 68.0;

  /// Space either side of each slot in the compact form.
  static const _compactGap = 2.0;

  /// One label size for every icon, small enough for the longest word (labels
  /// wrap between words), so "Performance" is not drawn smaller than "Tests". Never below 82% (72% in
  /// the condensed compact cut): one very long word (large text, Tamil) then
  /// shrinks on its own instead.
  TextStyle _sharedLabelStyle(BuildContext context, double room, {required bool compact}) {
    var base = context.text.labelMedium!.copyWith(fontWeight: FontWeight.w700);
    if (compact) base = base.copyWith(fontFamily: Fonts.display, letterSpacing: 0);
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final word in items.expand((item) => item.label.split(' '))) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: base),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    final fit = widest > room ? (room / widest).clamp(compact ? 0.72 : 0.82, 1.0) : 1.0;
    return base.copyWith(fontSize: base.fontSize! * fit);
  }
}

class _SectionIcon extends StatelessWidget {
  const _SectionIcon({
    required this.item,
    required this.selected,
    required this.labelStyle,
    required this.onTap,
    this.compact = false,
    this.tabHint,
  });

  final SectionItem item;
  final bool selected;
  final TextStyle labelStyle;
  final bool compact;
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
            padding: EdgeInsets.fromLTRB(2, compact ? 8 : 10, 2, 8),
            decoration: BoxDecoration(
              color: selected ? p.tint(hue) : Colors.transparent,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: duration,
                  curve: Motion.standard,
                  width: compact ? 40 : 46,
                  height: compact ? 40 : 46,
                  decoration: BoxDecoration(
                    color: selected ? hue : p.tint(hue),
                    borderRadius: BorderRadius.circular(compact ? 13 : 15),
                    boxShadow: selected && !p.isDark
                        ? [BoxShadow(color: hue.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))]
                        : null,
                  ),
                  child: Icon(item.icon, size: compact ? 22 : 24, color: selected ? onHue : p.ink(hue)),
                ),
                const SizedBox(height: 6),
                // Up to two lines: "Attendance / Performance".
                Text(
                  item.label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle.copyWith(
                    height: 1.15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? p.ink(hue) : p.textSecondary,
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
