import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/habits.dart';

void main() {
  final monday = DateTime(2026, 12, 21);
  late GameState game;
  late Responsibility task;
  setUp(() {
    game = GameState();
    final room = game.addRoom('Bedroom', 'Bedroom');
    task = Responsibility(
        id: 'bed',
        name: 'Make bed',
        room: room,
        start: dayKey(monday),
        routine: 'Morning');
    game.habits.definitions.add(task);
  });
  test('deferred and skipped tasks persist without earning rewards', () {
    final h = game.habits;
    final later = monday.add(const Duration(hours: 12));
    h.deferred[h.key(task, monday)] = later.toIso8601String();
    final restored =
        GameState.fromJson(jsonDecode(jsonEncode(game.toJson()))).habits;
    expect(restored.reminderTime(task, monday), later);
    restored.mark(task, 'skipped', monday);
    expect(restored.reminderTime(task, monday), isNull);
    expect(restored.deferred, isEmpty);
    expect(restored.history, isEmpty);
    expect(restored.reminderTime(task, monday.add(const Duration(days: 1))),
        isNotNull);
  });
  test('skipping reduces today’s goal but never completes a task', () {
    final h = game.habits;
    final other = Responsibility(
        id: 'desk', name: 'Tidy desk', room: task.room, start: dayKey(monday));
    h.definitions.add(other);
    final xp = game.xp;
    final coins = game.coins;
    expect(h.goal(game, monday), (0, 2));
    h.mark(task, 'skipped', monday);
    expect(h.goal(game, monday), (0, 1));
    expect(h.done(task, monday), isFalse);
    expect(h.chest(game, monday), isFalse);
    expect(game.xp, xp);
    expect(game.coins, coins);
    h.mark(other, 'na', monday);
    expect(h.goal(game, monday), (0, 0));
    expect(h.chest(game, monday), isFalse);
    expect(h.goal(game, monday.add(const Duration(days: 1))), (0, 2));
  });
  test('daily reminder preferences survive reload and respect task status', () {
    game.notifications = true;
    expect(game.routineAlerts(monday), isEmpty);
    game.dailyEnabled.add('Morning');
    game.dailyTimes['Morning'] = 465;
    final saved = GameState.fromJson(jsonDecode(jsonEncode(game.toJson())));
    expect(
        saved.routineAlerts(monday).single.when, DateTime(2026, 12, 21, 7, 45));
    saved.mutedRoutines.add('Morning');
    expect(saved.routineAlerts(monday), isEmpty);
    saved.mutedRoutines.clear();
    saved.habits.quietEnd = 8;
    expect(saved.routineAlerts(monday), isEmpty);
    saved.habits.quietEnd = 7;
    saved.habits.mark(task, 'skipped', monday);
    expect(saved.routineAlerts(monday), isEmpty);
    expect(saved.routineAlerts(DateTime(2026, 12, 22)), hasLength(1));
  });
  test('individual reminder takes precedence over nearby group', () {
    game.notifications = true;
    game.dailyEnabled.add('Morning');
    task.reminder = true;
    game.dailyTimes['Morning'] = 8 * 60 + 45;
    expect(game.routineAlerts(monday).single.body, task.name);
    game.notifications = false;
    expect(game.routineAlerts(monday), isEmpty);
  });
  test('daily generation respects start, pause and registered rooms', () {
    expect(task.due(monday.subtract(const Duration(days: 1))), false);
    expect(game.habits.scheduled(game, monday), [task]);
    task.active = false;
    expect(game.habits.scheduled(game, monday), isEmpty);
    task.active = true;
    game.rooms.clear();
    expect(game.habits.scheduled(game, monday), isEmpty);
  });
  test('weekly weekday interval once and optional schedules', () {
    Responsibility recurring(String type) => Responsibility(
        id: type,
        name: type,
        room: task.room,
        start: dayKey(monday),
        recurrence: type,
        interval: 3,
        weekdays: [1, 3]);
    expect(recurring('Weekly').due(DateTime(2026, 12, 28)), true);
    expect(recurring('Weekly').due(DateTime(2026, 12, 22)), false);
    expect(recurring('Weekdays').due(DateTime(2026, 12, 23)), true);
    expect(recurring('Weekdays').due(DateTime(2026, 12, 24)), false);
    expect(recurring('Interval').due(DateTime(2026, 12, 24)), true);
    expect(recurring('Interval').due(DateTime(2026, 12, 25)), false);
    expect(recurring('Once').due(monday), true);
    expect(recurring('Once').due(DateTime(2026, 12, 22)), false);
    expect(recurring('Optional').due(monday), false);
  });
  test('confirmation is persistent and rewards once per occurrence', () {
    final h = game.habits;
    expect(h.complete(game, task, monday), true);
    expect(game.xp, 70);
    expect(game.coins, 285);
    expect(h.complete(game, task, monday), false);
    expect(game.xp, 70);
    expect(h.collectibles, contains('First bloom'));
    final restored = GameState.fromJson(jsonDecode(jsonEncode(game.toJson())));
    final r = restored.habits.definitions.single;
    expect(restored.habits.complete(restored, r, monday), false);
    expect(restored.habits.state(r, monday), 'confirmed');
    expect(restored.habits.history, hasLength(1));
    expect(restored.habits.transactions, hasLength(2));
  });
  test('new local day needs confirmation and preserves prior rewards', () {
    game.habits.complete(game, task, monday);
    final tomorrow = DateTime(2026, 12, 22);
    expect(game.habits.state(task, tomorrow), 'unknown');
    expect(game.habits.done(task, tomorrow), false);
    expect(game.habits.complete(game, task, tomorrow), true);
    expect(game.xp, 140);
    expect(game.level, 2);
  });
  test('unknown and not applicable never grant rewards', () {
    game.habits.mark(task, 'unknown', monday);
    game.habits.mark(task, 'na', monday);
    expect(game.habits.state(task, monday), 'na');
    expect(game.xp, 0);
    expect(game.habits.history, isEmpty);
    game.habits.complete(game, task, monday);
    game.habits.mark(task, 'unknown', monday);
    game.habits.complete(game, task, monday);
    expect(game.xp, 70);
  });
  test('chest and weekly challenge are idempotent', () {
    expect(game.habits.chest(game, monday), false);
    game.habits.complete(game, task, monday);
    expect(game.habits.chest(game, monday), true);
    expect(game.habits.chest(game, monday), false);
    expect(game.gems, 1);
    for (var i = 1; i < 7; i++) {
      game.habits.complete(game, task, DateTime(2026, 12, 21 + i));
    }
    expect(game.habits.weekly(game, DateTime(2026, 12, 27)), true);
    expect(game.habits.weekly(game, DateTime(2026, 12, 27)), false);
  });
  test('old saves retain account progress and gain empty habit state', () {
    final old = GameState.fromJson({
      'name': 'Existing',
      'xp': 437,
      'coins': 123,
      'owned': {'bed': 2},
      'completed': ['2026-12-20:clean']
    });
    expect(old.name, 'Existing');
    expect(old.xp, 437);
    expect(old.coins, 123);
    expect(old.owned['bed'], 2);
    expect(old.completed, contains('2026-12-20:clean'));
    expect(old.habits.definitions, isEmpty);
  });
  test('quiet hours cross midnight and support disabled interval', () {
    expect(game.habits.quiet(DateTime(2026, 12, 21, 23)), true);
    expect(game.habits.quiet(DateTime(2026, 12, 22, 6)), true);
    expect(game.habits.quiet(DateTime(2026, 12, 22, 9)), false);
    game.habits.quietEnd = 22;
    expect(game.habits.quiet(DateTime(2026, 12, 21, 23)), false);
  });
  test('all supported room types offer relevant objects', () {
    for (final type in roomTypes) {
      final suggestions = roomSuggestions({'id': type, 'type': type});
      expect(suggestions, isNotEmpty);
      expect(suggestions.every((r) => r.room == type), true);
      if (type == 'Garden') {
        expect(suggestions.first.interval, 7);
        expect(suggestions.first.recurrence, 'Interval');
      }
    }
  });
  test('level milestone titles', () {
    expect(levelTitle(1), 'New Homekeeper');
    expect(levelTitle(5), 'Responsible Resident');
    expect(levelTitle(50), 'HomeVerse Master');
  });
  test('statistics retain historical schedules and identify missed occurrences',
      () {
    game.habits.recordPlan(game, monday);
    final tomorrow = DateTime(2026, 12, 22);
    game.habits.recordPlan(game, tomorrow);
    game.habits.complete(game, task, tomorrow);
    expect(game.habits.completionRate(monday, tomorrow), .5);
    expect(game.habits.missed(tomorrow), [('Make bed', 1)]);
    final restored = GameState.fromJson(jsonDecode(jsonEncode(game.toJson())));
    expect(restored.habits.completionRate(monday, tomorrow), .5);
  });
  test('plant visual stays confirmed between scheduled care days', () {
    final plant = Responsibility(
        id: 'plant',
        name: 'Water plant',
        room: task.room,
        start: dayKey(monday),
        recurrence: 'Interval',
        interval: 7);
    game.habits.definitions.add(plant);
    game.habits.complete(game, plant, monday);
    expect(game.habits.state(plant, DateTime(2026, 12, 22)), 'confirmed');
    expect(game.habits.state(plant, DateTime(2026, 12, 28)), 'unknown');
    expect(game.habits.complete(game, plant, DateTime(2026, 12, 22)), false);
  });
  test('responsibility positions remain within the room', () {
    for (var i = 0; i < 40; i++) {
      final p = responsibilityPosition(task, i, 40);
      expect(p.x, inInclusiveRange(.08, .92));
      expect(p.y, inInclusiveRange(.08, .92));
    }
  });
  test('only placed furniture reserves floor space', () {
    final placedTask = Responsibility(
        id: 'sink',
        name: 'Wash dishes',
        room: task.room,
        object: 'sink',
        x: .5,
        y: .5);
    game.habits.definitions.add(placedTask);
    expect(game.roomObstacles(task.room), isEmpty);
    expect(game.place('bed', task.room, .5, .5), isTrue);
    expect(game.roomObstacles(task.room).single['item'], 'bed');
    game.owned['plant'] = 1;
    expect(() => game.place('plant', task.room, .5, .5), throwsStateError);
    expect(game.placements, hasLength(1));
  });
}
