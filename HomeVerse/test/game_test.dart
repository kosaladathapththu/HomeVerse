import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';

GameState sample() {
  final g = GameState(name: 'Test');
  g.createHome('Cozy house', 'House', ['Bedroom', 'Kitchen']);
  return g;
}

void main() {
  test('existing homes get new items once and keep purchases', () {
    final save = sample().toJson();
    save['owned'] = {'bed': 3, 'woodbed': 1, 'plant': 1};
    final g = GameState.fromJson(save);
    expect(g.available('bed'), 3);
    expect(g.available('woodbed'), 1);
    expect(g.available('chair'), 2);
    expect(g.buy(itemById('chair')), isTrue);
    expect(g.coins, 185);
    expect(g.place('chair', g.activeRoom, .5, .5), isTrue);
    final restored = GameState.fromJson(g.toJson());
    expect(restored.available('chair'), 2);
    expect(restored.owned, g.owned);
  });

  test('every starter piece can be used in each room type', () {
    for (final type in roomTypes) {
      for (final id in starterFurniture.keys) {
        final g = GameState()..createHome('Home', 'House', [type]);
        expect(itemById(id).id, id);
        expect(g.place(id, g.activeRoom, .5, .5), isTrue);
      }
    }
  });

  test('new home includes starter coins and inventory', () {
    final g = sample();
    expect(g.rooms.length, 2);
    expect(g.coins, 250);
    expect(g.available('bed'), 1);
    expect(g.level, 1);
  });
  test('mission can only reward once per day', () {
    final g = sample();
    final date = DateTime(2026, 1, 1);
    expect(g.completeMission('clean', now: date), true);
    expect(g.completeMission('clean', now: date), false);
    expect(g.xp, 20);
    expect(g.coins, 260);
    expect(g.completeMission('clean', now: DateTime(2026, 1, 2)), true);
  });
  test('energy mission requires a reading and same date overwrites', () {
    final g = sample();
    final date = DateTime(2026, 1, 1);
    expect(g.completeMission('energy', now: date), false);
    g.recordEnergy(dayKey(date), 4, 30);
    g.recordEnergy(dayKey(date), 5, 30);
    expect(g.energy.length, 1);
    expect(g.energy.first['kwh'], 5);
    expect(g.completeMission('energy', now: date), true);
  });
  test('daily bonus is granted once', () {
    final g = sample();
    final date = DateTime(2026, 1, 1);
    g.recordEnergy(dayKey(date), 5, 30);
    for (final m in dailyMissions) {
      expect(g.completeMission(m.id, now: date), true);
    }
    expect(g.streak, 1);
    expect(g.gems, 1);
    expect(
        g.coins, 250 + dailyMissions.fold<int>(0, (s, m) => s + m.coins) + 30);
    expect(g.completeMission('clean', now: date), false);
  });
  test('shop and placement enforce available balance and ownership', () {
    final g = sample();
    final sofa = itemById('sofa');
    expect(g.buy(sofa), true);
    expect(g.coins, 50);
    expect(g.buy(sofa), false);
    expect(g.place('sofa', g.activeRoom, .5, .6), true);
    expect(g.place('sofa', g.activeRoom, .2, .2), false);
    final id = g.placements.first['id'].toString();
    g.move(id, .8, .8);
    g.rotate(id);
    expect(g.placements.first['x'], .8);
    expect(g.placements.first['rotation'], 1);
    g.removePlacement(id);
    expect(g.available('sofa'), 1);
  });
  test('service moves due date and blocks repeat rewards same day', () {
    final g = sample();
    g.addAppliance({
      'name': 'AC',
      'room': g.activeRoom,
      'nextService': '2026-01-01',
      'interval': 30
    });
    final a = g.appliances.first;
    final id = a['id'].toString();
    g.service(id, 'Technician visit', now: DateTime(2026, 1, 1));
    expect(a['nextService'], '2026-01-31');
    expect(g.xp, 60);
    expect(() => g.service(id, 'repeat', now: DateTime(2026, 1, 1)),
        throwsStateError);
  });
  test('achievement reward cannot be claimed twice', () {
    final g = sample();
    expect(g.claim(goals.first), true);
    expect(g.claim(goals.first), false);
    expect(g.coins, 300);
    expect(g.gems, 1);
  });
  test('JSON save round trip preserves rooms, rewards, furniture', () {
    final g = sample();
    g.completeMission('clean');
    g.place('bed', g.activeRoom, .4, .5);
    g.claim(goals.first);
    final restored = GameState.fromJson(
        Map<String, dynamic>.from(jsonDecode(jsonEncode(g.toJson())) as Map));
    expect(restored.homeName, g.homeName);
    expect(restored.coins, g.coins);
    expect(restored.placements.first['item'], 'bed');
    expect(restored.completed, g.completed);
    expect(restored.claimed, g.claimed);
  });
  test('invalid energy is rejected', () {
    final g = sample();
    expect(() => g.recordEnergy('2026-01-01', -2, 30), throwsArgumentError);
  });
}
