import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/habits.dart';
import 'package:homeverse/life_gifts.dart';

void main() {
  final now = DateTime(2026, 12, 26, 12);
  test('real home confirmations unlock a gift once across save reload', () {
    final g = GameState()..createHome('Home', 'House', ['Bedroom']);
    final room = g.activeRoom;
    final gift = lifeGifts.first;
    final stock = g.owned[gift.furnitureId] ?? 0;
    expect(claimLifeGift(g, gift.id, now), isFalse);
    for (var i = 0; i < 5; i++) {
      final task = Responsibility(id: 'task$i', name: 'Task $i',
          room: room, start: dayKey(now));
      g.habits.definitions.add(task);
      g.habits.complete(g, task, now);
      g.habits.complete(g, task, now);
    }
    expect(LifeGiftProgress.read(g, now).home, 5);
    final xp = g.xp, coins = g.coins;
    expect(claimLifeGift(g, gift.id, now), isTrue);
    expect(g.owned[gift.furnitureId], stock + 1);
    expect(g.xp, xp);
    expect(g.coins, coins);
    expect(g.recentRewards.first, gift.furnitureId);
    final restored = GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
    expect(gift.claimed(restored), isTrue);
    expect(claimLifeGift(restored, gift.id, now), isFalse);
    expect(restored.owned[gift.furnitureId], stock + 1);
  });

  test('calendar confirmations and distinct active days ignore skips and other rewards', () {
    final g = GameState();
    final room = g.addRoom('Bedroom', 'Bedroom');
    final task = Responsibility(id: 'bed', name: 'Make bed', room: room,
        start: '2026-12-01');
    g.habits.definitions.add(task);
    g.habits.mark(task, 'skipped', now);
    for (var i = 0; i < 5; i++) {
      final date = DateTime(2026, 12, 20 + i, 8);
      final item = CalendarItem(id: 'plan$i', name: 'Plan $i', when: date);
      g.calendar.series[item.id] = item;
      final occurrence = g.calendar.agenda(date, now).single;
      g.calendar.mark(g, occurrence, 'Completed', date);
      g.calendar.mark(g, occurrence, 'Completed', date);
    }
    g.reward(100, 20);
    final progress = LifeGiftProgress.read(g, now);
    expect(progress.home, 0);
    expect(progress.calendar, 5);
    expect(progress.days, 5);
    expect(claimLifeGift(g, 'first-home-steps', now), isFalse);
    expect(claimLifeGift(g, 'first-plans', now), isTrue);
    expect(claimLifeGift(g, 'five-days', now), isTrue);
    expect(claimLifeGift(g, 'unknown', now), isFalse);
    final first = g.calendar.agenda(DateTime(2026, 12, 20), now).single;
    g.calendar.remove(first);
    expect(LifeGiftProgress.read(g, now).calendar, 5);
  });

  test('invalid and future records are not counted', () {
    final g = GameState();
    g.habits.history.addAll([
      {'key': 'a', 'date': 'not a date'},
      {'key': 'b', 'date': '2027-01-01'},
      {'key': 'c', 'date': '2026-02-31'},
    ]);
    g.habits.transactions.add({'id': 'calendar:fake', 'date': dayKey(now)});
    final p = LifeGiftProgress.read(g, now);
    expect(p.home, 0);
    expect(p.calendar, 0);
    expect(p.days, 0);
  });
}
