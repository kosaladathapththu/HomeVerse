import 'dart:convert';
import 'game.dart';

const reviewReminderAction = 'homeverse-review';
const snoozeReminderAction = 'homeverse-snooze-15';
const reminderActionVersion = 'actions-v1';

/// The payload is account-scoped. Older three-element payloads can still open
/// a review, but only new, matching habit alerts can be snoozed.
class ReminderTap {
  final String owner, key, action;
  final int scheduledMillis;
  final bool supportsActions;
  const ReminderTap(this.owner, this.key, this.scheduledMillis,
      this.action, this.supportsActions);

  static ReminderTap? parse(String? payload, String? actionId) {
    if (payload == null) return null;
    try {
      final data = jsonDecode(payload);
      if (data is! List || (data.length != 3 && data.length != 4) ||
          data[0] is! String || data[1] is! String || data[2] is! int ||
          (data.length == 4 && data[3] != reminderActionVersion)) {
        return null;
      }
      final action = actionId == null || actionId.isEmpty
          ? reviewReminderAction : actionId;
      if (action != reviewReminderAction && action != snoozeReminderAction) {
        return null;
      }
      if (action == snoozeReminderAction &&
          (data.length != 4 || !(data[1] as String).startsWith('habit-'))) {
        return null;
      }
      return ReminderTap(data[0], data[1], data[2], action, data.length == 4);
    } on FormatException {
      return null;
    }
  }
}

/// A notification action must still identify the currently scheduled alert.
/// No marking, reward, or safety confirmation occurs.
DateTime? snoozeReminder(GameState game, ReminderTap tap, String? owner,
    DateTime now) {
  if (owner == null || owner != tap.owner || !tap.supportsActions ||
      tap.action != snoozeReminderAction || !game.notifications ||
      !tap.key.startsWith('habit-')) {
    return null;
  }
  final alert = game.routineAlerts(now)
      .where((a) => a.id == tap.key &&
          a.when.millisecondsSinceEpoch == tap.scheduledMillis &&
          !a.when.isAfter(now)).firstOrNull;
  if (alert == null) return null;
  final task = game.habits.scheduled(game, now).where((r) =>
      'habit-${game.habits.key(r, now)}' == tap.key).firstOrNull;
  if (task == null || game.habits.done(task, now) ||
      game.habits.state(task, now) != 'unknown') {
    return null;
  }
  final later = now.add(const Duration(minutes: 15));
  if (dayKey(later) != dayKey(now) || game.habits.quiet(later)) return null;
  game.habits.deferred[game.habits.key(task, now)] = later.toIso8601String();
  return later;
}
