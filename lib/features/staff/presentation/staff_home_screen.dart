import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/components/surfaces.dart';
import '../../auth/application/session.dart';
import '../../reached_home/data/reached_home_models.dart';
import '../application/staff_providers.dart';
import '../data/staff_models.dart';

/// Staff home: choose a standard + batch, tap Class Started / Class Ended,
/// then watch each student's Reached Home: when they got home, how many
/// minutes after class that took, or that they have not yet.
class StaffHomeScreen extends ConsumerStatefulWidget {
  const StaffHomeScreen({super.key});

  @override
  ConsumerState<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

enum _Filter { all, notReached, reached, absent }

class _StaffHomeScreenState extends ConsumerState<StaffHomeScreen> with WidgetsBindingObserver {
  /// Parents confirm on their own phones; keep the board current while open.
  static const _refreshEvery = Duration(seconds: 30);

  Timer? _poll;
  _Filter _filter = _Filter.all;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _poll = Timer.periodic(_refreshEvery, (_) => _quietRefresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _quietRefresh();
  }

  void _quietRefresh() {
    if (!mounted) return;
    final board = ref.read(staffBoardProvider).value;
    // Only today's board changes on its own.
    if (board == null || !board.isToday) return;
    unawaited(ref.read(staffBoardProvider.notifier).refresh(quiet: true));
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) context.showSnack(done);
    } on ApiException catch (e) {
      if (mounted) context.showSnack(context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _start() =>
      _run(() => ref.read(staffBoardProvider.notifier).startClass(), context.l10n.classStartedSnack);

  Future<void> _end(StaffBoard board) async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.endClassConfirmTitle,
      message: l.endClassConfirmBody(board.standard ?? '', board.batch ?? ''),
      confirmLabel: l.classEndedButton,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(staffBoardProvider.notifier).endClass(), l.classEndedSnack);
  }

  Future<void> _pickDay() async {
    final today = Ist.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: ref.read(staffDateProvider),
      firstDate: today.subtract(const Duration(days: 90)),
      lastDate: today,
      helpText: context.l10n.pickDay,
    );
    if (picked != null) ref.read(staffDateProvider.notifier).set(picked);
  }

  Future<void> _signOut() async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.signOutConfirmTitle,
      message: l.staffLoginSubtitle,
      confirmLabel: l.signOut,
    );
    if (ok) await ref.read(sessionProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final options = ref.watch(staffOptionsProvider);
    final selection = ref.watch(staffClassProvider);
    final day = ref.watch(staffDateProvider);
    final board = ref.watch(staffBoardProvider);
    final name = options.value?.staffName ?? ref.watch(appPrefsProvider).staffName;
    final isToday = day == Ist.today();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.staffBoardTitle),
            if (name != null)
              Text(
                l.staffHello(Fmt.firstName(name)),
                style: context.text.bodySmall?.copyWith(color: context.palette.textSecondary),
              ),
          ],
        ),
        actions: [
          IconButton(tooltip: l.pickDay, onPressed: _pickDay, icon: const Icon(Icons.calendar_month_rounded)),
          IconButton(tooltip: l.signOut, onPressed: _signOut, icon: const Icon(Icons.logout_rounded)),
        ],
      ),
      body: RefreshIndicator.adaptive(
        onRefresh: () async {
          ref.invalidate(staffOptionsProvider);
          try {
            await ref.read(staffBoardProvider.notifier).refresh();
          } on ApiException catch (e) {
            if (context.mounted) context.showSnack(context.errorText(e), error: true);
          }
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                Spacing.screen,
                Spacing.sm,
                Spacing.screen,
                Spacing.xl + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                switch (options) {
                  AsyncValue(value: final o?) => _ClassPicker(options: o, selection: selection),
                  AsyncValue(hasError: true) => ErrorState(
                    error: options.error,
                    onRetry: () => ref.invalidate(staffOptionsProvider),
                  ),
                  _ => const ShimmerLoader(blocks: [64]),
                },
                if (!isToday) ...[
                  const SizedBox(height: Spacing.sm),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      avatar: const Icon(Icons.event_rounded, size: 18),
                      label: Text(Fmt.weekdayDate(day)),
                      onPressed: _pickDay,
                      onDeleted: () => ref.read(staffDateProvider.notifier).set(Ist.today()),
                      deleteButtonTooltipMessage: l.today,
                    ),
                  ),
                ],
                const SizedBox(height: Spacing.md),
                if (!selection.isComplete)
                  EmptyState(message: l.staffChooseClass, icon: Icons.class_outlined)
                else
                  switch (board) {
                    AsyncValue(value: final b?) => _BoardBody(
                      board: b,
                      busy: _busy,
                      filter: _filter,
                      onFilter: (f) => setState(() => _filter = f),
                      onStart: _start,
                      onEnd: () => _end(b),
                    ),
                    AsyncValue(hasError: true) => ErrorState(
                      error: board.error,
                      onRetry: () => ref.invalidate(staffBoardProvider),
                    ),
                    _ => const ShimmerLoader(blocks: [140, 88, 72, 72, 72]),
                  },
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClassPicker extends ConsumerWidget {
  const _ClassPicker({required this.options, required this.selection});

  final StaffOptions options;
  final StaffClass selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final notifier = ref.read(staffClassProvider.notifier);
    // A saved choice that is no longer offered (made inactive) is dropped.
    final standard = options.standards.contains(selection.standard) ? selection.standard : null;
    final batch = options.batches.contains(selection.batch) ? selection.batch : null;

    Widget dropdown(String label, IconData icon, String? value, List<String> items, ValueChanged<String> onChanged) {
      return DropdownButtonFormField<String>(
        key: ValueKey('$label-$value'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 20)),
        items: [
          for (final s in items)
            DropdownMenuItem(
              value: s,
              child: Text(s, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: dropdown(
            l.standardLabel,
            Icons.school_outlined,
            standard,
            options.standards,
            (v) => notifier.set(standard: v),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          flex: 2,
          child: dropdown(l.batchLabel, Icons.groups_2_outlined, batch, options.batches, (v) => notifier.set(batch: v)),
        ),
      ],
    );
  }
}

class _BoardBody extends StatelessWidget {
  const _BoardBody({
    required this.board,
    required this.busy,
    required this.filter,
    required this.onFilter,
    required this.onStart,
    required this.onEnd,
  });

  final StaffBoard board;
  final bool busy;
  final _Filter filter;
  final ValueChanged<_Filter> onFilter;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  bool _matches(BoardStudent s) => switch (filter) {
    _Filter.all => true,
    _Filter.reached => s.reached,
    _Filter.notReached => s.notReached || s.kind == ReachedHomeKind.notYet,
    _Filter.absent => s.isAbsent,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = board.summary;
    final shown = board.students.where(_matches).toList();
    final ended = board.session?.isEnded ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ClassControl(board: board, busy: busy, onStart: onStart, onEnd: onEnd),
        if (ended || board.summary.reached > 0) ...[const SizedBox(height: Spacing.md), _SummaryRow(summary: s)],
        SectionHeader('${board.standard} · ${board.batch}'),
        if (board.students.isEmpty)
          EmptyState(message: l.noStudentsInClass, icon: Icons.person_off_outlined)
        else ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (f, label) in [
                  (_Filter.all, '${l.filterAll} ${s.total}'),
                  (_Filter.notReached, '${l.summaryNotReached} ${s.waiting + s.notYet + s.missed}'),
                  (_Filter.reached, '${l.summaryReached} ${s.reached}'),
                  (_Filter.absent, '${l.statusAbsent} ${s.absent}'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: Spacing.sm),
                    child: ChoiceChip(label: Text(label), selected: filter == f, onSelected: (_) => onFilter(f)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 68),
                  _StudentTile(student: shown[i]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The big card: Class Started / Class Ended and what that means for parents.
class _ClassControl extends StatelessWidget {
  const _ClassControl({required this.board, required this.busy, required this.onStart, required this.onEnd});

  final StaffBoard board;
  final bool busy;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final session = board.session;

    final IconData icon;
    final Color hue;
    final String title;
    Widget? detail;
    String? hint;
    Widget? action;

    Widget button(String label, IconData icon, Color color, VoidCallback onPressed) => FilledButton.icon(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
      ),
      icon: busy
          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
          : Icon(icon),
      label: Text(label),
    );

    if (session == null) {
      icon = Icons.play_circle_outline_rounded;
      hue = p.blue;
      if (board.isToday) {
        title = l.classNotStarted;
        hint = l.classNotStartedHint;
        action = button(l.classStartedButton, Icons.play_arrow_rounded, p.green, onStart);
      } else {
        title = l.noClassRecorded;
      }
    } else if (!session.isEnded) {
      icon = Icons.timelapse_rounded;
      hue = p.orange;
      title = l.classInProgress;
      detail = _Elapsed(startedAt: session.startedAt);
      if (board.isToday) action = button(l.classEndedButton, Icons.stop_rounded, p.red, onEnd);
    } else {
      icon = Icons.task_alt_rounded;
      hue = p.safety;
      title = l.classEndedTitle(Fmt.timeOfInstant(session.endedAt));
      detail = Text(
        [
          l.classRanFor(Fmt.timeOfInstant(session.startedAt), _duration(context, session.durationMinutes ?? 0)),
          if (session.endedBy != null) l.classByStaff(session.endedBy!),
        ].join(' · '),
        style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
      );
      hint = board.isToday ? l.classEndedHint : null;
    }

    return AppSurface(
      padding: const EdgeInsets.all(Spacing.md),
      radius: Radii.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(icon: icon, hue: hue, size: 48),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.text.titleMedium),
                    if (detail != null) ...[const SizedBox(height: 2), detail],
                  ],
                ),
              ),
            ],
          ),
          if (hint != null) ...[
            const SizedBox(height: Spacing.sm),
            Text(hint, style: context.text.bodyMedium?.copyWith(color: p.textSecondary)),
          ],
          if (action != null) ...[const SizedBox(height: Spacing.md), action],
        ],
      ),
    );
  }
}

/// "Started at 4:00 PM · 1 h 12 min", ticking while the class runs.
class _Elapsed extends StatefulWidget {
  const _Elapsed({required this.startedAt});

  final DateTime? startedAt;

  static String text(BuildContext context, DateTime? startedAt) {
    if (startedAt == null) return '';
    final minutes = Ist.clock().difference(startedAt).inMinutes;
    return context.l10n.classStartedAtFor(Fmt.timeOfInstant(startedAt), _duration(context, minutes < 0 ? 0 : minutes));
  }

  @override
  State<_Elapsed> createState() => _ElapsedState();
}

class _ElapsedState extends State<_Elapsed> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
    _Elapsed.text(context, widget.startedAt),
    style: context.text.bodyMedium?.copyWith(color: context.palette.textSecondary),
  );
}

String _duration(BuildContext context, int minutes) {
  final l = context.l10n;
  return minutes >= 60 ? l.durationHoursMinutes(minutes ~/ 60, minutes % 60) : l.minutesShort(minutes);
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary});

  final BoardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final notReached = summary.waiting + summary.notYet + summary.missed;
    return Row(
      children: [
        Expanded(
          child: _Stat(
            value: '${summary.reached}',
            label: l.summaryReached,
            sub: l.summaryOfTotal(summary.expected),
            hue: p.green,
          ),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: _Stat(value: '$notReached', label: l.summaryNotReached, hue: summary.overdue > 0 ? p.red : p.orange),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: _Stat(
            value: summary.averageMinutes == null ? '–' : l.minutesShort(summary.averageMinutes!),
            label: l.summaryAverage,
            hue: p.blue,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.hue, this.sub});

  final String value;
  final String label;
  final String? sub;
  final Color hue;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppSurface(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      radius: Radii.md,
      semanticLabel: [label, value, sub].whereType<String>().join(', '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: context.text.headlineSmall?.copyWith(color: p.ink(hue))),
            ),
            const SizedBox(height: 2),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelMedium),
            if (sub != null)
              Text(
                sub!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(color: p.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({required this.student});

  final BoardStudent student;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final s = student;

    final (Color hue, IconData icon, String line) = switch (s.kind) {
      ReachedHomeKind.confirmed => (
        p.green,
        Icons.home_rounded,
        [
          l.studentReachedAt(Fmt.timeOfInstant(s.confirmedAt)),
          if (s.minutesAfterEnd != null) l.studentTook(s.minutesAfterEnd!),
        ].join(' · '),
      ),
      ReachedHomeKind.overdue => (p.red, Icons.warning_amber_rounded, l.studentOverdue),
      ReachedHomeKind.pending => (p.orange, Icons.directions_walk_rounded, l.studentNotReached),
      ReachedHomeKind.missed => (p.red, Icons.help_outline_rounded, l.studentMissed),
      ReachedHomeKind.notYet => (p.textTertiary, Icons.hourglass_empty_rounded, l.studentWaitingClassEnd),
      _ when s.isAbsent => (p.textTertiary, Icons.event_busy_rounded, l.statusAbsent),
      _ => (p.textTertiary, Icons.remove_circle_outline_rounded, s.message ?? ''),
    };

    final extras = <String>[
      if (s.reached && s.confirmedByRelation != null) l.byRelation(s.confirmedByRelation!),
      if (s.earlyOutTime != null) l.earlyOutAt(Fmt.time(s.earlyOutTime)),
    ];
    final away = s.reached && s.locationCheck == 'Away from home';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 2),
      leading: IconBadge(icon: icon, hue: hue, size: 40),
      title: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(line, style: context.text.bodyMedium?.copyWith(color: p.ink(hue))),
          if (extras.isNotEmpty)
            Text(extras.join(' · '), style: context.text.bodySmall?.copyWith(color: p.textSecondary)),
          if (away || !s.hasApp)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (away) _Tag(text: l.locAway, hue: p.orange),
                  if (!s.hasApp) _Tag(text: l.noAppBadge, hue: p.textSecondary),
                ],
              ),
            ),
        ],
      ),
      trailing: s.contact != null && !s.reached && !s.isAbsent
          ? IconButton(
              tooltip: l.callParent,
              icon: Icon(Icons.call_rounded, color: p.ink(p.green)),
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: s.contact)),
            )
          : null,
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.hue});

  final String text;
  final Color hue;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: p.tint(hue), borderRadius: BorderRadius.circular(Radii.pill)),
      child: Text(text, style: context.text.labelSmall?.copyWith(color: p.ink(hue))),
    );
  }
}
