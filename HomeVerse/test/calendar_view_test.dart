import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/calendar_view.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/habits.dart';

void main() {
  test('month and week alignment respects locale and Sunday', () {
    final sunday = DateTime(2026, 11, 1);
    expect(calendarLeadingDays(sunday, 0), 0);
    expect(calendarLeadingDays(sunday, 1), 6);
    expect(calendarWeekStart(sunday, 1), DateTime(2026, 10, 26));
    expect(calendarWeekStart(sunday, 0), sunday);
    expect(calendarShiftMonth(DateTime(2026, 1, 31), 1),
        DateTime(2026, 2, 28));
    expect(calendarShiftMonth(DateTime(2026, 12, 20), 1),
        DateTime(2027, 1, 20));
  });

  test('calendar markers reflect real plans and confirmed decisions', () {
    final now = DateTime(2026, 12, 26, 12);
    final g = GameState();
    final room = g.addRoom('Bedroom', 'Bedroom');
    final task = Responsibility(id: 'bed', name: 'Make bed', room: room);
    g.habits.definitions.add(task);
    g.calendar.series['t'] = CalendarItem(id: 't', name: 'Study', when: now);
    g.calendar.series['e'] = CalendarItem(id: 'e', name: 'Visit', kind: 'Event',
        when: now.subtract(const Duration(hours: 1)));
    final s = CalendarDaySummary(g, now, now);
    expect(s.count, 3);
    expect(s.hasHome, isTrue);
    expect(s.tasks, 1);
    expect(s.events, 1);
    expect(s.awaitingAttendance, 1);
    expect(s.confirmed, 0);
    g.habits.mark(task, 'skipped', now);
    final next = CalendarDaySummary(g, now, now);
    expect(next.homeExcluded, 1);
    expect(next.allConfirmed, isFalse);
    expect(g.xp, 0);
  });

  test('future event attendance and task completion stay restricted', () {
    final now = DateTime(2026, 12, 26, 9);
    final g = GameState();
    final tomorrow = DateTime(2026, 12, 27, 9);
    g.calendar.series['e'] = CalendarItem(id: 'e', name: 'Meeting',
        kind: 'Event', when: tomorrow);
    final o = g.calendar.agenda(tomorrow, now).single;
    expect(calendarStatusAllowed(o, 'Attended', now), isFalse);
    expect(calendarStatusAllowed(o, 'Not going', now), isTrue);
    expect(calendarStatusAllowed(o, 'Attended', tomorrow), isTrue);
  });
}
