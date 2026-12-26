import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:homeverse/main.dart' show GameShell;
import 'package:homeverse/theme.dart';
import 'habit_flow_test.dart' show MemoryStore;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;
import 'package:homeverse/game.dart';
import 'package:homeverse/habits.dart';
import 'package:homeverse/services.dart';
import 'package:homeverse/reminder_actions.dart';

class FakeNotifications extends Fake
    implements FlutterLocalNotificationsPlugin {
  final pending = <int, PendingNotificationRequest>{};
  int scheduled = 0;
  @override
  Future<List<PendingNotificationRequest>>
      pendingNotificationRequests() async => pending.values.toList();
  @override
  Future<void> cancel(int id, {String? tag}) async {
    pending.remove(id);
  }

  @override
  Future<void> cancelAll() async => pending.clear();
  @override
  Future<void> zonedSchedule(int id, String? title, String? body,
      tz.TZDateTime date, NotificationDetails details,
      {required AndroidScheduleMode androidScheduleMode,
      String? payload,
      DateTimeComponents? matchDateTimeComponents}) async {
    scheduled++;
    pending[id] = PendingNotificationRequest(id, title, body, payload);
  }
}

void main() {
  final day = DateTime(2026, 12, 25);
  GameState reload(GameState g) =>
      GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
  late GameState g;
  late Responsibility door;
  setUp(() {
    g = GameState()..notifications = true;
    final room = g.addRoom('Hall', 'Hall');
    door = Responsibility(
        id: 'door',
        name: 'Lock',
        object: 'door',
        routine: 'Leaving home',
        room: room);
    g.habits.definitions.add(door);
    g.dailyEnabled.add('Leaving home');
    g.leavingTimes.addAll([600, 720]);
  });
  test(
      'three unique outside prompts stop after either answer, never confirm safety',
      () {
    final xp = g.xp;
    g.leavingTimes.addAll([510, 800]);
    expect(g.routineAlerts(day).map((a) => a.when.hour), [8, 10, 12]);
    for (final answer in [true, false]) {
      g.answerLeaving(answer, day);
      final saved = reload(g);
      expect(saved.routineAlerts(day), isEmpty);
      expect(saved.routineAlerts(DateTime(2026, 12, 26)), hasLength(3));
      expect(saved.habits.state(door, day), 'unknown');
      expect(saved.xp, xp);
      expect(saved.goingOutside, answer);
    }
  });
  testWidgets(
      'launch and active taps open the right occurrence without confirming it',
      (tester) async {
    final service = ReminderService();
    final c = GameController(MemoryStore(), service)..accountId = 'local';
    final g = c.game..createHome('My home', 'House', ['Bedroom']);
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day + 1, 9);
    g.calendar.series['trip'] =
        CalendarItem(id: 'trip', name: 'Travel', kind: 'Event', when: date);
    final task = Responsibility(
        id: 'lock', name: 'Check lock', room: g.activeRoom, object: 'door');
    g.habits.definitions.add(task);
    void tap(String key) => service.receive(NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        payload: jsonEncode(['local', key, 0])));
    tap('calendar-${dayKey(date)}:trip:${dayKey(date)}');
    await tester.pumpWidget(
        MaterialApp(theme: homeTheme(), home: GameShell(controller: c)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Travel'), findsOneWidget);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    tap('habit-${g.habits.key(task, now)}');
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('I checked and confirm'), findsOneWidget);
    expect(g.habits.history, isEmpty);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  test('notification snooze validates the current alert and never confirms work', () {
    final now = DateTime(2026, 12, 25, 10);
    g.dailyEnabled.clear();
    door.reminder = true;
    final when = g.habits.reminderTime(door, now)!;
    final key = 'habit-${g.habits.key(door, now)}';
    final payload = jsonEncode(['local', key, when.millisecondsSinceEpoch, reminderActionVersion]);
    final tap = ReminderTap.parse(payload, snoozeReminderAction)!;
    expect(snoozeReminder(g, tap, 'other', now), isNull);
    final xp = g.xp;
    final later = now.add(const Duration(minutes: 15));
    expect(snoozeReminder(g, tap, 'local', now), later);
    expect(g.habits.reminderTime(door, now), later);
    expect(g.habits.history, isEmpty);
    expect(g.habits.state(door, now), 'unknown');
    expect(g.xp, xp);
    expect(snoozeReminder(g, tap, 'local', now), isNull);
    final restored = reload(g);
    expect(restored.habits.deferred[g.habits.key(door, now)], later.toIso8601String());
    final newAlert = notificationPlan(restored, 'local', now)
        .firstWhere((a) => a.when == later);
    final again = ReminderTap.parse(newAlert.payload, snoozeReminderAction)!;
    expect(snoozeReminder(restored, again, 'local', now), isNull);
    restored.habits.mark(restored.habits.definitions.single, 'skipped', later);
    expect(snoozeReminder(restored, again, 'local', later), isNull);
  });
  test('invalid, old or unrelated action payloads cannot snooze', () {
    expect(ReminderTap.parse('bad json', null), isNull);
    expect(ReminderTap.parse(jsonEncode(['local', 'habit-x', 0]),
        snoozeReminderAction), isNull);
    expect(ReminderTap.parse(jsonEncode(['local', 'calendar-x', 0, reminderActionVersion]),
        snoozeReminderAction), isNull);
    expect(ReminderTap.parse(jsonEncode(['local', 'habit-x', 0, reminderActionVersion]),
        'complete'), isNull);
    expect(ReminderTap.parse(jsonEncode(['local', 'habit-x', 0]), null)?.action,
        reviewReminderAction);
  });
  test('snooze cannot cross quiet hours or the end of a day', () {
    g.dailyEnabled.clear();
    door.reminder = true;
    g.habits.quietStart = 22;
    g.habits.quietEnd = 7;
    for (final now in [DateTime(2026, 12, 25, 21, 50),
        DateTime(2026, 12, 25, 23, 50)]) {
      if (now.hour == 23) g.habits.quietEnd = g.habits.quietStart;
      final when = g.habits.reminderTime(door, now)!;
      final tap = ReminderTap.parse(jsonEncode([
        'local', 'habit-${g.habits.key(door, now)}',
        when.millisecondsSinceEpoch, reminderActionVersion]), snoozeReminderAction)!;
      expect(snoozeReminder(g, tap, 'local', now), isNull);
      expect(g.habits.deferred, isEmpty);
    }
  });
  test('quiet hours, day modes and skipping suppress obsolete alerts', () {
    g.habits.definitions.add(
        Responsibility(id: 'a', name: 'Read', room: door.room, reminder: true));
    g.habits.quietEnd = 9;
    expect(g.routineAlerts(day), hasLength(3));
    for (final mode in ['Busy', 'Rest']) {
      g.habits.setMode(mode, day);
      expect(g.routineAlerts(day), hasLength(2));
    }
    g.habits.setMode('Away', day);
    expect(g.routineAlerts(day), isEmpty);
    g.habits.setMode('Rest', day);
    g.habits.mark(door, 'skipped', day);
    expect(g.routineAlerts(day), isEmpty);
  });
  test('event reminders cross dates and are independent for each occurrence',
      () {
    g.dailyEnabled.clear();
    g.habits.quietEnd = g.habits.quietStart;
    g.calendar.series['e'] = CalendarItem(
        id: 'e',
        name: 'Dinner',
        kind: 'Event',
        when: DateTime(2026, 12, 26, 0, 15),
        repeat: 'Daily',
        reminder: true,
        beforeMinutes: 30,
        afterMinutes: 60);
    g = reload(g);
    final plan = notificationPlan(g, 'local', day);
    expect(plan.first.when, DateTime(2026, 12, 25, 23, 45));
    expect(plan[1].when, DateTime(2026, 12, 26, 1, 15));
    expect(plan[1].payload, contains('attendance-2026-12-26:e:2026-12-26'));
    expect(plan.map((e) => e.id).toSet(), hasLength(plan.length));
    final o = g.calendar.agenda(DateTime(2026, 12, 26), day).single;
    g.calendar.mark(g, o, 'Not going', day);
    expect(notificationPlan(g, 'local', day).first.when,
        DateTime(2026, 12, 26, 23, 45));
    expect(g.habits.transactions, isEmpty);
  });
  test(
      'sync keeps matching requests, replaces changed events and cancels resolved prompts',
      () async {
    zones.initializeTimeZones();
    final fake = FakeNotifications();
    final service = ReminderService(plugin: fake)..ready = true;
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day + 1, 12);
    g.dailyEnabled.clear();
    g.calendar.series['e'] = CalendarItem(
        id: 'e',
        name: 'Meet',
        kind: 'Event',
        when: date,
        reminder: true,
        beforeMinutes: 15,
        afterMinutes: 30);
    await service.sync(g, 'local');
    await service.sync(reload(g), 'local');
    expect(fake.scheduled, 2);
    expect(fake.pending.length, 2);
    final o = g.calendar.agenda(date, now).single;
    g.calendar.reschedule(
        o,
        CalendarItem(
            id: 'e',
            name: 'Moved',
            kind: 'Event',
            when: date.add(const Duration(hours: 2)),
            reminder: true,
            beforeMinutes: 30,
            afterMinutes: 60));
    await service.sync(g, 'local');
    expect(fake.scheduled, 4);
    expect(fake.pending.values.map((a) => a.title), ['Moved', 'Moved']);
    final moved = g.calendar.agenda(date, now).single;
    g.calendar.mark(g, moved, 'Attended', date.add(const Duration(hours: 3)));
    await service.sync(g, 'local');
    expect(fake.pending, isEmpty);
    g.dailyEnabled.add('Leaving home');
    await service.sync(g, 'local');
    expect(fake.pending, isNotEmpty);
    g.notifications = false;
    await service.sync(g, 'local');
    expect(fake.pending, isEmpty);
  });
}
