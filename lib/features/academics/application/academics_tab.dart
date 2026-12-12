import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AcademicsTab { attendance, performance, tests, behaviour, discipline, homework }

/// The open Academics sub-tab. Kept when switching child; set by Home's
/// stat cards before jumping to Academics.
final academicsTabProvider = NotifierProvider<AcademicsTabController, AcademicsTab>(AcademicsTabController.new);

class AcademicsTabController extends Notifier<AcademicsTab> {
  @override
  AcademicsTab build() => AcademicsTab.attendance;

  void set(AcademicsTab tab) => state = tab;
}
