import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'press_scale.dart';

/// A panel on the paper: surface colour and a hairline, flat by default.
/// Hierarchy comes from the corner radius and from the one ink hero band per
/// screen, not from a shadow under every card. [elevated] adds a single,
/// tight shadow for things that really float (sheets, the hero).
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(Spacing.md),
    this.radius = Radii.lg,
    this.color,
    this.gradient,
    this.borderColor,
    this.elevated = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final bool elevated;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final shape = BorderRadius.circular(radius);
    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) content = InkWell(onTap: onTap, borderRadius: shape, child: content);
    // Ink (ListTiles, InkWells inside) paints on this layer, above the decoration.
    content = Material(type: MaterialType.transparency, child: content);
    Widget box = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? p.surface) : null,
        gradient: gradient,
        borderRadius: shape,
        border: Border.all(color: borderColor ?? p.hairline),
        boxShadow: elevated && !p.isDark ? softShadow(p) : null,
      ),
      child: ClipRRect(borderRadius: shape, child: content),
    );
    if (onTap != null) box = PressScale(child: box);
    return Semantics(label: semanticLabel, button: onTap != null, container: true, child: box);
  }

  static List<BoxShadow> softShadow(AppPalette p) => [
        BoxShadow(color: p.shadow.withValues(alpha: 0.10), blurRadius: 14, offset: const Offset(0, 6)),
      ];
}

/// Rounded square with a tinted fill and a coloured icon: the app's one icon style.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.hue, this.size = 40, this.solid = false});

  final IconData icon;
  final Color hue;
  final double size;

  /// Filled with [hue] and a white icon (for the one thing that matters most).
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: solid ? hue : p.tint(hue),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, size: size * 0.52, color: solid ? Colors.white : p.ink(hue)),
    );
  }
}
