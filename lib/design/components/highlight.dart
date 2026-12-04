import 'package:material_ui/material_ui.dart';

import '../../core/widgets/context_ext.dart';

/// The logo's yellow dragged behind a figure like a student's highlighter:
/// covers the lower two thirds of the text, slightly tilted, with uneven ends.
///
/// One per screen, on the figure a parent most needs (minutes to get home,
/// the fee due, the month's attendance). It marks data, never headline words.
class Highlight extends StatelessWidget {
  const Highlight({super.key, required this.child, this.color, this.full = false});

  final Widget child;
  final Color? color;

  /// Cover the whole height. On paper the marker sits on the lower part of
  /// the text; on a dark band the uncovered tops would vanish, so it covers it all.
  final bool full;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return CustomPaint(
      painter: _MarkerPainter(
        color ?? (full ? p.highlighter : p.highlighter.withValues(alpha: p.isDark ? 0.92 : 0.85)),
        top: full ? 0.06 : 0.34,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: full ? 7 : 4, vertical: full ? 1 : 0),
        child: child,
      ),
    );
  }
}

class _MarkerPainter extends CustomPainter {
  const _MarkerPainter(this.color, {required this.top});

  final Color color;

  /// Where the stroke starts, as a fraction of the height.
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height * this.top;
    final bottom = size.height * 0.94;
    // A stroke pulled left to right: a touch higher at the end, the start
    // squarer than the rounded finish.
    final path = Path()
      ..moveTo(1, top + 2)
      ..lineTo(size.width - 3, top - 1)
      ..quadraticBezierTo(size.width + 1, (top + bottom) / 2 - 1, size.width - 2, bottom - 2)
      ..lineTo(2, bottom)
      ..quadraticBezierTo(-1, (top + bottom) / 2 + 1, 1, top + 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkerPainter old) => old.color != color || old.top != top;
}
