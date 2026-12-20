import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/world.dart';

void main() {
  test('Isometric floor coordinates round-trip at mobile and tablet sizes', () {
    for (final size in [
      const Size(320, 300),
      const Size(390, 375),
      const Size(480, 460)
    ]) {
      for (final p in [
        Offset.zero,
        const Offset(1, 0),
        const Offset(0, 1),
        const Offset(1, 1),
        const Offset(.35, .72)
      ]) {
        final back = floorCoordinates(size, floorPoint(size, p));
        expect(back.dx, closeTo(p.dx, 1e-9));
        expect(back.dy, closeTo(p.dy, 1e-9));
      }
    }
  });
  test('Moving along the right and left isometric axes', () {
    const size = Size(400, 400);
    final origin = floorPoint(size, const Offset(.5, .5));
    final right = floorPoint(size, const Offset(.6, .5));
    final left = floorPoint(size, const Offset(.5, .6));
    expect(right.dx, greaterThan(origin.dx));
    expect(left.dx, lessThan(origin.dx));
    expect(right.dy, greaterThan(origin.dy));
    expect(left.dy, greaterThan(origin.dy));
  });
}
