import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/context_ext.dart';
import '../../../design/components/section_icons.dart';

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
