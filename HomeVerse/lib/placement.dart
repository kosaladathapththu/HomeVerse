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
