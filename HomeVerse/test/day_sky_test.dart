import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/day_sky.dart';
import 'package:flutter/material.dart';
import 'package:homeverse/theme.dart';

void main() {
  test('sky labels remain legible across the whole day', () {
    double contrast(Color light, Color dark) =>
        (light.computeLuminance() + .05) / (dark.computeLuminance() + .05);
    for (int minute = 0; minute < 1440; minute += 5) {
      final sky = DaySky(DateTime(2026, 12, 27, 0, minute));
      expect(contrast(Colors.white, sky.toolbar), greaterThanOrEqualTo(4.5));
      for (final background in [
        sky.sky,
        sky.horizon,
        sky.ground,
        Colors.white
      ]) {
        expect(
            contrast(
                Colors.white, Color.alphaBlend(SkyPanel.shade, background)),
            greaterThanOrEqualTo(4.5));
      }
    }
    expect(contrast(cream, forest), greaterThanOrEqualTo(4.5));
    expect(contrast(cream, muted), greaterThanOrEqualTo(4.5));
  });

  DaySky at(int hour, [int minute = 0]) =>
      DaySky(DateTime(2026, 12, 27, hour, minute));

  test('sun and moon cross the sky on opposite local half-days', () {
    expect(at(6).sun, 0);
    expect(at(12).sun, .5);
    expect(at(18).sun, 1);
    expect(at(18).moon, 0);
    expect(at(0).moon, .5);
    expect(at(6).moon, 1);
    expect(at(23, 59).moon, closeTo(at(0).moon, .002));
    expect(at(12).moon, lessThan(0));
  });

  test('sky changes gradually through dawn and dusk', () {
    expect(at(5).daylight, 0);
    expect(at(5, 30).daylight, .25);
    expect(at(6).twilight, 1);
    expect(at(7).daylight, 1);
    expect(at(17).daylight, 1);
    expect(at(18).twilight, 1);
    expect(at(18, 30).daylight, .25);
    expect(at(19).daylight, 0);
    expect(at(6).sky, isNot(at(18).sky));
    expect(at(23, 59).zenith, at(0).zenith);
  });
}
