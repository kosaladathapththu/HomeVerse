import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/dream_house.dart';
import 'package:homeverse/habits.dart';

void main() {
  test('level 100 keeps lifetime XP and pays gifts once', () {
    final g = GameState(xp: 9899);
    expect(g.level, 99);
    expect(g.mansionUnlocked, false);
    g.grantMilestones();
    expect(g.owned['lantern'], isNull);
    g.reward(1, 0);
    g.grantMilestones();
    expect(g.level, 100);
    expect(g.mansionUnlocked, true);
    expect(levelTitle(g.level), 'Dream House Architect');
    final saved = GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
    saved.reward(1000, 0);
    saved.grantMilestones();
    expect(saved.level, 100);
    expect(saved.xp, 10900);
    expect(saved.owned['lantern'], 1);
    expect(saved.owned, g.owned);
  });
  test('each room is reachable in both directions for every floor count', () {
    for (int count = 1; count <= 30; count++) {
      final visited = {0};
      final pending = [0];
      while (pending.isNotEmpty) {
        final i = pending.removeLast();
        for (final j in connectedRooms(i, count)) {
          expect(connectedRooms(j, count), contains(i));
          if (visited.add(j)) pending.add(j);
        }
      }
      expect(visited.length, count);
    }
  });
}
