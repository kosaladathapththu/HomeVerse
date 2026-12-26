import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/album_games.dart';
import 'package:homeverse/game.dart';
import 'package:flutter/material.dart';
import 'package:homeverse/life_progress.dart';
import 'package:homeverse/studio.dart';
import 'package:homeverse/habit_screens.dart';
import 'package:homeverse/home_screens.dart' show BuilderScreen;
import 'package:homeverse/services.dart';
import 'package:homeverse/theme.dart';
import 'habit_flow_test.dart' show MemoryStore;

class StudioStore extends MemoryStore {
  @override
  Future<List<({String id, String name, int wins})>> studioRanks() async =>
      [for (var i = 0; i < 3; i++) (id: '$i', name: 'Player $i', wins: 3 - i)];
  @override
  Future<List<Map<String, Object?>>> inbox(String id) async => [];
}

void main() {
  testWidgets('Rewards offers all albums and opens a saved gift after a win',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = StudioStore();
    final c = GameController(store, ReminderService())..accountId = '0';
    c.game
      ..sound = false
      ..haptics = false
      ..createHome('Home', 'House', ['Living room']);
    c.game.habits.bonuses.add(stageKey(0));
    await tester
        .pumpWidget(MaterialApp(theme: homeTheme(), home: HabitRewards(c)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('9 – 12'));
    expect(find.text('Rose cottage'), findsOneWidget);
    await tap(find.text('1 – 4'));
    await tap(find.text('Sunroom'));
    await tap(find.text('2. Lights'));
    for (final i in [0, 1, 2, 3, 4, 5]) {
      await tap(find.byKey(ValueKey('studio-tile-$i')));
    }
    expect(cleared((await store.load('0'))!, 1), isTrue);
    await tap(find.text('Open gift'));
    expect(find.text('Gift a copy'), findsOneWidget);
    await tap(find.text('Place in my home'));
    expect(find.byType(BuilderScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  testWidgets('Small phone shows podium, albums and playable stage',
      (tester) async {
    tester.view.physicalSize = const Size(340, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GameController(StudioStore(), ReminderService())..accountId = '0';
    await tester.pumpWidget(MaterialApp(theme: homeTheme(), home: Studio(c)));
    await tester.pumpAndSettle();
    expect(find.text('#3  Player 2'), findsOneWidget);
    await tester.tap(find.text('Sunroom'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1. Memory'));
    await tester.pumpAndSettle();
    expect(find.text('13 turns left'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  test('Active day quests count distinct days and pay once', () {
    final g = GameState();
    final now = DateTime(2026, 12, 26);
    for (final monthly in [true, false]) {
      expect(LifeQuest(monthly).claim(g, now), isFalse);
    }
    for (int day = 1; day <= 26; day++) {
      g.habits.history
          .add({'key': 'task$day', 'date': dayKey(DateTime(2026, 12, day))});
    }
    final before = g.gems;
    for (final monthly in [true, false]) {
      expect(LifeQuest(monthly).claim(g, now), isTrue);
      expect(LifeQuest(monthly).claim(g, now), isFalse);
    }
    expect(g.gems, before + 6);
  });
  test('All 60 stages are solvable, pay once and survive reload', () {
    final paths = <int, List<int>>{0: []};
    var frontier = [0];
    for (int d = 1; d <= 7; d++) {
      final next = <int>[];
      for (final mask in frontier) {
        for (int i = 0; i < 16; i++) {
          final child = flip(mask, i);
          if (paths.containsKey(child)) continue;
          paths[child] = [...paths[mask]!, i];
          next.add(child);
        }
      }
      frontier = next;
    }
    var g = GameState(name: 'Player');
    expect(studioSize, 60);
    for (int i = 0; i < studioSize; i++) {
      final r = StudioRound(i);
      expect(available(g, i), isTrue);
      expect(r.collect(g), isFalse);
      if (r.sweep) {
        const solutions = [
          [7, 8, 13, 18, 19, 14, 9, 4, 3, 2, 1, 6, 11, 16, 17, 22, 23],
          [0, 1, 2, 3, 8, 13, 14, 19, 24, 23, 18, 17, 12, 7, 6, 5, 10],
          [3, 4, 9, 8, 13, 14, 19, 24, 23, 18, 17, 12, 11, 16, 15, 10, 5, 0],
          [5, 0, 1, 6, 11, 10, 15, 16, 21, 22, 23, 18, 17, 12, 7, 8, 3, 4],
          [8, 13, 12, 7, 6, 11, 10, 15, 16, 17, 22, 23, 18, 19, 14, 9, 4, 3, 2],
          [
            14,
            19,
            24,
            23,
            18,
            17,
            22,
            21,
            20,
            15,
            16,
            11,
            10,
            5,
            0,
            1,
            6,
            7,
            12
          ],
          [
            24,
            23,
            22,
            17,
            16,
            15,
            10,
            11,
            6,
            5,
            0,
            1,
            2,
            7,
            8,
            3,
            4,
            9,
            14,
            19
          ],
          [
            16,
            17,
            18,
            13,
            8,
            3,
            4,
            9,
            14,
            19,
            24,
            23,
            22,
            21,
            20,
            15,
            10,
            5,
            0,
            1
          ],
          [
            4,
            3,
            8,
            9,
            14,
            19,
            24,
            23,
            18,
            17,
            22,
            21,
            20,
            15,
            10,
            11,
            6,
            5,
            0,
            1,
            2
          ],
          [
            10,
            11,
            16,
            15,
            20,
            21,
            22,
            23,
            24,
            19,
            18,
            13,
            8,
            9,
            4,
            3,
            2,
            7,
            6,
            1,
            0
          ],
          [
            16,
            17,
            18,
            19,
            24,
            23,
            22,
            21,
            20,
            15,
            10,
            11,
            6,
            5,
            0,
            1,
            2,
            3,
            4,
            9,
            8
          ],
          [
            11,
            12,
            7,
            8,
            9,
            4,
            3,
            2,
            1,
            6,
            5,
            10,
            15,
            20,
            21,
            22,
            17,
            18,
            23,
            24,
            19
          ]
        ];
        for (final tile in solutions[i ~/ 5].skip(1)) {
          r.choose(tile);
        }
      } else if (r.memory) {
        expect(r.cards.length, r.stage == 0 ? 12 : 16);
        for (final id in r.cards.toSet()) {
          r.choose(r.cards.indexOf(id));
          r.choose(r.cards.lastIndexOf(id));
        }
      } else {
        final path = paths[r.board]!;
        expect(path.length, r.stage == 1 ? 6 : 7);
        for (final j in path) {
          r.choose(j);
        }
      }
      expect(r.won, isTrue);
      expect(r.collect(g), isTrue);
      g = GameState.fromJson(g.toJson());
      expect(r.collect(g), isFalse);
      expect(cleared(g, i), isTrue);
    }
    expect(g.habits.states, isEmpty);
  });
  test('Expert rounds stop on failure and cannot bypass locks', () {
    final g = GameState(name: 'Player');
    final r = StudioRound(3);
    for (int i = 0; i < 10; i++) {
      r.choose(0);
    }
    expect(r.moves, 7);
    expect(r.won, isFalse);
    expect(available(g, 3), isFalse);
    final m = StudioRound(2);
    final other = m.cards.indexWhere((v) => v != m.cards.first);
    for (int i = 0; i < 20; i++) {
      m.choose(0);
      m.choose(other);
      m.hide();
    }
    expect(m.moves, 15);
    expect(m.collect(g), isFalse);
  });
}
