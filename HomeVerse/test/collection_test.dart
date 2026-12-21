import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';

GameState reload(GameState g) =>
    GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));

void main() {
  test('old saves unlock earned collectibles and preserve earned stock', () {
    final g = GameState(xp: 1400);
    g.habits.history.addAll(List.generate(20, (i) => {'key': 'task$i'}));
    final saved = reload(g);
    expect(saved.habits.collectibles.length, 6);
    expect(reload(saved).owned, saved.owned);
  });
  test('locked, dead and restarted plants', () {
    final g = GameState();
    expect(() => g.play(Treasure.bloom, care: Care.feed), throwsStateError);
    g.habits.collectibles.add('First bloom');
    g.play(Treasure.bloom, care: Care.feed);
    final saved = reload(g);
    saved.play(Treasure.bloom, care: Care.feed);
    expect(saved.activity(Treasure.bloom).dead, true);
    expect(
        () => saved.play(Treasure.bloom, care: Care.water), throwsStateError);
    saved.play(Treasure.bloom, reset: true);
    expect(saved.activity(Treasure.bloom).health, 3);
    for (int i = 0; i < 5; i++) {
      if (!saved.activity(Treasure.bloom).dead) {
        saved.play(Treasure.bloom, care: Care.water);
      }
    }
    expect(saved.activity(Treasure.bloom).dead, true);
  });
  test('six missions, distinct prizes and no repeat payout', () {
    var g = GameState();
    g.habits.collectibles.addAll(Treasure.values.map((t) => t.title));
    for (final t in [Treasure.bloom, Treasure.fern]) {
      for (final action in [
        Care.feed,
        Care.water,
        t == Treasure.fern ? Care.mist : Care.wait,
        Care.feed,
        Care.water,
        Care.wait,
        if (t == Treasure.fern) ...[Care.wait, Care.feed]
      ]) {
        g.play(t, care: action);
        g = reload(g);
      }
      expect(g.activity(t).won, true, reason: t.title);
    }
    final puzzles = {
      Treasure.cottage: [0, 2, 4, 6, 8],
      Treasure.outfit: [2, 0, 3, 1],
      Treasure.cat: [4, 8, 9, 10, 6, 7, 3, 7, 11, 15],
      Treasure.garden: [1, 7, 8, 14]
    };
    for (final entry in puzzles.entries) {
      for (final i in entry.value) {
        g.play(entry.key, tile: i);
        g = reload(g);
      }
      expect(g.activity(entry.key).won, true, reason: entry.key.title);
    }
    expect(g.owned['flowers'], 1);
    expect(g.owned['plant'], 2);
    expect(g.owned['lantern'], 1);
    expect(g.catFollows, true);
    expect(g.avatarOutfit, 'Green');
    expect(g.rooms.single['type'], 'Garden');
    g.play(Treasure.garden, reset: true);
    for (final i in puzzles[Treasure.garden]!) {
      g.play(Treasure.garden, tile: i);
    }
    expect(g.rooms.length, 1);
    expect(g.xp, 120);
  });
}
