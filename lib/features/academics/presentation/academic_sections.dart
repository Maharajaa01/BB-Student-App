import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/section_icons.dart';
import '../../../design/components/surfaces.dart';
import '../application/academics_tab.dart';

/// The five Academics sections as icons, in [AcademicsTab] order. The same
/// icons and colours as Home's cards, so each area looks the same everywhere.
List<SectionItem> academicSections(BuildContext context) {
  final l = context.l10n;
  final p = context.palette;
  return [
    SectionItem(l.attendance, Icons.event_available_rounded, p.blue),
    SectionItem(l.performance, Icons.insights_rounded, p.yellow),
    SectionItem(l.tests, Icons.edit_note_rounded, p.purple),
    SectionItem(l.behaviour, Icons.emoji_emotions_rounded, p.green),
    SectionItem(l.discipline, Icons.gavel_rounded, p.orange),
  ];
}

/// The top of an Academics page: the section's icon in its colour and its
/// name, so each tab says at a glance which area it is.
class AcademicsSectionTitle extends StatelessWidget {
  const AcademicsSectionTitle({super.key, required this.tab});

  final AcademicsTab tab;

  @override
  Widget build(BuildContext context) {
    final item = academicSections(context)[tab.index];
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm, bottom: Spacing.xs),
      child: Row(
        children: [
          IconBadge(icon: item.icon, hue: item.hue, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(item.label, style: context.text.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }
}
