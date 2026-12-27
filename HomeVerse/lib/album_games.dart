import 'dart:math';
import 'game.dart';

const books = [
  ('Sunroom', ['plant', 'flowers', 'bench', 'topiary'], 949, 29109),
  ('Book nook', ['reading', 'chair', 'desk', 'shelf'], 59478, 64146),
  ('Moon garden', ['herbs', 'hedge', 'lantern', 'bench'], 8462, 58333),
  ('Sweet dreams', ['lamp', 'nightstand', 'dresser', 'woodbed'], 5463, 40043),
  ('Tea house', ['stool', 'coffee', 'dining', 'island'], 23078, 21016),
  ('Spa retreat', ['towels', 'hamper', 'mirror', 'vanity'], 54025, 18783),
  ('Loft living', ['beanbag', 'floorlamp', 'sofa', 'tv'], 26317, 37741),
  ('Royal suite', ['mirror', 'dresser', 'bed', 'wardrobe'], 37119, 28403),
  ('Baker’s loft', ['herbs', 'stool', 'island', 'fridge'], 4500, 56638),
  ('Cinema club', ['beanbag', 'coffee', 'tv', 'sofa'], 9636, 16358),
  ('Rose cottage', ['flowers', 'lantern', 'hedge', 'bench'], 13188, 53110),
  ('Artist’s attic', ['reading', 'desk', 'mirror', 'shelf'], 59012, 22041)
];
final studioSize = books.length * 5;
String stageKey(int level) => 'studio:$level';
bool cleared(GameState g, int level) =>
    g.habits.bonuses.contains(stageKey(level));
const routes = [
  [7, 23, 0, 5, 10, 12, 15, 20, 21, 24],
  [0, 10, 4, 9, 11, 15, 16, 20, 21, 22],
  [3, 0, 1, 2, 6, 7, 20, 21, 22],
  [5, 4, 2, 9, 13, 14, 19, 20, 24],
  [8, 2, 0, 1, 5, 20, 21, 24],
  [14, 12, 2, 3, 4, 8, 9, 13],
  [24, 19, 12, 13, 18, 20, 21],
  [16, 1, 2, 6, 7, 11, 12],
  [4, 2, 7, 12, 13, 16],
  [10, 0, 5, 12, 14, 17],
  [16, 8, 7, 12, 13, 14],
  [11, 19, 0, 13, 14, 16]
];
String prize(int level) => level % 5 == 4
    ? const [
        'hedge',
        'beanbag',
        'topiary',
        'wardrobe',
        'fridge',
        'washer',
        'dresser',
        'sofa',
        'dining',
        'floorlamp',
        'topiary',
        'dresser'
      ][level ~/ 5]
    : books[level ~/ 5].$2[level % 5];
bool available(GameState g, int level) =>
    level % 5 == 0 || cleared(g, level - 1);
int flip(int board, int i) {
  for (var j = 0; j < 16; j++) {
    if ((i % 4 - j % 4).abs() + (i ~/ 4 - j ~/ 4).abs() <= 1) board ^= 1 << j;
  }
  return board;
}

class StudioRound {
  final int level;
  int get stage => level % 5;
  bool get sweep => stage == 4;
  List<int> get room => routes[level ~/ 5];
  bool get memory => !sweep && stage.isEven;
  bool canSweep(int i) =>
      i >= 0 &&
      i < 25 &&
      !matched.contains(i) &&
      !room.skip(2).contains(i) &&
      (i % 5 - first! % 5).abs() + (i ~/ 5 - first! ~/ 5).abs() == 1;
  int get limit => sweep ? 26 - room.length : [13, 8, 15, 7][stage];
  final List<String> cards = [];
  final matched = <int>{};
  int? first, second;
  int moves = 0, board = 0;
  bool get won => sweep
      ? first == room[1] && moves == limit
      : memory
          ? matched.length == cards.length
          : board == 0;
  bool get over => sweep
      ? (first == room[1] || !List.generate(25, (i) => i).any(canSweep))
      : won || moves >= limit;
  StudioRound(this.level, {Random? random}) {
    if (sweep) {
      first = room.first;
      matched.add(first!);
      return;
    }
    final book = books[level ~/ 5];
    board = stage == 1 ? book.$3 : book.$4;
    final faces = {
      ...book.$2,
      ...books[(level ~/ 5 + 1) % books.length].$2,
      ...books.first.$2
    }.take(stage == 0 ? 6 : 8);
    cards.addAll([...faces, ...faces]..shuffle(random));
  }
  void choose(int i) {
    if (sweep) {
      if (!over && canSweep(i)) {
        first = i;
        matched.add(i);
        moves++;
      }
      return;
    }
    if (over || i < 0 || i >= (memory ? cards.length : 16) || second != null) {
      return;
    }
    if (!memory) {
      board = flip(board, i);
      moves++;
      return;
    }
    if (matched.contains(i) || first == i) return;
    if (first == null) {
      first = i;
      return;
    }
    moves++;
    if (cards[first!] == cards[i]) {
      matched.addAll([first!, i]);
      first = null;
    } else {
      second = i;
    }
  }

  void hide() {
    if (second != null) {
      first = second = null;
    }
  }

  bool collect(GameState g) {
    if (!won ||
        !available(g, level) ||
        !g.habits.bonuses.add(stageKey(level))) {
      return false;
    }
    g.awardFurniture(prize(level));
    return true;
  }
}
