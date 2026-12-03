import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/json.dart';
import '../../auth/application/session.dart';
import '../data/staff_models.dart';

/// Standards, batches and today's classes.
final staffOptionsProvider = FutureProvider<StaffOptions>((ref) async {
  final session = ref.watch(sessionProvider);
  if (!session.signedIn || !session.isStaff) throw const ApiException(ApiErrorKind.unauthorized);
  return StaffOptions.fromJson(J.of(await ref.read(apiClientProvider).get(Endpoints.staffOptions)));
});

/// The standard + batch the board shows; remembered across launches.
class StaffClass {
  const StaffClass(this.standard, this.batch);

  final String? standard;
  final String? batch;

  bool get isComplete => standard != null && batch != null;
}

final staffClassProvider = NotifierProvider<StaffClassNotifier, StaffClass>(StaffClassNotifier.new);

class StaffClassNotifier extends Notifier<StaffClass> {
  @override
  StaffClass build() {
    ref.watch(sessionProvider.select((s) => s.signedIn));
    final prefs = ref.read(appPrefsProvider);
    return StaffClass(prefs.staffStandard, prefs.staffBatch);
  }

  Future<void> set({String? standard, String? batch}) async {
    state = StaffClass(standard ?? state.standard, batch ?? state.batch);
    if (state.isComplete) await ref.read(appPrefsProvider).setStaffClass(state.standard!, state.batch!);
  }
}

/// The day the board shows (IST calendar day). Today unless staff look back.
final staffDateProvider = NotifierProvider<StaffDateNotifier, DateTime>(StaffDateNotifier.new);

class StaffDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => Ist.today();

  void set(DateTime day) => state = DateTime(day.year, day.month, day.day);
}

/// The board for the chosen class and day, plus the Start / End actions.
/// Null data means no class is chosen yet.
final staffBoardProvider = AsyncNotifierProvider<StaffBoardNotifier, StaffBoard?>(StaffBoardNotifier.new);

class StaffBoardNotifier extends AsyncNotifier<StaffBoard?> {
  @override
  Future<StaffBoard?> build() async {
    final session = ref.watch(sessionProvider);
    if (!session.signedIn || !session.isStaff) return null;
    final selection = ref.watch(staffClassProvider);
    final day = ref.watch(staffDateProvider);
    if (!selection.isComplete) return null;
    return _fetch(selection, day);
  }

  Future<StaffBoard> _fetch(StaffClass c, DateTime day) async => StaffBoard.fromJson(
    J.of(
      await ref
          .read(apiClientProvider)
          .get(Endpoints.staffBoard, query: {'standard': c.standard, 'batch': c.batch, 'date': Ist.dateKey(day)}),
    ),
  );

  /// Reloads in place: the current board stays on screen while it runs, and
  /// a failed background refresh keeps it rather than showing an error.
  Future<void> refresh({bool quiet = false}) async {
    final c = ref.read(staffClassProvider);
    if (!c.isComplete) return;
    try {
      final board = await _fetch(c, ref.read(staffDateProvider));
      if (ref.mounted) state = AsyncData(board);
    } catch (e, st) {
      if (!quiet && ref.mounted && state.value == null) state = AsyncError(e, st);
      if (!quiet) rethrow;
    }
  }

  Future<void> startClass() => _act(Endpoints.staffStartClass);

  Future<void> endClass() => _act(Endpoints.staffEndClass);

  /// The server answers Start / End with the fresh board.
  Future<void> _act(String endpoint) async {
    final c = ref.read(staffClassProvider);
    if (!c.isComplete) return;
    final json = await ref.read(apiClientProvider).post(endpoint, body: {'standard': c.standard, 'batch': c.batch});
    if (ref.mounted) state = AsyncData(StaffBoard.fromJson(J.of(json)));
    ref.invalidate(staffOptionsProvider);
  }
}
