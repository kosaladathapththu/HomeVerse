import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/calendar_screen.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/services.dart';
import 'package:homeverse/theme.dart';
import 'habit_flow_test.dart' show MemoryStore;

void main() {
  final now = DateTime(2026, 12, 25, 10);
  final tomorrow = DateTime(2026, 12, 26, 10);
  GameState reload(GameState g) =>
      GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
  test('Weekend and fortnight plans preserve legacy task reminders', () {
    final item = CalendarItem(
        id: 'a',
        name: 'Study',
        when: now,
        repeat: 'Every two weeks',
        reminder: true,
        beforeMinutes: 30);
    expect(item.due(DateTime(2027, 1, 8)), isTrue);
    expect(item.due(DateTime(2027, 1, 1)), isFalse);
    final old = item.toJson()..remove('taskLead');
    expect(CalendarItem.fromJson(old).beforeMinutes, 0);
    final weekends = CalendarItem.fromJson({...old, 'repeat': 'Weekends'});
    expect(weekends.due(tomorrow), isTrue);
    expect(weekends.due(now), isFalse);
    final g = GameState()..notifications = true;
    g.calendar.series['a'] = item;
    expect(
        reload(g).routineAlerts(now).firstWhere((a) => a.title == 'Study').when,
        DateTime(2026, 12, 25, 9, 30));
  });
  test(
      'legacy save and recurring statuses survive JSON reload without duplicate rewards',
      () {
    final old = GameState()
      ..name = 'Player'
      ..xp = 71
      ..coins = 86;
    old.createHome('Home', 'House', ['Kitchen']);
    final g = GameState.fromJson(old.toJson()..remove('calendar'));
    expect(g.name, 'Player');
    expect(g.calendar.series, isEmpty);
    expect(g.rooms.length, old.rooms.length);
    final xp = g.xp;
    g.calendar.series['a'] = CalendarItem(
        id: 'a', kind: 'Habit', name: 'Read', when: now, repeat: 'Daily');
    final o = g.calendar.agenda(now, now).single;
    for (final s in ['Skipped', 'Postponed', 'Pending']) {
      g.calendar.mark(g, o, s, now);
    }
    expect(g.xp, xp);
    g.calendar.mark(g, o, 'Completed', now);
    final restored = reload(g);
    final cal = restored.calendar;
    expect(cal.agenda(now, now).single.status, 'Completed');
    cal.mark(restored, o, 'Pending', now);
    cal.mark(restored, o, 'Completed', now);
    expect(restored.xp, xp + 20);
    expect(restored.coins, old.coins);
    final next = cal.agenda(tomorrow, now).single;
    expect(next.status, 'Pending');
    expect(() => cal.mark(restored, next, 'Completed', now), throwsStateError);
    cal.mark(restored, next, 'Completed', tomorrow);
    expect(restored.xp, xp + 40);
    cal.remove(o);
    expect(reload(restored).calendar.agenda(now, now), isEmpty);
    expect(cal.agenda(tomorrow, tomorrow).single.status, 'Completed');
  });
  test(
      'late events require explicit attendance and suppress resolved reminders',
      () {
    final g = GameState()..notifications = true;
    final xp = g.xp;
    g.calendar.series['e'] = CalendarItem(
        id: 'e',
        kind: 'Event',
        name: 'Meet',
        when: now,
        repeat: 'Weekly',
        reminder: true);
    final o = g.calendar.agenda(now, now).single;
    expect(o.status, 'Planning to go');
    expect(g.routineAlerts(now).single.title, 'Meet');
    expect(g.calendar.agenda(now, tomorrow).single.status, 'Unconfirmed');
    expect(
        () => g.calendar
            .mark(g, o, 'Attended', now.subtract(const Duration(minutes: 1))),
        throwsStateError);
    for (final s in ['Not going', 'Did not attend', 'Unconfirmed']) {
      g.calendar.mark(g, o, s, tomorrow);
      expect(reload(g).calendar.agenda(now, tomorrow).single.status, s);
      expect(g.routineAlerts(now), isEmpty);
      expect(g.xp, xp);
    }
    g.calendar.mark(g, o, 'Attended', tomorrow);
    g.calendar.mark(g, o, 'Attended', tomorrow);
    expect(g.xp, xp + 20);
    expect(g.calendar.agenda(tomorrow, tomorrow), isEmpty);
    expect(
        g.calendar
            .agenda(now.add(const Duration(days: 7)), tomorrow)
            .single
            .status,
        'Planning to go');
  });
  test('moving onto another occurrence keeps separate identities and rewards',
      () {
    final g = GameState();
    final xp = g.xp;
    g.calendar.series['a'] =
        CalendarItem(id: 'a', name: 'Read', when: now, repeat: 'Daily');
    final o = g.calendar.agenda(now, now).single;
    g.calendar.reschedule(
        o,
        CalendarItem(
            id: 'a', name: 'Read again', when: tomorrow, repeat: 'Daily'));
    final saved = reload(g);
    final cal = saved.calendar;
    expect(cal.agenda(now, now), isEmpty);
    final both = cal.agenda(tomorrow, tomorrow);
    expect(
        both.map((v) => v.status), unorderedEquals(['Pending', 'Postponed']));
    for (final v in both) {
      cal.mark(saved, v, 'Completed', tomorrow);
    }
    cal.mark(saved, both.first, 'Completed', tomorrow);
    expect(saved.xp, xp + 40);
    cal.remove(both.first, entire: true);
    expect(reload(saved).calendar.agenda(tomorrow, tomorrow), isEmpty);
  });
  test('monthly and yearly recurrence skip invalid dates', () {
    final monthly = CalendarItem(
        id: 'm', name: 'Month', when: DateTime(2026, 1, 31), repeat: 'Monthly');
    expect(monthly.due(DateTime(2026, 2, 28)), false);
    expect(monthly.due(DateTime(2026, 3, 31)), true);
    final leap = CalendarItem(
        id: 'y', name: 'Leap', when: DateTime(2024, 2, 29), repeat: 'Yearly');
    expect(leap.due(DateTime(2025, 3, 1)), false);
    expect(leap.due(DateTime(2028, 2, 29)), true);
  });
  testWidgets('mobile agenda creates, edits and deletes persisted entries',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryStore();
    final c = GameController(store, ReminderService())..accountId = 'test';
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(),
        home: Scaffold(body: CalendarPreview(c, DateTime.now()))));
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tester.pumpAndSettle();
    await tap(find.text('Personal Calendar'));
    expect(find.text('Week'), findsOneWidget);
    await tap(find.text('Add entry'));
    expect(find.text('Create entry'), findsOneWidget);
    final createButton = find.ancestor(
        of: find.text('Create entry'), matching: find.byType(GameButton));
    final nameField = find.byType(TextFormField).first;
    expect(tester.getSize(createButton).height, lessThanOrEqualTo(100));
    expect(tester.getRect(nameField).bottom,
        lessThan(tester.getRect(createButton).top));
    expect(tester.getRect(createButton).bottom, lessThanOrEqualTo(844));
    expect(nameField.hitTestable(), findsOneWidget);
    await tester.enterText(nameField, 'Read');
    await tap(find.text('Create entry'));
    expect(find.text('Read'), findsOneWidget);
    await tap(find.byTooltip('Manage Read'));
    await tap(find.text('Edit or reschedule'));
    await tester.enterText(find.byType(TextFormField).first, 'Read a book');
    await tap(find.text('Save'));
    final day = DateTime.now();
    expect(
        (await store.load('test'))!.calendar.agenda(day, day).single.item.name,
        'Read a book');
    await tap(find.byTooltip('Manage Read a book'));
    await tap(find.text('Delete occurrence'));
    await tap(find.text('Delete'));
    expect((await store.load('test'))!.calendar.series, isEmpty);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
