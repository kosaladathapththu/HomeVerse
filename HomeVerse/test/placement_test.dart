import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/placement.dart';

void main() {
  test('recent rewards keep order and counts across saves', () {
    final game = GameState();
    expect(game.recentRewards, isEmpty);
    game.awardFurniture('plant');
    game.awardFurniture('shelf');
    game.awardFurniture('plant');
    final saved = GameState.fromJson(jsonDecode(jsonEncode(game.toJson())));
    expect(saved.recentRewards, ['plant', 'shelf']);
    expect(saved.available('plant'), 3);
  });
  test('walls and non finite placement are rejected', () {
    expect(clearFloor(double.nan, .5, []), isFalse);
    expect(clearFloor(-.1, .5, []), isFalse);
    expect(clearFloor(.5, 1.1, []), isFalse);
  });
  test('walking cannot tunnel through furniture', () {
    final objects = <Map<String, dynamic>>[
      {'id': 'bed', 'x': .5, 'y': .5}
    ];
    expect(clearWalk(.1, .5, .9, .5, objects), isFalse);
    expect(clearWalk(.1, .1, .9, .1, objects), isTrue);
  });
  test('collision preserves owned stock and previous placement', () {
    final g = GameState()..createHome('Home', 'House', ['Bedroom']);
    expect(g.place('bed', g.activeRoom, .5, .5), isTrue);
    expect(() => g.place('plant', g.activeRoom, .51, .51), throwsStateError);
    expect(g.available('plant'), 1);
    expect(g.place('plant', g.activeRoom, .8, .8), isTrue);
    final id = g.placements.last['id'].toString();
    expect(() => g.move(id, .5, .5), throwsStateError);
    expect(g.placements.last['x'], .8);
    final restored = GameState.fromJson(
        jsonDecode(jsonEncode(g.toJson())) as Map<String, dynamic>);
    expect(restored.placements, g.placements);
    expect(restored.owned, g.owned);
  });
}
