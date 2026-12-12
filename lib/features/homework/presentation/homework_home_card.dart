import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/ist.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/surfaces.dart';
import '../../academics/application/academics_providers.dart';
import 'homework_page.dart';

/// Home: the child's homework still to do, soonest due first. Shows nothing
/// while loading, on an error (an older server has no homework endpoint), or
/// when nothing is pending, so it never pushes the rest of Home around.
class HomeworkHomeCard extends ConsumerWidget {
  const HomeworkHomeCard({super.key, required this.student, required this.childName, required this.onOpen});

  final String student;
  final String childName;
  final VoidCallback onOpen;

  /// At most this many on Home; the rest are one tap away.
  static const _shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(homeworkProvider((student: student, month: null))).value?.data.upcoming ?? const [];
    if (upcoming.isEmpty) return const SizedBox.shrink();

    final l = context.l10n;
    final p = context.palette;
    final t = context.text;
    final today = Ist.today();
    final more = upcoming.length - _shown;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Color.alphaBlend(p.red.withValues(alpha: p.isDark ? 0.14 : 0.06), p.surface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: p.red.withValues(alpha: 0.28)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconBadge(icon: Icons.menu_book_rounded, hue: p.red, solid: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.homeworkTitle,
                            style: t.titleSmall?.copyWith(color: p.ink(p.red), fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.homeworkPendingFor(upcoming.length, childName),
                            style: t.bodySmall?.copyWith(color: p.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: p.textTertiary),
                  ],
                ),
                for (final h in upcoming.take(_shown)) ...[
                  Divider(height: 1, color: p.red.withValues(alpha: 0.16)),
                  HomeworkTile(item: h, today: today, maxLines: 2, padding: const EdgeInsets.symmetric(vertical: 10)),
                ],
                if (more > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l.homeworkMore(more),
                      style: t.labelMedium?.copyWith(color: p.ink(p.red), fontWeight: FontWeight.w600),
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
