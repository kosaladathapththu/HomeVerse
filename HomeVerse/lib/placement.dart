import 'dart:math' as math;

/// Shared, resolution independent floor rules for building and exploration.
double snapFloor(double value) => (value * 20).round() / 20;

bool clearFloor(double x, double y, Iterable<Map<String, dynamic>> objects,
    {String? ignore, double radius = .14}) {
  if (!x.isFinite || !y.isFinite || x < .05 || y < .05 || x > .95 || y > .95) {
    return false;
  }
  return objects.every((p) {
    if (p['id'] == ignore) return true;
    final px = (p['x'] as num?)?.toDouble() ?? .5;
    final py = (p['y'] as num?)?.toDouble() ?? .5;
    return math.pow(x - px, 2) + math.pow(y - py, 2) >= radius * radius;
  });
}

/// Sample the entire walking segment, preventing movement through furniture.
bool clearWalk(double x, double y, double tx, double ty,
    Iterable<Map<String, dynamic>> objects) {
  final steps = (math.max((tx - x).abs(), (ty - y).abs()) / .025).ceil();
  for (var i = 1; i <= steps; i++) {
    final t = i / steps;
    if (!clearFloor(x + (tx - x) * t, y + (ty - y) * t, objects, radius: .12)) {
      return false;
    }
  }
  return true;
}

/// Find a convenient free tile without moving any existing objects.
(double, double)? suggestedFloor(Iterable<Map<String, dynamic>> objects,
    {String? ignore}) {
  final blocked = objects.toList();
  // Prefer the perimeter; keep a little open space in the middle.
  final tiles = <(double, double)>[
    for (final x in [.2, .8, .35, .65, .5])
      for (final y in [.8, .2, .65, .35, .5]) (x, y),
    for (var x = 2; x <= 18; x++)
      for (var y = 2; y <= 18; y++) (x / 20, y / 20),
  ];
  for (final (x, y) in tiles) {
    if (clearFloor(x, y, blocked, ignore: ignore)) return (x, y);
  }
  return null;
}

/// Bounded grid routing with segment collision checks. The returned points
/// exclude the start and include the exact destination. Null means no route.
List<(double, double)>? walkingRoute(
    double x, double y, double tx, double ty,
    Iterable<Map<String, dynamic>> objects) {
  final blocked = objects.toList();
  if (![x, y, tx, ty].every((n) => n.isFinite) ||
      !clearFloor(tx, ty, blocked, radius: .12)) {
    return null;
  }
  final start = (x, y), target = (tx, ty);
  bool clear((double, double) a, (double, double) b) =>
      clearWalk(a.$1, a.$2, b.$1, b.$2, blocked);
  if (clear(start, target)) return [target];
  // At most 81 nodes, independent of screen size.
  final nodes = <(double, double)>[
    for (int i = 1; i <= 9; i++)
      for (int j = 1; j <= 9; j++)
        if (clearFloor(i / 10, j / 10, blocked, radius: .12))
          (i / 10, j / 10),
  ];
  final queue = <(double, double)>[];
  final parents = <(double, double), (double, double)>{};
  for (final node in nodes) {
    if (node != start && clear(start, node)) {
      queue.add(node);
      parents[node] = start;
    }
  }
  for (var head = 0; head < queue.length; head++) {
    final node = queue[head];
    if (clear(node, target)) {
      final reversed = <(double, double)>[target, node];
      var cursor = node;
      while (parents[cursor] != start) {
        cursor = parents[cursor]!;
        reversed.add(cursor);
      }
      final path = reversed.reversed.toList();
      final result = <(double, double)>[];
      var current = start;
      var next = 0;
      while (next < path.length) {
        var far = path.length - 1;
        while (far > next && !clear(current, path[far])) {
          far--;
        }
        current = path[far];
        result.add(current);
        next = far + 1;
      }
      return result;
    }
    for (final neighbor in nodes) {
      if (neighbor == start || parents.containsKey(neighbor)) continue;
      if ((node.$1 - neighbor.$1).abs() > .101 ||
          (node.$2 - neighbor.$2).abs() > .101) {
        continue;
      }
      if (clear(node, neighbor)) {
        parents[neighbor] = node;
        queue.add(neighbor);
      }
    }
  }
  return null;
}
