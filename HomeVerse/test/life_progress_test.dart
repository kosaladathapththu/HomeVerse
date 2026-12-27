import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/habits.dart';
import 'package:homeverse/life_progress.dart';

void main() {
  final morning = DateTime(2026, 12, 26, 8);
  test('companion focuses current routine and respects day modes', () {
    final g = GameState();
    final room = g.addRoom('Bedroom', 'Bedroom');
    final bed = Responsibility(id: 'bed', name: 'Make bed', room: room,
        object: 'bed', routine: 'Morning', time: '07:00');
    final evening = Responsibility(id: 'evening', name: 'Tidy desk',
        room: room, routine: 'Evening', time: '18:00');
    final leaving = Responsibility(id: 'iron', name: 'Check iron', room: room,
        object: 'iron', routine: 'Leaving home', time: '09:00');
    g.habits.definitions.addAll([evening, bed, leaving]);
    expect(companionTask(g, morning), bed);
    g.habits.setMode('Busy', morning);
    expect(companionTask(g, morning), isNull);
    final leavingTime = DateTime(2026, 12, 26, 10);
    expect(companionTask(g, leavingTime), leaving);
    g.answerLeaving(false, leavingTime);
    expect(companionTask(g, leavingTime), isNull);
    g.habits.setMode('Rest', morning);
    expect(companionTask(g, morning), isNull);
    g.habits.setMode('Away', morning);
    expect(companionTask(g, morning), isNull);
    expect(g.habits.history, isEmpty);
    expect(g.habits.scheduled(g, morning), hasLength(3));
    expect(g.xp, 0);
  });

  test('weekly summary distinguishes decisions from confirmations', () {
    final g = GameState();
    final room = g.addRoom('Bedroom', 'Bedroom');
    final a = Responsibility(id: 'a', name: 'Bed', room: room);
    final b = Responsibility(id: 'b', name: 'Desk', room: room);
    final c = Responsibility(id: 'c', name: 'Shelf', room: room);
    g.habits.definitions.addAll([a, b, c]);
    g.habits.recordPlan(g, morning);
    g.habits.complete(g, a, morning);
    g.habits.mark(b, 'skipped', morning);
    g.habits.mark(c, 'na', morning);
    final task = CalendarItem(id: 'task', name: 'Assignment', when: morning);
    final event = CalendarItem(id: 'event', name: 'Lecture',
        when: morning, kind: 'Event');
    final missed = CalendarItem(id: 'missed', name: 'Meeting',
        when: morning.subtract(const Duration(hours: 1)), kind: 'Event');
    final declined = CalendarItem(id: 'declined', name: 'Visit',
        when: morning, kind: 'Event');
    for (final item in [task, event, missed, declined]) {
      g.calendar.series[item.id] = item;
    }
    for (final o in g.calendar.agenda(morning, morning)) {
      if (o.item.id == 'task') g.calendar.mark(g, o, 'Completed', morning);
      if (o.item.id == 'event') g.calendar.mark(g, o, 'Attended', morning);
      if (o.item.id == 'declined') g.calendar.mark(g, o, 'Not going', morning);
    }
    final before = g.xp;
    final days = lifeWeek(g, morning, morning);
    expect(days, hasLength(7));
    expect(days.first.date, DateTime(2026, 12, 20));
    expect(days.first.confirmed, 0);
    expect(days.last.homeDone, 1);
    expect(days.last.homeSkipped, 1);
    expect(days.last.homeNotApplicable, 1);
    expect(days.last.homeUnconfirmed, 0);
    expect(days.last.personalDone, 1);
    expect(days.last.attended, 1);
    expect(days.last.notGoing, 1);
    expect(days.last.eventUnconfirmed, 1);
    expect(days.last.confirmed, 3);
    expect(g.xp, before);
  });

  test('safety prompt requires actual observation and paused state is clear', () {
    final check = Responsibility(id: 'iron', name: 'Check iron', room: 'room',
        object: 'iron');
    expect(objectPrompt(check), contains('in person'));
    expect(observationLabel('skipped'), 'Skipped today');
    expect(observationLabel('unknown'), 'Not confirmed');
  });
}
