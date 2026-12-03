import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/data/child.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/utils/version.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../academics/application/academics_tab.dart';
import '../../auth/application/app_config.dart';
import '../../reached_home/presentation/confirm_flow.dart';
import '../../reached_home/presentation/reached_home_card.dart';
import '../../splash/presentation/blocking_screens.dart';
import '../application/children.dart';
import '../application/dashboard.dart';
import '../data/dashboard_models.dart';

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
      _Greeting(name: ref.watch(parentNameProvider)),
      const SizedBox(height: Spacing.md),
      const ChildSwitcher(),
      const _UpdateBanner(),
    ];

    if (child == null) {
      // Children not loaded yet, failed, or none on this number.
      final List<Widget> body;
      if (children.hasValue) {
        body = [EmptyState(message: l.noChildren, icon: Icons.family_restroom_rounded)];
      } else if (children.hasError) {
        body = [ErrorState(error: children.error, onRetry: _refresh)];
      } else {
        body = [const ShimmerLoader(blocks: [210, 120, 120])];
      }
      return SafeArea(
        bottom: false,
        child: RefreshIndicator.adaptive(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.all(Spacing.screen),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [...header, ...body],
          ),
        ),
      );
    }

    final dashboard = ref.watch(dashboardProvider(child.id));
    return SafeArea(
      bottom: false,
      child: CachedBody<Dashboard>(
        value: dashboard,
        onRefresh: _refresh,
        header: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: header),
        loading: const ShimmerLoader(blocks: [210, 120, 120]),
        builder: (context, data) => _dashboard(context, child, data),
      ),
    );
  }

  List<Widget> _dashboard(BuildContext context, Child child, Dashboard d) {
    final l = context.l10n;
    final rh = d.reachedHome;
    final busy = ref.watch(confirmingProvider).contains(child.id);
    return [
      if (rh != null)
        ReachedHomeCard(
          state: rh,
          childName: child.firstName,
          busy: busy,
          onConfirm: () => confirmReachedHome(context, ref, child: child, state: rh),
          onHistory: () => context.push(Routes.history),
          onOpened: () => ref.read(dashboardProvider(child.id).notifier).refresh(),
        ),
      if (!d.homeLocationSet) ...[
        const SizedBox(height: Spacing.md),
        AppCard(
          onTap: () => context.push(Routes.homeLocation),
          child: Row(
            children: [
              const Icon(Icons.add_location_alt_outlined),
              const SizedBox(width: 12),
              Expanded(child: Text(l.setHomeBanner(child.firstName), style: context.text.bodyMedium)),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
      if (d.todayAttendance != null) ...[
        const SizedBox(height: Spacing.md),
        _TodayLine(status: d.todayAttendance!, remarks: d.todayRemarks),
      ],
      const SizedBox(height: Spacing.md),
      _StatGrid(dashboard: d),
      if (d.discipline.needsAttention) ...[
        const SizedBox(height: Spacing.md),
        AppCard(
          color: StyleColors.fromContext(context, StatusStyle.warning).background,
          borderColor: BrandColors.warning.withValues(alpha: 0.4),
          onTap: () => _openAcademics(context, ref, AcademicsTab.discipline),
          child: Row(
            children: [
              const Icon(Icons.flag_rounded, color: BrandColors.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.mistakesThisMonth(d.discipline.mistakesThisMonth),
                  style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
    ];
  }
}

void _openAcademics(BuildContext context, WidgetRef ref, AcademicsTab tab) {
  ref.read(academicsTabProvider.notifier).set(tab);
  context.go(Routes.academics);
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hour = Ist.now().hour;
    final first = Fmt.firstName(name);
    final greeting = hour < 12 ? l.goodMorning : (hour < 17 ? l.goodAfternoon : l.goodEvening);
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm),
      child: Semantics(
        header: true,
        child: Text(
          first.isEmpty ? greeting : l.greetingWithName(greeting, first),
          style: context.text.headlineMedium,
        ),
      ),
    );
  }
}

class _TodayLine extends StatelessWidget {
  const _TodayLine({required this.status, this.remarks});

  final String status;
  final String? remarks;

  @override
  Widget build(BuildContext context) {
    final style = switch (status) {
      'Present' => StatusStyle.success,
      'Late' => StatusStyle.warning,
      'Early Outs' => StatusStyle.info,
      'Absent' => StatusStyle.danger,
      _ => StatusStyle.muted,
    };
    return Row(
      children: [
        Text(context.l10n.today, style: context.text.labelLarge),
        const SizedBox(width: 8),
        StatusChip(label: localizedAttendanceStatus(context, status), style: style, dense: true),
        if (remarks != null) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(remarks!, style: context.text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ],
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

class _StatGrid extends ConsumerWidget {
  const _StatGrid({required this.dashboard});

  final Dashboard dashboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final att = dashboard.attendance;
    final fees = dashboard.fees;
    final test = dashboard.latestTest;
    final beh = dashboard.behaviour;

    final attendance = StatCard(
      icon: Icons.event_available_rounded,
      label: l.attendance,
      value: Fmt.percent(att?.percentage),
      chip: att?.band?.label == null
          ? null
          : StatusChip(label: att!.band!.label!, style: bandStyle(att.band!.key), dense: true),
      subtitle: att?.workingDays == null ? null : l.daysPresentOf(att!.present ?? 0, att.workingDays!),
      onTap: () => _openAcademics(context, ref, AcademicsTab.attendance),
    );

    final hasDue = (fees?.dueNow ?? 0) > 0;
    final feesCard = StatCard(
      icon: Icons.account_balance_wallet_outlined,
      label: l.feesDueNow,
      value: hasDue ? Fmt.money(fees!.dueNow) : l.allPaid,
      valueColor: hasDue ? BrandColors.danger : BrandColors.success,
      chip: (fees?.overdueMonths ?? 0) > 0
          ? StatusChip(label: l.monthsOverdue(fees!.overdueMonths), style: StatusStyle.danger, dense: true)
          : null,
      subtitle: fees?.nextDue == null
          ? null
          : l.nextDueLine(fees!.nextDue!.label ?? '', Fmt.money(fees.nextDue!.amount)),
      onTap: () => context.go(Routes.fees),
    );

    final testCard = StatCard(
      icon: Icons.assignment_outlined,
      label: l.latestTest,
      value: test?.marks ?? (test?.result == null ? '–' : localizedTestResult(context, test!.result!)),
      chip: test?.result == null || test?.marks == null
          ? null
          : StatusChip(label: localizedTestResult(context, test!.result!), style: testResultStyle(test.result), dense: true),
      subtitle: test == null
          ? l.noTestsYet
          : [test.subject, Fmt.shortDate(test.date)].where((s) => s != null && s.isNotEmpty).join(' · '),
      onTap: () => _openAcademics(context, ref, AcademicsTab.tests),
    );

    final behaviourCard = StatCard(
      icon: Icons.emoji_emotions_outlined,
      label: l.behaviour,
      value: Fmt.percent(beh?.goodPercentage),
      subtitle: beh == null ? null : l.goodDaysRemarks(beh.remarks ?? 0),
      onTap: () => _openAcademics(context, ref, AcademicsTab.behaviour),
    );

    Widget row(Widget a, Widget b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Expanded(child: a), const SizedBox(width: Spacing.md), Expanded(child: b)],
          ),
        );

    return Column(
      children: [
        row(attendance, feesCard),
        const SizedBox(height: Spacing.md),
        row(testCard, behaviourCard),
      ],
    );
  }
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
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Row(
          children: [
            const Icon(Icons.system_update_rounded),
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
    );
  }
}
