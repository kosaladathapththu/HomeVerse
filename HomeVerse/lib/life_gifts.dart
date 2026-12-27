import 'game.dart';

enum GiftMetric { home, calendar, days }

/// Lifetime goals, not streaks. Resting or skipping never resets progress.
class LifeGift {
  final String id, title, requirement, furnitureId;
  final GiftMetric metric;
  final int target;
  const LifeGift(this.id, this.title, this.requirement, this.furnitureId,
      this.metric, this.target);

  String get key => 'life-gift:$id';
  bool claimed(GameState g) => g.habits.bonuses.contains(key);
}

const lifeGifts = [
  LifeGift('first-home-steps', 'Little home wins', 'Confirm 5 home activities',
      'nightstand', GiftMetric.home, 5),
  LifeGift('first-plans', 'My own plans', 'Confirm 5 personal tasks or events',
      'desk', GiftMetric.calendar, 5),
  LifeGift('five-days', 'A little every day', 'Be active on 5 different days',
      'beanbag', GiftMetric.days, 5),
  LifeGift('home-care', 'Home caretaker', 'Confirm 25 home activities',
      'wardrobe', GiftMetric.home, 25),
  LifeGift('life-planner', 'Life planner', 'Confirm 20 personal tasks or events',
      'shelf', GiftMetric.calendar, 20),
  LifeGift('twenty-days', 'My growing home', 'Be active on 20 different days',
      'sofa', GiftMetric.days, 20),
];

/// Only actual saved confirmations and once-per-occurrence calendar reward
/// records count. Calendar edits/deletion do not erase previously earned
/// historical progress. No mini-game, chest, or skipped activity counts.
class LifeGiftProgress {
  final int home, calendar, days;
  const LifeGiftProgress(this.home, this.calendar, this.days);

  factory LifeGiftProgress.read(GameState g, DateTime now) {
    final homeKeys = <String>{}, calendarKeys = <String>{}, dates = <String>{};
    final today = dayKey(now);
    bool validDate(Object? value) {
      if (value is! String || value.length != 10) return false;
      final parsed = DateTime.tryParse(value);
      return parsed != null && dayKey(parsed) == value &&
          value.compareTo(today) <= 0;
    }

    for (final row in g.habits.history) {
      final key = row['key'], date = row['date'];
      if (key is String && key.isNotEmpty && validDate(date)) {
        homeKeys.add(key);
        dates.add(date as String);
      }
    }
    for (final row in g.habits.transactions) {
      final id = row['id'], date = row['date'];
      if (id is String && id.startsWith('calendar:') &&
          g.habits.bonuses.contains(id) && validDate(date)) {
        calendarKeys.add(id);
        dates.add(date as String);
      }
    }
    return LifeGiftProgress(homeKeys.length, calendarKeys.length, dates.length);
  }

  int count(LifeGift gift) => switch (gift.metric) {
        GiftMetric.home => home,
        GiftMetric.calendar => calendar,
        GiftMetric.days => days,
      };
}

bool claimLifeGift(GameState game, String id, DateTime now) {
  final gift = lifeGifts.where((g) => g.id == id).firstOrNull;
  if (gift == null || gift.claimed(game) ||
      LifeGiftProgress.read(game, now).count(gift) < gift.target) {
    return false;
  }
  if (!furniture.any((item) => item.id == gift.furnitureId)) return false;
  if (!game.habits.bonuses.add(gift.key)) return false;
  game.awardFurniture(gift.furnitureId);
  game.addAlert('Life gift collected',
      '${gift.title} · ${itemById(gift.furnitureId).name} added to Build!',
      unique: gift.key);
  return true;
}
