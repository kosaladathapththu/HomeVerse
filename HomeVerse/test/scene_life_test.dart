import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/scene_life.dart';

void main() {
  test('virtual lighting periods have clear local-time boundaries', () {
    ScenePeriod at(int h) => scenePeriod(DateTime(2026, 12, 24, h));
    expect(at(0), ScenePeriod.night);
    expect(at(5), ScenePeriod.night);
    expect(at(6), ScenePeriod.morning);
    expect(at(9), ScenePeriod.morning);
    expect(at(10), ScenePeriod.day);
    expect(at(16), ScenePeriod.day);
    expect(at(17), ScenePeriod.evening);
    expect(at(18), ScenePeriod.evening);
    expect(at(19), ScenePeriod.night);
    expect(at(23), ScenePeriod.night);
  });

  test('collectible furniture rewards map to real catalog entries', () {
    expect(Treasure.bloom.furniturePrize, 'flowers');
    expect(Treasure.fern.furniturePrize, 'plant');
    expect(Treasure.cottage.furniturePrize, 'lantern');
    expect(Treasure.cat.furniturePrize, isNull);
    expect(Treasure.outfit.furniturePrize, isNull);
    expect(Treasure.garden.furniturePrize, isNull);
    for (final treasure in Treasure.values) {
      final id = treasure.furniturePrize;
      if (id != null) expect(furniture.any((item) => item.id == id), isTrue);
    }
  });

  testWidgets('room atmosphere settles and respects reduced motion', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: SizedBox(width: 300, height: 300,
                child: RoomAtmosphere(period: ScenePeriod.day, garden: true)))));
    await tester.pumpAndSettle();
    expect(find.byType(RoomAtmosphere), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
