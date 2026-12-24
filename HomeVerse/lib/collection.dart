part of 'game.dart';

enum Treasure {
  bloom('First bloom', 'Complete 1 activity', 'Grow a flower', 'Flower box'),
  fern(
      'Cozy fern', 'Complete 7 activities', 'Balance humidity', 'Indoor plant'),
  cottage('Miniature cottage', 'Complete 20 activities', 'Light the windows',
      'Patio lantern'),
  outfit('Homekeeper outfit', 'Reach level 5', 'Solve the pattern',
      'Wear the green outfit'),
  cat('Companion cat', 'Reach level 10', 'Lead the cat home',
      'Cat follows your avatar'),
  garden('Garden expansion', 'Reach level 15', 'Plan the orchard',
      'New garden room');

  final String title, requirement, mission, prize;
  const Treasure(this.title, this.requirement, this.mission, this.prize);
  bool get plant => index < 2;

  /// Actual furniture granted by the existing first-win reward.
  String? get furniturePrize => switch (this) {
        Treasure.bloom => 'flowers',
        Treasure.fern => 'plant',
        Treasure.cottage => 'lantern',
        _ => null,
      };
}

enum Care { water, feed, drain, wait, mist, vent }

class CollectionGame {
  final Treasure kind;
  int water = 4, food = 0, health = 3, growth = 0, turn = 0, humidity = 4;
  int board = 0, steps = 0;
  String note = '';
  CollectionGame(this.kind);
  factory CollectionGame.load(Treasure t, Map data) => CollectionGame(t)
    ..water = asInt(data['water'], 4)
    ..food = asInt(data['food'])
    ..health = asInt(data['health'], 3)
    ..growth = asInt(data['growth'])
    ..turn = asInt(data['turn'])
    ..humidity = asInt(data['humidity'], 4)
    ..board = asInt(data['board'])
    ..steps = asInt(data['steps'])
    ..note = data['note'] ?? '';
  Map<String, dynamic> toJson() => {
        'water': water,
        'food': food,
        'health': health,
        'growth': growth,
        'turn': turn,
        'humidity': humidity,
        'board': board,
        'steps': steps,
        'note': note
      };
  bool get fern => kind == Treasure.fern;
  bool get dead => health <= 0;
  int weather(int offset) =>
      const [-1, -2, 1, -1, -1, 1, -2, -1][(turn + offset) % 8];
  int get target => fern ? 7 : 6;
  static const walls = {2, 5, 12, 13};
  bool get outOfMoves => kind == Treasure.cat && steps >= 10 && !won;
  int get position => board & 15;
  bool get fed => board & 48 == 48;
  bool get won => switch (kind) {
        Treasure.bloom || Treasure.fern => growth >= target && !dead,
        Treasure.cottage => board == 511,
        Treasure.outfit => board == 3142,
        Treasure.cat => position == 15 && fed,
        Treasure.garden => orchardSolved,
      };
  bool get orchardSolved {
    final trees = [
      for (int i = 0; i < 16; i++)
        if (board & (1 << i) != 0) i
    ];
    if (trees.length != 4) return false;
    for (final a in trees) {
      for (final b in trees) {
        if (a == b) continue;
        final dx = (a % 4 - b % 4).abs(), dy = (a ~/ 4 - b ~/ 4).abs();
        if (dx == 0 || dy == 0 || dx == dy) return false;
      }
    }
    return true;
  }

  void care(Care action) {
    if (!kind.plant || dead || won) throw StateError('Start a new seed first.');
    if (!fern && (action == Care.mist || action == Care.vent)) {
      throw StateError('Fern only');
    }
    if (action == Care.feed) food += 2;
    if (food > 3) {
      health = 0;
      note =
          'Fertilizer burn! The roots died. Wait until nutrients fall to 1 before feeding again.';
      return;
    }
    final sky = weather(0);
    water = (water +
            sky +
            (action == Care.water
                ? 3
                : action == Care.drain
                    ? -3
                    : 0))
        .clamp(0, 10);
    if (fern) {
      humidity = (humidity +
              (sky == 1 ? 2 : -1) +
              (action == Care.mist
                  ? 3
                  : action == Care.vent
                      ? -3
                      : 0))
          .clamp(0, 10);
    }
    turn++;
    if (water < 2 || water > 8 || fern && (humidity < 2 || humidity > 8)) {
      health--;
      note = water < 2
          ? 'Dry roots. Add water.'
          : water > 8
              ? 'Waterlogged roots. Drain the pot.'
              : humidity < 2
                  ? 'The air is too dry. Mist the fronds.'
                  : 'Too damp. Vent the leaves.';
      if (dead) note = 'The plant died. $note';
    } else if (water < 3 || water > 7) {
      note = 'Growth paused. Keep water between 3 and 7.';
    } else if (fern && (humidity < 3 || humidity > 7)) {
      note = 'Growth paused. Keep humidity between 3 and 7.';
    } else if (food == 0) {
      note = 'The soil needs fertilizer.';
    } else {
      growth++;
      if (growth.isEven) food--;
      note = won
          ? (fern
              ? 'Your fern has unfurled!'
              : 'Your first flower is in bloom!')
          : 'Healthy growth! +1';
    }
  }

  void puzzle(int i) {
    if (kind.plant || won || outOfMoves || i < 0 || i >= 16) {
      throw StateError('Invalid move');
    }
    note = '';
    switch (kind) {
      case Treasure.cottage:
        if (i >= 9) throw StateError('Invalid window');
        for (int j = 0; j < 9; j++) {
          if ((i % 3 - j % 3).abs() + (i ~/ 3 - j ~/ 3).abs() <= 1) {
            board ^= 1 << j;
          }
        }
      case Treasure.outfit:
        if (i >= 4) throw StateError('Invalid fabric');
        if (board.toString().contains('${i + 1}')) return;
        board = board * 10 + i + 1;
        if (board >= 1000 && !won) {
          note = 'That pattern breaks a clue. Try a new order.';
          board = 0;
        }
      case Treasure.cat:
        if (walls.contains(i) ||
            (position % 4 - i % 4).abs() + (position ~/ 4 - i ~/ 4).abs() !=
                1) {
          note = 'Move one square up, down, left or right.';
          return;
        }
        board = (board & 48) |
            i |
            (i == 3
                ? 16
                : i == 8
                    ? 32
                    : 0);
        if (i == 15 && !fed) note = 'Find both fish before heading home.';
      case Treasure.garden:
        board ^= 1 << i;
        if (!won && board.toRadixString(2).replaceAll('0', '').length >= 4) {
          note =
              'Check each row, column and diagonal. Tap a tree to remove it.';
        }
      default:
        throw StateError('Not a puzzle');
    }
    steps++;
    if (outOfMoves) note = 'Out of moves! Reset and look for a shorter route.';
  }
}

extension CollectionPlay on GameState {
  void unlockAlbum() {
    final count = habits.history.length;
    for (final t in Treasure.values) {
      final ready = t.index < 3
          ? count >= [1, 7, 20][t.index]
          : level >= (t.index - 2) * 5;
      if (ready && habits.collectibles.add(t.title)) {
        if (t == Treasure.fern) owned['plant'] = (owned['plant'] ?? 0) + 1;
        if (t == Treasure.cottage) owned['shelf'] = (owned['shelf'] ?? 0) + 1;
      }
    }
  }

  bool earned(Treasure t) => habits.bonuses.contains('played:${t.name}');
  CollectionGame activity(Treasure t) => activities[t] ?? CollectionGame(t);
  bool play(Treasure t, {Care? care, int? tile, bool reset = false}) {
    if (!habits.collectibles.contains(t.title)) throw StateError('Locked');
    if (reset) {
      activities[t] = CollectionGame(t);
      return false;
    }
    final a = activities.putIfAbsent(t, () => CollectionGame(t));
    if (t.plant) {
      a.care(care!);
    } else {
      a.puzzle(tile!);
    }
    if (!a.won || !habits.bonuses.add('played:${t.name}')) return false;
    reward(20, 30);
    switch (t) {
      case Treasure.bloom:
      case Treasure.fern:
      case Treasure.cottage:
        final id = t.furniturePrize!;
        owned[id] = (owned[id] ?? 0) + 1;
      case Treasure.outfit:
        avatarOutfit = 'Green';
      case Treasure.cat:
        catFollows = true;
      case Treasure.garden:
        addRoom('Orchard', 'Garden');
    }
    addAlert(t.title, '${t.prize} • +20 XP and 30 coins');
    return true;
  }
}
