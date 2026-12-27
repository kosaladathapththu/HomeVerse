import 'game.dart';

const decks = [
  ['bed', 'lamp', 'wardrobe'],
  ['sofa', 'tv', 'plant', 'coffee'],
  ['island', 'fridge', 'herbs', 'dining', 'stool'],
  ['vanity', 'mirror', 'towels', 'heater', 'hamper', 'plant'],
  ['bench', 'flowers', 'hedge', 'topiary', 'lantern', 'chair'],
  ['washer', 'hamper', 'shelf', 'heater', 'stool', 'fan', 'towels', 'ac'],
  ['desk', 'shelf', 'chair', 'reading', 'plant', 'fan', 'beanbag', 'floorlamp'],
];

enum Turn { first, miss, match, won, lost }

class MatchRound {
  final int stage;
  final List<String> cards;
  final matched = <int>{};
  int? first, second;
  int moves = 0;
  MatchRound(this.stage)
      : cards = [...decks[stage], ...decks[stage]]..shuffle();
  int get pairs => cards.length ~/ 2;
  int get limit =>
      stage >= 5 ? pairs + 6 : pairs * 2 + (stage.isEven && stage > 2 ? 0 : 1);
  int get stars => moves <= pairs + pairs ~/ 2
      ? 3
      : moves <= limit - (stage >= 5 ? 1 : 2)
          ? 2
          : 1;
  Turn flip(int i) {
    if (second != null || matched.contains(i) || i == first || moves >= limit) {
      throw StateError('Card unavailable');
    }
    if (first == null) {
      first = i;
      return Turn.first;
    }
    second = i;
    moves++;
    final same = cards[first!] == cards[i];
    if (same) matched.addAll([first!, i]);
    if (matched.length == cards.length) return Turn.won;
    if (moves == limit) return Turn.lost;
    return same ? Turn.match : Turn.miss;
  }

  void closePair() {
    first = null;
    second = null;
  }
}

extension MatchProgress on GameState {
  bool unlocked(int i) => i == 0 || matchStars.containsKey(roomTypes[i - 1]);
  int get totalStars => matchStars.values.fold(0, (a, b) => a + b);
  String finishMatch(MatchRound round, {DateTime? now}) {
    final i = round.stage;
    if (!unlocked(i) || round.matched.length != round.cards.length) {
      throw StateError('Finish this room first');
    }
    final room = roomTypes[i];
    final best = matchStars[room] ?? 0;
    final prize = i == decks.length - 1 && best == 0;
    if (round.stars > best) matchStars[room] = round.stars;
    if (matchDays[room] == dayKey(now)) {
      return round.stars > best
          ? 'New personal best!'
          : 'Daily prize already collected';
    }
    matchDays[room] = dayKey(now);
    reward(10, 15 + 5 * i);
    if (prize) awardFurniture('floorlamp');
    final gem = round.stars == 3;
    if (gem) gems++;
    return '+${15 + 5 * i} coins   +10 XP${gem ? "   +1 gem" : ""}${prize ? "\nFloor lamp added to Build!" : ""}';
  }
}
