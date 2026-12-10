import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/highlight.dart';

/// "You have not checked on your child for N days": shown on Home when the
/// parent comes back after a week or more away.
///
/// Drawn as a page of the exercise book with the teacher's red-pen margin:
/// the one note the academy really wants read. Returns true when the parent
/// chose to look at today's update.
Future<bool> showAwayReminder(BuildContext context, {required int days, String? childName}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _AwayReminderDialog(days: days, childName: childName),
  );
  return result ?? false;
}

class _AwayReminderDialog extends StatelessWidget {
  const _AwayReminderDialog({required this.days, this.childName});

  final int days;
  final String? childName;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final text = context.text;
    final name = childName ?? l.awayYourChild;

    return Dialog(
      clipBehavior: Clip.antiAlias,
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      child: CustomPaint(
        painter: _RuledPage(rule: p.hairline, margin: p.red),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_marginX + Spacing.md, Spacing.lg, Spacing.lg, Spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.awayEyebrow.toUpperCase(),
                style: text.labelMedium?.copyWith(color: p.red, fontWeight: FontWeight.w700, letterSpacing: 1.2),
              ),
              const SizedBox(height: Spacing.sm),
              Highlight(
                child: Text(
                  l.awayDays(days),
                  style: text.headlineMedium?.copyWith(
                    fontFamily: Fonts.display,
                    fontWeight: FontWeight.w800,
                    color: p.isDark ? p.onHighlighter : p.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l.awayTitle(name),
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: p.textPrimary),
              ),
              const SizedBox(height: Spacing.sm),
              Text(l.awayBody(name), style: text.bodyMedium?.copyWith(color: p.textSecondary, height: 1.45)),
              const SizedBox(height: Spacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l.awayCheckNow),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l.awayLater),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _marginX = 28.0;

/// Faint ruled lines with a red margin rule, like a page of the book.
class _RuledPage extends CustomPainter {
  const _RuledPage({required this.rule, required this.margin});

  final Color rule;
  final Color margin;

  @override
  void paint(Canvas canvas, Size size) {
    final lines = Paint()
      ..color = rule.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var y = 34.0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), lines);
    }
    final red = Paint()
      ..color = margin.withValues(alpha: 0.75)
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(_marginX, 0), Offset(_marginX, size.height), red);
  }

  @override
  bool shouldRepaint(_RuledPage old) => old.rule != rule || old.margin != margin;
}
