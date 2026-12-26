import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/layout_edit.dart';
import 'package:homeverse/placement.dart';

void main() {
  test('walking route avoids a blocking piece of furniture', () {
    final obstacles = <Map<String, dynamic>>[
      {'id': 'bed', 'x': .5, 'y': .5}
    ];
    final route = walkingRoute(.1, .5, .9, .5, obstacles);
    expect(route, isNotNull);
    expect(route!.length, greaterThan(1));
    var point = (.1, .5);
    for (final next in route) {
      expect(clearWalk(point.$1, point.$2, next.$1, next.$2, obstacles), isTrue);
      point = next;
    }
    expect(point, (.9, .5));
    expect(walkingRoute(.1, .5, .5, .5, obstacles), isNull);
    expect(walkingRoute(.1, .1, .9, .1, obstacles), [(.9, .1)]);
  });

  test('quick placement returns an available floor position', () {
    final g = GameState()..createHome('Home', 'House', ['Bedroom']);
    final room = g.activeRoom;
    g.place('bed', room, .2, .8);
    final spot = suggestedFloor(g.roomObstacles(room));
    expect(spot, isNotNull);
    expect(g.place('plant', room, spot!.$1, spot.$2), isTrue);
    final crowded = <Map<String, dynamic>>[
      for (var i = 1; i <= 19; i++)
        for (var j = 1; j <= 19; j++)
          {'id': '$i:$j', 'x': i / 20, 'y': j / 20}
    ];
    expect(suggestedFloor(crowded), isNull);
  });

  test('layout undo and redo preserve XP, stock and unrelated room changes', () {
    final g = GameState()..createHome('Home', 'House', ['Bedroom', 'Kitchen']);
    final room = g.activeRoom;
    final before = LayoutEdit.snapshot(g, room);
    g.place('bed', room, .3, .3);
    final after = LayoutEdit.snapshot(g, room);
    final edit = LayoutEdit(room, before, after);
    g.reward(20, 10);
    g.place('plant', g.rooms.last['id'].toString(), .8, .8);
    edit.apply(g, undo: true);
    expect(g.available('bed'), 1);
    expect(g.placements, hasLength(1));
    expect(g.xp, 20);
    edit.apply(g, undo: false);
    expect(g.available('bed'), 0);
    expect(LayoutEdit.snapshot(g, room), after);
    expect(g.placements, hasLength(2));
    g.rotate(g.placements.last['id'].toString());
    expect(() => edit.apply(g, undo: true), throwsStateError);
  });

  test('undo refuses to overwrite a new obstacle or insufficient stock', () {
    final g = GameState()..createHome('Home', 'House', ['Bedroom', 'Kitchen']);
    final room = g.activeRoom;
    g.place('bed', room, .3, .3);
    final before = LayoutEdit.snapshot(g, room);
    g.removePlacement(g.placements.single['id'].toString());
    final edit = LayoutEdit(room, before, LayoutEdit.snapshot(g, room));
    g.place('bed', g.rooms.last['id'].toString(), .5, .5);
    expect(() => edit.apply(g, undo: true), throwsStateError);
    expect(g.placements, hasLength(1));
  });
}
