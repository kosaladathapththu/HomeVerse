import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/match_game.dart';
import 'package:homeverse/room_match.dart';
import 'package:homeverse/services.dart';
import 'package:homeverse/storage.dart';

MatchRound win(int i) {
  final r = MatchRound(i);
  for (final id in decks[i]) {
    expect(itemById(id).id, id);
    expect(r.flip(r.cards.indexOf(id)), Turn.first);
    expect(r.flip(r.cards.lastIndexOf(id)),
        id == decks[i].last ? Turn.won : Turn.match);
    r.closePair();
  }
  return r;
}

void main() {
  test('Expert stages keep all three medal thresholds reachable', () {
    for (final stage in [5, 6]) {
      final round = MatchRound(stage);
      expect(round.limit, 14);
      for (var stars = 1; stars <= 3; stars++) {
        round.moves = round.limit + 1 - stars;
        expect(round.stars, stars);
      }
    }
  });
  test('tour unlocks in order and saves daily prizes and permanent lamp', () {
    final g = GameState();
    final today = DateTime(2026, 1, 1);
    expect(() => g.finishMatch(win(1)), throwsStateError);
    expect(() => g.finishMatch(MatchRound(0)), throwsStateError);
    for (int i = 0; i < roomTypes.length; i++) {
      g.finishMatch(win(i), now: today);
    }
    final saved = GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
    expect(saved.totalStars, 21);
    expect(saved.xp, 70);
    expect(saved.gems, 7);
    saved.finishMatch(win(6), now: today);
    expect(saved.coins, g.coins);
    expect(saved.gems, 7);
    saved.finishMatch(win(6), now: DateTime(2026, 1, 2));
    expect(saved.coins, g.coins + 45);
    expect(saved.owned['floorlamp'], 1);
  });
  test('misses consume moves and cannot score after losing', () {
    final r = MatchRound(0);
    final other = r.cards.indexWhere((s) => s != r.cards.first);
    for (int i = 1; i <= r.limit; i++) {
      r.flip(0);
      expect(() => r.flip(0), throwsStateError);
      expect(r.flip(other), i == r.limit ? Turn.lost : Turn.miss);
      r.closePair();
    }
    expect(() => r.flip(0), throwsStateError);
  });
  testWidgets('mobile player can start a round and flip cards', (t) async {
    t.view.physicalSize = const Size(360, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final channel in [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global'
    ]) {
      t.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channel), (_) async => 1);
    }
    final c = GameController(LocalStore(), ReminderService());

    await t.pumpWidget(MaterialApp(home: RoomMatch(c)));
    await t.tap(find.text('1. Bedroom'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('card-0')));
    await t.pumpAndSettle();
    expect(find.text('Find its twin'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('card-1')));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('6 moves left'), findsOneWidget);
    c.dispose();
    expect(t.takeException(), isNull);
  });
}
