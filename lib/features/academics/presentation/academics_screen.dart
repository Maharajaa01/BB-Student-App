import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/ist.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/section_icons.dart';
import '../../../design/components/surfaces.dart';
import '../../attendance/presentation/attendance_page.dart';
import '../../behaviour/presentation/behaviour_page.dart';
import '../../discipline/presentation/discipline_page.dart';
import '../../homework/presentation/homework_page.dart';
import '../../home/application/children.dart';
import '../../performance/presentation/performance_page.dart';
import '../../tests/presentation/tests_page.dart';
import '../application/academics_tab.dart';
import 'academic_sections.dart';

/// The month shown on the Academics pages; shared so switching tab or child keeps it.
final academicsMonthProvider = NotifierProvider<AcademicsMonth, String>(AcademicsMonth.new);

class AcademicsMonth extends Notifier<String> {
  @override
  String build() => Ist.currentMonthKey();

  void set(String month) => state = month;
}

class AcademicsScreen extends ConsumerStatefulWidget {
  const AcademicsScreen({super.key});

  @override
  ConsumerState<AcademicsScreen> createState() => _AcademicsScreenState();
}

class _AcademicsScreenState extends ConsumerState<AcademicsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: AcademicsTab.values.length,
    vsync: this,
    initialIndex: ref.read(academicsTabProvider).index,
  );

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) {
        ref.read(academicsTabProvider.notifier).set(AcademicsTab.values[_tabs.index]);
      }
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Home's stat cards pick the sub-tab before switching here.
    ref.listen(academicsTabProvider, (_, tab) {
      if (_tabs.index != tab.index) _tabs.animateTo(tab.index);
    });
    final child = ref.watch(selectedChildProvider);
    final sections = academicSections(context);
    final p = context.palette;

    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
          // Only the student row stays pinned; the title and section icons
          // scroll away so the page's own content gets the screen.
          child: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.md, Spacing.screen, Spacing.md),
                sliver: SliverToBoxAdapter(
                  child: Entrance(
                    child: Row(
                      children: [
                        IconBadge(icon: Icons.school_rounded, hue: p.purple, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(l.tabAcademics, style: context.text.headlineMedium),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                sliver: PinnedHeaderSliver(
                  child: ColoredBox(
                    color: p.background,
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(Spacing.screen, Spacing.xs, Spacing.screen, 0),
                      child: Entrance(index: 1, child: ChildSwitcher()),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(Spacing.screen, Spacing.sm, Spacing.screen, Spacing.xs),
                // Follows the pages while they are swiped: the page nearest
                // the swipe position is the highlighted one.
                sliver: SliverToBoxAdapter(
                  child: Entrance(
                    index: 2,
                    child: ListenableBuilder(
                      listenable: _tabs.animation!,
                      builder: (context, _) => SectionIconRow(
                        items: sections,
                        perRow: 3,
                        selected: _tabs.animation!.value.round().clamp(0, sections.length - 1),
                        onTap: _tabs.animateTo,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            body: child == null
                ? const SizedBox.shrink()
                : TabBarView(
                    controller: _tabs,
                    children: [
                      AttendancePage(student: child.id),
                      PerformancePage(student: child.id),
                      TestsPage(student: child.id),
                      BehaviourPage(student: child.id),
                      DisciplinePage(student: child.id),
                      HomeworkPage(student: child.id),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
