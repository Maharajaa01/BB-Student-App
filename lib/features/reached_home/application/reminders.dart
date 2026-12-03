import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../settings/application/locale.dart';
import '../data/reached_home_models.dart';

final reminderSchedulerProvider = Provider<ReminderScheduler>(ReminderScheduler.new);

/// Keeps one "Has {name} reached home?" reminder per child per day in step
/// with the server's state.
class ReminderScheduler {
  ReminderScheduler(this._ref);

  final Ref _ref;

  Future<void> sync({
    required String student,
    required String? childName,
    required ReachedHomeState state,
  }) async {
    final notifications = _ref.read(notificationsProvider);
    final enabled = _ref.read(appPrefsProvider).notificationsOn;
    final remindAt = state.remindAt;

    final wanted = enabled &&
        state.kind.awaitingConfirm &&
        remindAt != null &&
        remindAt.isAfter(DateTime.now());

    if (!wanted) {
      await notifications.cancelReachedHome(student, state.dateKey);
      return;
    }

    final s = _ref.read(stringsProvider);
    final name = Fmt.firstName(childName).isEmpty ? s.yourChild : Fmt.firstName(childName);
    await notifications.scheduleReachedHome(
      student: student,
      dateKey: state.dateKey,
      remindAt: remindAt,
      title: s.reminderTitle(name),
      body: s.reminderBody,
      channelName: s.reminderChannelName,
    );
  }
}
