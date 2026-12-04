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
import '../../../design/components/press_scale.dart';
import '../../../design/components/section_icons.dart';
import '../../../design/components/surfaces.dart';
import '../../academics/application/academics_tab.dart';
import '../../academics/presentation/academic_sections.dart';
import '../../auth/application/app_config.dart';
import '../../reached_home/data/reached_home_models.dart';
import '../../reached_home/presentation/confirm_flow.dart';
import '../../reached_home/presentation/reached_home_card.dart';
import '../../splash/presentation/blocking_screens.dart';
import '../application/children.dart';
import '../application/dashboard.dart';
import '../data/dashboard_models.dart';
import 'day_register.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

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

  Future<void> _refresh() async {
    final child = ref.read(selectedChildProvider);
    await Future.wait([
      ref.read(childrenProvider.notifier).refresh(),
      if (child != null) ref.read(dashboardProvider(child.id).notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final children = ref.watch(childrenProvider);
    final child = ref.watch(selectedChildProvider);
    final l = context.l10n;

    final header = <Widget>[
      Entrance(
        child: _HomeHero(
          parentName: ref.watch(parentNameProvider),
          childName: child?.firstName,
          manyChildren: ref.watch(childListProvider).length > 1,
        ),
      ),
      const SizedBox(height: Spacing.md),
      const Entrance(index: 1, child: ChildSwitcher()),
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
    final p = context.palette;
    // Always show the Reached Home card; an older server may omit the state.
    final rh = d.reachedHome ?? const ReachedHomeState(kind: ReachedHomeKind.unknown);
    final busy = ref.watch(confirmingProvider).contains(child.id);
    return [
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
      if (!d.homeLocationSet) ...[
        const SizedBox(height: 12),
        Entrance(
          index: 1,
          child: AppCard(
            onTap: () => context.push(Routes.homeLocation),
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                IconBadge(icon: Icons.add_location_alt_rounded, hue: p.blue),
                const SizedBox(width: 12),
                Expanded(child: Text(l.setHomeBanner(child.firstName), style: context.text.bodyMedium)),
                Icon(Icons.chevron_right_rounded, color: p.textTertiary),
              ],
            ),
          ),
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
        ),
        // Every Academics section one tap away, with the same icons as there.
        between: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(2, Spacing.lg, 2, Spacing.sm),
              child: Semantics(header: true, child: Text(l.exploreSections, style: context.text.titleLarge)),
            ),
            SectionIconRow(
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

/// The top of Home, set as type on the paper: the date, a large greeting in
/// the condensed display cut, and whose day this is. The ink band below is
/// the one bold thing on the screen, so this stays quiet.
class _HomeHero extends StatelessWidget {
  const _HomeHero({required this.parentName, required this.childName, required this.manyChildren});

  final String? parentName;
  final String? childName;
  final bool manyChildren;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final now = Ist.now();
    final hour = now.hour;
    final first = Fmt.firstName(parentName);
    final greeting = hour < 12 ? l.goodMorning : (hour < 17 ? l.goodAfternoon : l.goodEvening);
    final subtitle = manyChildren || childName == null || childName!.isEmpty
        ? l.heroSubtitleAll
        : l.heroSubtitle(childName!);

    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fmt.weekdayDate(now), style: context.text.labelLarge?.copyWith(color: p.textSecondary)),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: Text(
                    first.isEmpty ? greeting : l.greetingWithName(greeting, first),
                    style: context.text.displaySmall,
                  ),
                ),
                const SizedBox(height: 6),
                Text(subtitle, style: context.text.bodyMedium?.copyWith(color: p.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: Spacing.sm),
          PressScale(
            scale: 0.9,
            child: IconButton(
              tooltip: l.settings,
              onPressed: () => context.push(Routes.settings),
              style: IconButton.styleFrom(
                backgroundColor: p.surface,
                side: BorderSide(color: p.hairline),
                focusColor: p.tint(p.primary),
              ),
              icon: Icon(Icons.settings_rounded, color: p.textSecondary, size: 22),
            ),
          ),
        ],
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
