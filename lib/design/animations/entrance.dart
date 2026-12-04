import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Fades and lifts its child in once, [index] steps after its siblings.
///
/// Plays only when first inserted: a pull-to-refresh rebuild keeps the
/// state, so nothing replays. Skipped entirely under reduced motion.
class Entrance extends StatefulWidget {
  const Entrance({super.key, required this.child, this.index = 0, this.offset = 14});

  final Widget child;
  final int index;
  final double offset;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c != null || !Motion.enabled(context)) return;
    final delay = Motion.stagger * widget.index.clamp(0, 8);
    final total = delay + Motion.slow;
    final start = delay.inMicroseconds / total.inMicroseconds;
    _c = AnimationController(vsync: this, duration: total)..forward();
    _curve = CurvedAnimation(
      parent: _c!,
      curve: Interval(start, 1, curve: Motion.standard),
    );
  }

  late Animation<double> _curve;

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_c == null) return widget.child;
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * widget.offset), child: child),
        );
      },
    );
  }
}

/// Wraps each of [children] in an [Entrance], one stagger step apart from
/// [first]. Plain spacers ([SizedBox]) pass through and take no step.
List<Widget> staggered(List<Widget> children, {int first = 0}) {
  var index = first;
  return [
    for (final child in children)
      if (child is SizedBox) child else Entrance(index: index++, child: child),
  ];
}

/// A number that counts up to [value] when first shown and eases to new values.
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, required this.format, this.style});

  final double value;
  final String Function(double v) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: Motion.of(context, Motion.reveal),
      curve: Motion.emphasized,
      builder: (context, v, _) => Text(
        // Land exactly on the real figure, not a rounding of the tween.
        format(v == value ? value : v),
        style: style,
        maxLines: 1,
      ),
    );
  }
}
