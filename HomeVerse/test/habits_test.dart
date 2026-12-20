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
}
