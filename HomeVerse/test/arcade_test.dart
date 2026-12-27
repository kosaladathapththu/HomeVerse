import 'dart:convert';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/arcade.dart';
import 'package:homeverse/game.dart';

void solve(ArcadeRound round) {
  while (!round.finished) {
    expect(round.answer(round.current!.answer), isTrue);
    expect(round.advance(), isTrue);
  }
}

void main() {
  test('every arcade question has a valid answer and usable furniture art', () {
    for (final game in ArcadeGame.values) {
      expect(game.questions.length, 6);
      expect(furniture.any((item) => item.id == game.furnitureId), isTrue);
      for (final q in game.questions) {
        expect(q.options.toSet().length, 3);
        expect(q.options, contains(q.answer));
        expect(furniture.any((item) => item.art == q.art), isTrue);
      }
    }
  });

  test('answers cannot be changed or advanced before selection', () {
    final round = ArcadeRound(ArcadeGame.roomSorter, random: Random(4));
    expect(round.advance(), isFalse);
    expect(round.answer('invalid answer'), isFalse);
    final q = round.current!;
    expect(round.answer(q.answer), isTrue);
    expect(round.answer(q.options.firstWhere((s) => s != q.answer)), isFalse);
    expect(round.score, 1);
    expect(round.advance(), isTrue);
    solve(round);
    expect(round.won, isTrue);
    expect(round.answer('invalid'), isFalse);
  });

  test('prizes survive reload and never confirm activities or pay twice', () {
    final g = GameState();
    final xp = g.xp, coins = g.coins, missions = g.missionsDone;
    for (final game in ArcadeGame.values) {
      final round = ArcadeRound(game, random: Random(7));
      final stock = g.owned[game.furnitureId] ?? 0;
      expect(collectArcadePrize(g, round), isFalse);
      solve(round);
      expect(collectArcadePrize(g, round), isTrue);
      expect(g.owned[game.furnitureId], stock + 1);
      expect(collectArcadePrize(g, round), isFalse);
      final restored = GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
      expect(game.earned(restored), isTrue);
      expect(collectArcadePrize(restored, round), isFalse);
    }
    expect(g.xp, xp);
    expect(g.coins, coins);
    expect(g.missionsDone, missions);
    expect(g.habits.history, isEmpty);
  });

  test('an imperfect round cannot earn a prize', () {
    final g = GameState();
    final round = ArcadeRound(ArcadeGame.homeChoices, random: Random(3));
    final first = round.current!;
    round.answer(first.options.firstWhere((s) => s != first.answer));
    round.advance();
    solve(round);
    expect(round.score, 5);
    expect(round.won, isFalse);
    expect(collectArcadePrize(g, round), isFalse);
  });
}
