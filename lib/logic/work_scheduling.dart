// Sets and cancels the weekly notifications behind "Working days". One
// reminder becomes one Android notification per chosen weekday. The hooks
// are replaced by fakes in tests, so no test touches the real phone.

import '../data/work_mode.dart';
import 'notification_service.dart';

class WorkScheduling {
  static Future<bool> Function() requestPermission =
      NotificationService.requestPermission;

  static Future<bool> Function({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
  })
  scheduleWeekly = NotificationService.scheduleWeeklyWork;

  static Future<void> Function(int id) cancel = NotificationService.cancel;

  /// Sets [r] on every day in [days]. If any day fails, everything set for
  /// [r] is cancelled again and false is returned.
  static Future<bool> schedule(
    WorkReminder r,
    Set<int> days, {
    required String title,
    required String body,
  }) async {
    for (final d in days) {
      final ok = await scheduleWeekly(
        id: WorkReminder.notificationId(r.slot, d),
        title: title,
        body: body,
        weekday: d,
        hour: r.hour,
        minute: r.minute,
      );
      if (!ok) {
        await cancelReminder(r);
        return false;
      }
    }
    return true;
  }

  /// Cancels [r] on all seven weekdays.
  static Future<void> cancelReminder(WorkReminder r) async {
    for (var d = 1; d <= 7; d++) {
      await cancel(WorkReminder.notificationId(r.slot, d));
    }
  }
}
