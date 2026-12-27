import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/adventure.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/habits.dart';

void main() {
  test('chapter boundaries and XP progress match the saved level', () {
    expect(currentChapter(1).level, 1);
    expect(nextChapter(1)?.level, 5);
    expect(chapterProgress(0), 0);
    expect(chapterProgress(200), .5);
    expect(currentChapter(5).giftId, 'dresser');
    expect(chapterProgress(400), 0);
    expect(currentChapter(15).giftId, 'floorlamp');
    expect(currentChapter(20).giftId, 'hedge');
    expect(currentChapter(30).giftId, 'island');
    expect(currentChapter(50).giftId, 'topiary');
    expect(nextChapter(50)?.level, 60);
    expect(chapterProgress(4900), 0);
    expect(currentChapter(100).giftId, 'lantern');
    expect(nextChapter(100), isNull);
    expect(chapterProgress(9900), 1);
  });

  test('journey never modifies save or awards currency', () {
    final game = GameState(xp: 1400);
    final before = game.toJson();
    expect(currentChapter(game.level).level, 15);
    expect(chapterProgress(game.xp), 0);
    expect(game.toJson(), before);
  });

  test('guide respects schedule, room, completion and not applicable', () {
    final g = GameState();
    final bedroom = g.addRoom('Bedroom', 'Bedroom');
    final kitchen = g.addRoom('Kitchen', 'Kitchen');
    final now = DateTime(2026, 12, 24, 9);
    final a = Responsibility(id: 'bed', name: 'Make bed',
        room: bedroom, time: '07:00');
    final b = Responsibility(id: 'dishes', name: 'Wash dishes',
        room: kitchen, time: '18:00');
    final optional = Responsibility(id: 'optional', name: 'Optional',
        room: bedroom, recurrence: 'Optional');
    final excluded = Responsibility(id: 'na', name: 'Not applicable',
        room: bedroom, time: '06:00');
    final future = Responsibility(id: 'future', name: 'Tomorrow',
        room: bedroom, start: '2026-12-25');
    g.habits.definitions.addAll([b, a, optional, excluded, future]);
    g.habits.mark(excluded, 'na', now);
    expect(pendingAdventures(g, now).map((r) => r.id), ['bed', 'dishes']);
    expect(pendingAdventures(g, now, room: kitchen), [b]);
    expect(g.habits.complete(g, a, now), isTrue);
    expect(pendingAdventures(g, now), [b]);
    expect(pendingAdventures(g, now, room: bedroom), isEmpty);
    g.habits.deferred[g.habits.key(b, now)] =
        now.add(const Duration(minutes: 15)).toIso8601String();
    expect(pendingAdventures(g, now), isEmpty);
    expect(pendingAdventures(g, now.add(const Duration(minutes: 15))), [b]);
    g.habits.mark(b, 'skipped', now);
    expect(pendingAdventures(g, now), isEmpty);
  });

  test('daily greeting uses local clock', () {
    expect(dayGreeting(DateTime(2026, 12, 24, 8)), 'Good morning');
    expect(dayGreeting(DateTime(2026, 12, 24, 15)), 'Good afternoon');
    expect(dayGreeting(DateTime(2026, 12, 24, 20)), 'Good evening');
  });
}
