import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/data/child.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/version.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/highlight.dart';
import '../../../design/components/press_scale.dart';
import '../../../design/components/section_icons.dart';
import '../../../design/components/surfaces.dart';
import '../../academics/application/academics_tab.dart';
import '../../academics/presentation/academic_sections.dart';
import '../../academics/application/academics_providers.dart';
import '../../auth/application/app_config.dart';
import '../../homework/presentation/homework_home_card.dart';
import '../../reached_home/data/reached_home_models.dart';
import '../../reached_home/presentation/confirm_flow.dart';
import '../../reached_home/presentation/reached_home_card.dart';
import '../../splash/presentation/blocking_screens.dart';
import '../application/children.dart';
import '../application/dashboard.dart';
import '../data/dashboard_models.dart';
import 'birthday.dart';
import 'day_register.dart';
import '../../rank/presentation/rank_screen.dart' show RankTeaserCard;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

  /// `student@date` keys already celebrated since the app was opened, so the
  /// poppers play once per launch, not on every return to Home.
  static final Set<String> _celebrated = {};

  @override
  void initState() {
    super.initState();
    // Evening: the Reached Home card must be current when the parent comes back.
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _maybeCelebrate(List<Child> kids, DateTime today, String names) {
    final keys = [for (final c in kids) '${c.id}@${Ist.monthKey(today)}-${today.day}'];
    if (keys.isEmpty || keys.every(_celebrated.contains)) return;
    _celebrated.addAll(keys);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showBirthdayCelebration(context, names: names);
    });
  }

  Future<void> _refresh() async {
    final child = ref.read(selectedChildProvider);
    await Future.wait([
      ref.read(childrenProvider.notifier).refresh(),
      if (child != null) ref.read(dashboardProvider(child.id).notifier).refresh(),
      if (child != null) ref.read(homeworkProvider((student: child.id, month: null)).notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final children = ref.watch(childrenProvider);
    final child = ref.watch(selectedChildProvider);
    final l = context.l10n;

    // Birthday: a banner on Home all day, and the poppers once per launch.
    final today = Ist.today();
    final birthdayKids = [
      for (final c in ref.watch(childListProvider))
        if (c.isBirthdayOn(today)) c,
    ];
    final birthdayNames = joinBirthdayNames([for (final c in birthdayKids) tidyName(c.firstName)]);
    _maybeCelebrate(birthdayKids, today, birthdayNames);

    final header = <Widget>[
      Entrance(child: _HomeHero(parentName: ref.watch(parentNameProvider))),
      const SizedBox(height: Spacing.md),
      if (birthdayKids.isNotEmpty) ...[
        Entrance(
          index: 1,
          child: BirthdayBanner(
            names: birthdayNames,
            onTap: () => showBirthdayCelebration(context, names: birthdayNames),
          ),
        ),
        const SizedBox(height: 12),
      ],
      const _UpdateBanner(),
    ];

    if (child == null) {
      // Children not loaded yet, failed, or none on this number.
      final List<Widget> body;
      if (children.hasValue) {
        body = [
          Entrance(
            index: 2,
            child: EmptyState(message: l.noChildren, icon: Icons.family_restroom_rounded),
          ),
        ];
      } else if (children.hasError) {
        body = [ErrorState(error: children.error, onRetry: _refresh)];
      } else {
        body = [
          const ShimmerLoader(blocks: [230, 96, 150]),
        ];
      }
      return SafeArea(
        bottom: false,
        child: _Constrained(
          child: RefreshIndicator.adaptive(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(Spacing.screen),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [...header, ...body],
            ),
          ),
        ),
      );
    }

    final dashboard = ref.watch(dashboardProvider(child.id));
    return SafeArea(
      bottom: false,
      child: _Constrained(
        child: CachedBody<Dashboard>(
          value: dashboard,
          onRefresh: _refresh,
          header: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: header),
          loading: const ShimmerLoader(blocks: [230, 96, 150]),
          builder: (context, data) => [
            // Switching child cross-fades the dashboard; its entrance plays once per child.
            AnimatedSwitcher(
              duration: Motion.of(context, Motion.normal),
              child: KeyedSubtree(
                key: ValueKey(child.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _dashboard(context, child, data),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _dashboard(BuildContext context, Child child, Dashboard d) {
    final l = context.l10n;
    // Show the Reached Home card unless the academy turned it off for this
    // student; an older server may omit the state.
    final rh = d.reachedHome ?? const ReachedHomeState(kind: ReachedHomeKind.unknown);
    final rhOn = (d.student ?? child).reachedHomeEnabled && rh.kind != ReachedHomeKind.disabled;
    final busy = ref.watch(confirmingProvider).contains(child.id);
    final feesDue = (d.fees?.dueNow ?? 0) > 0 ? d.fees : null;
    return [
      if (rhOn) ...[
        Entrance(
          child: ReachedHomeCard(
            state: rh,
            childName: child.firstName,
            busy: busy,
            onConfirm: () => confirmReachedHome(context, ref, child: child, state: rh),
            onHistory: () => context.push(Routes.history),
            onOpened: () => ref.read(dashboardProvider(child.id).notifier).refresh(),
          ),
        ),
        const SizedBox(height: 12),
      ],
      // Fees past their due date: right under Reached Home, so parents see it first.
      if (feesDue != null) ...[
        Entrance(
          index: 1,
          child: _FeeDueBanner(
            childName: child.firstName,
            fees: feesDue,
            today: d.date,
            onTap: () => context.go(Routes.fees),
          ),
        ),
        const SizedBox(height: 12),
      ],
      // A meeting the academy asked for stays here until the parent has met the staff.
      if (d.parentMeetings.isNotEmpty) ...[
        Entrance(
          index: 1,
          child: _ParentMeetingCard(
            childName: child.firstName,
            meetings: d.parentMeetings,
            onTap: () => _openAcademics(
              context,
              ref,
              d.parentMeetings.first.kind == ParentMeetingKind.attendance
                  ? AcademicsTab.attendance
                  : AcademicsTab.discipline,
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
      // Holidays the academy has announced, today and the weeks ahead.
      if (d.holidays.isNotEmpty) ...[
        Entrance(
          index: 1,
          child: _HolidayCard(childName: child.firstName, holidays: d.holidays),
        ),
        const SizedBox(height: 12),
      ],
      // Homework still to do: the daily question parents ask, high on the page.
      Entrance(
        index: 1,
        child: HomeworkHomeCard(
          student: child.id,
          childName: child.firstName,
          onOpen: () => _openAcademics(context, ref, AcademicsTab.homework),
        ),
      ),
      // Class rank right under Reached Home: the week's standing at a glance.
      Entrance(index: 1, child: RankTeaserCard(student: child.id)),
      // The home pin only matters for Reached Home.
      if (rhOn && !d.homeLocationSet) ...[
        const SizedBox(height: 12),
        Entrance(
          index: 1,
          child: _SetHomeBanner(text: l.setHomeBanner(child.firstName), onTap: () => context.push(Routes.homeLocation)),
        ),
      ],
      DayRegister(
        firstIndex: 2,
        entries: registerEntries(
          context,
          d,
          attendanceStatus: (s) => localizedAttendanceStatus(context, s),
          testResult: (r) => localizedTestResult(context, r),
          openFees: () => context.go(Routes.fees),
          openAttendance: () => _openAcademics(context, ref, AcademicsTab.attendance),
          openTests: () => _openAcademics(context, ref, AcademicsTab.tests),
          openBehaviour: () => _openAcademics(context, ref, AcademicsTab.behaviour),
          openDiscipline: () => _openAcademics(context, ref, AcademicsTab.discipline),
          feesDueShownAbove: feesDue != null,
        ),
        // Every Academics section one tap away, with the same icons as there.
        between: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeading(l.exploreSections),
            _ExploreTiles(
              items: academicSections(context),
              onTap: (i) => _openAcademics(context, ref, AcademicsTab.values[i]),
            ),
          ],
        ),
      ),
    ];
  }
}

/// Keeps content to a readable width on tablets and the web.
class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
        child: child,
      ),
    );
  }
}

void _openAcademics(BuildContext context, WidgetRef ref, AcademicsTab tab) {
  ref.read(academicsTabProvider.notifier).set(tab);
  context.go(Routes.academics);
}

/// The top of Home: a page of the exercise book written in royal-blue ink,
/// faint rules and the red margin showing through, the sun or the moon in
/// the logo's yellow. On it, the date, a large greeting, and the student
/// switcher. Settings sits in the corner.
class _HomeHero extends ConsumerWidget {
  const _HomeHero({required this.parentName});

  final String? parentName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.palette;
    final children = ref.watch(childListProvider);
    final child = ref.watch(selectedChildProvider);
    final now = Ist.now();
    final hour = now.hour;
    final evening = hour >= 17 || hour < 5;
    final first = tidyName(Fmt.firstName(parentName));
    final greeting = hour < 12 ? l.goodMorning : (hour < 17 ? l.goodAfternoon : l.goodEvening);
    final childName = child == null ? null : tidyName(child.firstName);
    final subtitle = children.length > 1 || childName == null || childName.isEmpty
        ? l.heroSubtitleAll
        : l.heroSubtitle(childName);
    final colors = p.inkGradient;
    const onHero = Colors.white;
    final shape = BorderRadius.circular(Radii.hero);

    return Container(
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
          stops: const [0, 0.55, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: CustomPaint(
          painter: _HeroArtPainter(evening: evening, sun: p.highlighter),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: _Glass(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        radius: Radii.pill,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 14, color: onHero),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                Fmt.weekdayDate(now),
                                style: context.text.labelLarge?.copyWith(color: onHero),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    PressScale(
                      scale: 0.9,
                      child: IconButton(
                        tooltip: l.settings,
                        onPressed: () => context.push(Routes.settings),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                          hoverColor: Colors.white.withValues(alpha: 0.12),
                          focusColor: Colors.white.withValues(alpha: 0.24),
                        ),
                        icon: const Icon(Icons.settings_rounded, color: onHero, size: 22),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Semantics(
                  header: true,
                  child: Text(
                    first.isEmpty ? greeting : l.greetingWithName(greeting, first),
                    style: context.text.displaySmall?.copyWith(color: onHero, height: 1.05),
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: Motion.of(context, Motion.normal),
                  child: Text(
                    subtitle,
                    key: ValueKey(subtitle),
                    style: context.text.bodyMedium?.copyWith(color: onHero.withValues(alpha: 0.86)),
                  ),
                ),
                if (child != null && children.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _HeroSwitcher(children: children, selected: child),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Frosted white on the hero: chips, the date, the single-child card.
class _Glass extends StatelessWidget {
  const _Glass({required this.child, this.padding = const EdgeInsets.all(10), this.radius = Radii.lg});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
      ),
      child: child,
    );
  }
}

/// Whose day it is, inside the hero. One child: a frosted card with photo,
/// name and class. More: a row of pills, the chosen one solid white.
class _HeroSwitcher extends ConsumerWidget {
  const _HeroSwitcher({required this.children, required this.selected});

  final List<Child> children;
  final Child selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (children.length == 1) {
      return Semantics(
        label: context.l10n.childHeaderSemantics(tidyName(selected.displayName), selected.classLine),
        excludeSemantics: true,
        child: _Glass(
          child: Row(
            children: [
              _AvatarRing(child: ChildAvatar(child: selected, size: 42)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tidyName(selected.displayName),
                      style: context.text.titleMedium?.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (selected.classLine.isNotEmpty)
                      Text(
                        selected.classLine,
                        style: context.text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.82)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const Icon(Icons.verified_rounded, color: Colors.white, size: 20),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: Spacing.sm),
        itemBuilder: (context, i) {
          final c = children[i];
          final isSelected = c.id == selected.id;
          return _HeroChip(
            child: c,
            selected: isSelected,
            onTap: () {
              if (!isSelected) HapticFeedback.selectionClick();
              ref.read(selectedChildIdProvider.notifier).select(c.id);
            },
          );
        },
      ),
    );
  }
}

class _AvatarRing extends StatelessWidget {
  const _AvatarRing({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: context.palette.highlighter, width: 2),
    ),
    child: child,
  );
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.child, required this.selected, required this.onTap});

  final Child child;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Black on the white pill, white on the frosted ones: both read on the hero.
    const ink = Color(0xFF0B0B0B);
    final fg = selected ? ink : Colors.white;
    final p = context.palette;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15);
    return Semantics(
      selected: selected,
      button: true,
      label: context.l10n.childChipSemantics(tidyName(child.displayName), child.standard ?? ''),
      excludeSemantics: true,
      child: PressScale(
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.normal),
          curve: Motion.standard,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(
              color: selected ? p.highlighter : Colors.white.withValues(alpha: 0.28),
              width: selected ? 1.5 : 1.0,
            ),
            boxShadow: selected
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 12, offset: const Offset(0, 4))]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              hoverColor: Colors.white.withValues(alpha: 0.1),
              focusColor: Colors.white.withValues(alpha: 0.24),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(5, 5, 16, 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ChildAvatar(child: child, size: 40),
                    const SizedBox(width: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tidyName(child.firstName),
                          style: context.text.titleSmall?.copyWith(color: fg),
                          textScaler: scaler,
                        ),
                        if (child.standard != null)
                          Text(
                            child.standard!,
                            style: context.text.labelSmall?.copyWith(color: fg.withValues(alpha: 0.75)),
                            textScaler: scaler,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "PRIYA RAMAN" or "priya raman" -> "Priya Raman". Mixed-case names and
/// other scripts (Tamil) are left exactly as the school wrote them.
String tidyName(String name) {
  final latin = RegExp(r"^[A-Za-z.'-]+$");
  return name
      .trim()
      .split(RegExp(r'\s+'))
      .map((w) {
        if (!latin.hasMatch(w) || (w != w.toUpperCase() && w != w.toLowerCase())) return w;
        return w[0].toUpperCase() + w.substring(1).toLowerCase();
      })
      .join(' ');
}

/// The hero's artwork: the exercise book's ruled lines and red margin rule,
/// faint in the ink, and a sun by day or a crescent moon and stars at night.
class _HeroArtPainter extends CustomPainter {
  const _HeroArtPainter({required this.evening, required this.sun});

  final bool evening;
  final Color sun;

  /// The ruling of a school exercise book, at hero scale.
  static const _rule = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final rule = Paint()
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.09);
    for (var y = _rule * 2; y < h; y += _rule) {
      canvas.drawLine(Offset(0, y), Offset(w, y), rule);
    }
    // The margin: a subtle gold rule just inside the left edge.
    final margin = Paint()
      ..strokeWidth = 1.2
      ..color = sun.withValues(alpha: 0.26);
    canvas.drawLine(const Offset(10, 0), Offset(10, h), margin);
    canvas.drawLine(const Offset(13, 0), Offset(13, h), margin);

    // Sun or moon, beside the settings button.
    final sky = Offset(w - 92, 34);
    if (evening) {
      final moon = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: sky, radius: 13)),
        Path()..addOval(Rect.fromCircle(center: sky + const Offset(6, -5), radius: 11)),
      );
      canvas.drawPath(moon, Paint()..color = sun.withValues(alpha: 0.95));
      _star(canvas, sky + const Offset(-26, 14), 4, sun.withValues(alpha: 0.85));
      _star(canvas, sky + const Offset(22, 22), 3, Colors.white.withValues(alpha: 0.7));
    } else {
      canvas.drawCircle(sky, 11, Paint()..color = sun.withValues(alpha: 0.95));
      final ray = Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = sun.withValues(alpha: 0.75);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        final d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(sky + d * 15, sky + d * 20, ray);
      }
    }
  }

  /// A four-pointed sparkle.
  void _star(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r * 2)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r * 2, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r * 2)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r * 2, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r * 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HeroArtPainter old) => old.evening != evening || old.sun != sun;
}

/// "Please meet the staff": the teacher's red-pen margin down the left edge,
/// one line per meeting still owed. It goes when the staff record the meeting.
class _ParentMeetingCard extends StatelessWidget {
  const _ParentMeetingCard({required this.childName, required this.meetings, required this.onTap});

  final String childName;
  final List<ParentMeeting> meetings;
  final VoidCallback onTap;

  String _line(BuildContext context, ParentMeeting m) {
    final l = context.l10n;
    final month = Fmt.monthKey(m.month);
    if (m.kind == ParentMeetingKind.attendance) return l.parentMeetingAttendance(month, m.count);
    String category(String c) => switch (c) {
          'test' => l.test,
          'study' => l.study,
          'behaviour' => l.behaviour,
          _ => c,
        };
    final list = m.categories.isEmpty
        ? '${m.count}'
        : m.categories.map((c) => l.parentMeetingCategoryCount(c.count, category(c.category))).join(', ');
    return l.parentMeetingMistakes(month, list);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final t = context.text;
    final shape = BorderRadius.circular(Radii.lg);
    final lines = [for (final m in meetings) (text: _line(context, m), meeting: m)];
    final title = l.parentMeetingTitle;
    final body = l.parentMeetingBody(childName);
    return Semantics(
      button: true,
      label: [title, body, ...lines.map((e) => e.text)].join('. '),
      excludeSemantics: true,
      child: PressScale(
        child: ClipRRect(
          borderRadius: shape,
          child: Material(
            color: Color.alphaBlend(p.red.withValues(alpha: p.isDark ? 0.14 : 0.06), p.surface),
            child: InkWell(
              onTap: onTap,
              focusColor: p.red.withValues(alpha: 0.16),
              hoverColor: p.red.withValues(alpha: 0.06),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: p.red.withValues(alpha: 0.30)),
                  borderRadius: shape,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // The red-pen margin rule.
                      Container(width: 4, color: p.red),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              IconBadge(icon: Icons.groups_rounded, hue: p.red, solid: true),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: t.titleSmall?.copyWith(color: p.ink(p.red), fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(body, style: t.bodySmall?.copyWith(color: p.textSecondary)),
                                    const SizedBox(height: 8),
                                    for (final e in lines)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(top: 6, right: 8),
                                              child: Container(
                                                width: 6,
                                                height: 6,
                                                decoration: BoxDecoration(color: p.red, shape: BoxShape.circle),
                                              ),
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    e.text,
                                                    style: t.bodyMedium?.copyWith(color: p.textPrimary),
                                                  ),
                                                  if (e.meeting.informed && e.meeting.informedOn != null)
                                                    Text(
                                                      l.parentMeetingInformed(Fmt.date(e.meeting.informedOn)),
                                                      style: t.bodySmall?.copyWith(color: p.textTertiary),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded, color: p.ink(p.red)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Holidays announced for the child: a calm purple card (the colour Reached
/// Home uses for a holiday), one line per holiday, "Today" in highlighter.
class _HolidayCard extends StatelessWidget {
  const _HolidayCard({required this.childName, required this.holidays});

  final String childName;
  final List<Holiday> holidays;

  String _type(BuildContext context, Holiday h) {
    final l = context.l10n;
    if (h.personal) return l.holidayLeave(childName);
    return switch (h.type) {
      'Rain' => l.holidayTypeRain,
      'Government Holiday' => l.holidayTypeGovernment,
      'School Holiday' => l.holidayTypeSchool,
      'Emergency' => l.holidayTypeEmergency,
      'KPI Meeting' => l.holidayTypeMeeting,
      _ => l.holidayTypeOther,
    };
  }

  String _when(BuildContext context, Holiday h) {
    final l = context.l10n;
    return switch (h.startsIn) {
      <= 0 => l.holidayToday,
      1 => l.holidayTomorrow,
      final n => l.holidayInDays(n),
    };
  }

  String _dates(BuildContext context, Holiday h) {
    if (h.days <= 1) return Fmt.weekdayDate(h.fromDate);
    return '${Fmt.shortDate(h.fromDate)} – ${Fmt.shortDate(h.toDate)} · ${context.l10n.holidayDayCount(h.days)}';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final t = context.text;
    final shape = BorderRadius.circular(Radii.lg);
    final title = l.holidaysTitle;
    final body = l.holidaysBody(childName);
    final rows = [
      for (final h in holidays)
        (
          holiday: h,
          headline: h.reason ?? _type(context, h),
          // The reason already says it: show the type under it only when it adds something.
          type: h.reason == null ? null : _type(context, h),
          when: _when(context, h),
          dates: _dates(context, h),
        ),
    ];
    return Semantics(
      container: true,
      label: [
        title,
        body,
        for (final r in rows) [r.when, r.headline, r.type, r.dates].whereType<String>().join(', '),
      ].join('. '),
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: Color.alphaBlend(p.purple.withValues(alpha: p.isDark ? 0.16 : 0.07), p.surface),
          borderRadius: shape,
          border: Border.all(color: p.purple.withValues(alpha: 0.30)),
        ),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(icon: Icons.event_busy_rounded, hue: p.purple, solid: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.titleSmall?.copyWith(color: p.ink(p.purple), fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(body, style: t.bodySmall?.copyWith(color: p.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            for (final (i, r) in rows.indexed) ...[
              if (i > 0) Divider(height: 1, color: p.purple.withValues(alpha: 0.16)),
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 10 : 8, bottom: i == rows.length - 1 ? 0 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.headline,
                            style: t.bodyMedium?.copyWith(color: p.textPrimary, fontWeight: FontWeight.w600),
                          ),
                          if (r.type != null) Text(r.type!, style: t.bodySmall?.copyWith(color: p.textSecondary)),
                          Text(r.dates, style: t.bodySmall?.copyWith(color: p.textTertiary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (r.holiday.startsIn <= 0)
                      Highlight(
                        child: Text(
                          r.when,
                          style: t.labelMedium?.copyWith(color: p.textPrimary, fontWeight: FontWeight.w700),
                        ),
                      )
                    else
                      Text(
                        r.when,
                        style: t.labelMedium?.copyWith(color: p.ink(p.purple), fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Set your home location": a blue-washed card with a solid pin.
class _SetHomeBanner extends StatelessWidget {
  const _SetHomeBanner({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shape = BorderRadius.circular(Radii.lg);
    return Semantics(
      button: true,
      label: text,
      excludeSemantics: true,
      child: PressScale(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(p.blue.withValues(alpha: p.isDark ? 0.24 : 0.13), p.surface),
                Color.alphaBlend(p.purple.withValues(alpha: p.isDark ? 0.12 : 0.05), p.surface),
              ],
            ),
            border: Border.all(color: p.blue.withValues(alpha: 0.35)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: shape,
              focusColor: p.blue.withValues(alpha: 0.18),
              hoverColor: p.blue.withValues(alpha: 0.07),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                child: Row(
                  children: [
                    IconBadge(icon: Icons.add_location_alt_rounded, hue: p.blue, solid: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(text, style: context.text.bodyMedium?.copyWith(color: p.textPrimary)),
                    ),
                    Icon(Icons.chevron_right_rounded, color: p.ink(p.blue)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The five Academics sections as tiles, three to a row (the last row
/// centred): each on a wash of its colour with a solid icon disc, the labels
/// one shared size. The grid enters with its section, so the tiles do not
/// stagger again.
class _ExploreTiles extends StatelessWidget {
  const _ExploreTiles({required this.items, required this.onTap});

  final List<SectionItem> items;
  final ValueChanged<int> onTap;

  static const _gap = 8.0;
  static const _columns = 3;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
        final labelStyle = _sharedLabelStyle(context, tileWidth - 6);
        final rows = <Widget>[];
        for (var start = 0; start < items.length; start += _columns) {
          final end = (start + _columns).clamp(0, items.length);
          if (rows.isNotEmpty) rows.add(const SizedBox(height: _gap));
          rows.add(
            IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start; i < end; i++) ...[
                    if (i > start) const SizedBox(width: _gap),
                    SizedBox(
                      width: tileWidth,
                      child: _ExploreTile(item: items[i], labelStyle: labelStyle, onTap: () => onTap(i)),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
      },
    );
  }

  /// One label size for every tile, small enough that the longest word of
  /// any label fits on its line (labels wrap to two lines). Never below 80%:
  /// one very long word (large text, Tamil) is then cut instead.
  TextStyle _sharedLabelStyle(BuildContext context, double room) {
    final base = context.text.labelMedium!.copyWith(fontWeight: FontWeight.w700);
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final item in items) {
      for (final word in item.label.split(' ')) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: base),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        if (painter.width > widest) widest = painter.width;
        painter.dispose();
      }
    }
    final fit = widest > room ? (room / widest).clamp(0.8, 1.0) : 1.0;
    return base.copyWith(fontSize: base.fontSize! * fit);
  }
}

class _ExploreTile extends StatelessWidget {
  const _ExploreTile({required this.item, required this.labelStyle, required this.onTap});

  final SectionItem item;
  final TextStyle labelStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = item.hue;
    // Amber is too light for a white glyph.
    final onHue = hue == p.yellow || p.isDark ? const Color(0xFF14102A) : Colors.white;
    // Shortcuts rank below the cards, so their corners are tighter.
    final shape = BorderRadius.circular(Radii.card);
    return Semantics(
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: PressScale(
        scale: 0.93,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: shape,
            color: Color.alphaBlend(hue.withValues(alpha: p.isDark ? 0.14 : 0.08), p.surface),
            border: Border.all(color: hue.withValues(alpha: 0.22)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: shape,
              focusColor: hue.withValues(alpha: 0.2),
              hoverColor: hue.withValues(alpha: 0.08),
              splashColor: hue.withValues(alpha: 0.16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(3, 12, 3, 10),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: hue),
                      child: Icon(item.icon, size: 21, color: onHue),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle.copyWith(color: p.ink(hue)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Server attendance status in the app's language.
String localizedAttendanceStatus(BuildContext context, String status) {
  final l = context.l10n;
  return switch (status) {
    'Present' => l.statusPresent,
    'Absent' => l.statusAbsent,
    'Late' => l.statusLate,
    'Early Outs' => l.statusEarlyOut,
    'Holiday' => l.statusHoliday,
    'Discontinued' => l.statusDiscontinued,
    _ => status,
  };
}

String localizedTestResult(BuildContext context, String result) {
  final l = context.l10n;
  return switch (result) {
    'Full Mark' => l.resultFullMark,
    'Pass Mark' => l.resultPass,
    'Fail' => l.resultFail,
    'Not taken' => l.resultNotTaken,
    _ => result,
  };
}

/// "A new version is available", once per version.
class _UpdateBanner extends ConsumerStatefulWidget {
  const _UpdateBanner();

  @override
  ConsumerState<_UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends ConsumerState<_UpdateBanner> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(updateStatusProvider);
    final latest = ref.watch(appConfigProvider).value?.latestVersion;
    final prefs = ref.read(appPrefsProvider);
    if (_hidden || status != UpdateStatus.optional || latest == null || prefs.dismissedUpdateVersion == latest) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Entrance(
        index: 1,
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              IconBadge(icon: Icons.system_update_rounded, hue: context.palette.purple, size: 36),
              const SizedBox(width: 12),
              Expanded(child: Text(l.updateAvailable, style: context.text.bodyMedium)),
              TextButton(onPressed: openStore, child: Text(l.update)),
              IconButton(
                tooltip: l.dismiss,
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  prefs.setDismissedUpdateVersion(latest);
                  setState(() => _hidden = true);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fees whose due date has come: the teacher's red-pen margin, the amount in
/// red ink, how long it has waited, and a way to pay.
class _FeeDueBanner extends StatelessWidget {
  const _FeeDueBanner({required this.childName, required this.fees, required this.onTap, this.today});

  final String childName;
  final FeesCard fees;

  /// The dashboard's date (the academy's today); the phone's IST date if absent.
  final DateTime? today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final due = fees.oldestDue?.dueDate;
    final now = today ?? Ist.wallClock(DateTime.now());
    final days = due == null
        ? 0
        : DateTime(now.year, now.month, now.day).difference(DateTime(due.year, due.month, due.day)).inDays;
    final when = [
      if (due != null) l.feesWasDueOn(Fmt.shortDate(due)),
      if (days > 0) '${l.overdueByDays(days)}.' else if (due != null && days == 0) l.feeDueTodayNote,
    ].join(' ');
    final shape = BorderRadius.circular(Radii.lg);
    return Semantics(
      container: true,
      label: '${l.feeDueBannerTitle(childName)} ${Fmt.money(fees.dueNow)}. $when',
      child: ClipRRect(
        borderRadius: shape,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color.alphaBlend(p.red.withValues(alpha: p.isDark ? 0.18 : 0.08), p.surface),
            border: Border(left: BorderSide(color: p.red, width: 5)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconBadge(icon: Icons.account_balance_wallet_rounded, hue: p.red, solid: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.feeDueBannerTitle(childName), style: context.text.titleSmall),
                            const SizedBox(height: 2),
                            Text(
                              Fmt.money(fees.dueNow),
                              style: context.text.headlineSmall?.copyWith(
                                color: p.ink(p.red),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (when.isNotEmpty) Text(when, style: context.text.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.icon(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(backgroundColor: p.red, foregroundColor: Colors.white),
                    icon: const Icon(Icons.payments_rounded),
                    label: Text(l.payFeesTitle),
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
