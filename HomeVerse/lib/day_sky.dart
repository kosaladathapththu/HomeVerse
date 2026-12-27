import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A local-clock game cycle. The two arcs meet at 06:00 and 18:00.
class DaySky {
  final double hour;
  DaySky(DateTime local)
      : hour = local.hour + local.minute / 60 + local.second / 3600;

  double get daylight => ((6.0 - (hour - 12).abs()) / 2 + .5).clamp(0, 1);
  double get twilight => 1 - (daylight * 2 - 1).abs();
  bool get morning => hour < 12;
  double get sun => (hour - 6) / 12;
  double get moon => ((hour + 12) % 24 - 6) / 12;

  Color blend(int night, int day, int dawn, int dusk) => Color.lerp(
      Color.lerp(Color(night), Color(day), daylight),
      Color(morning ? dawn : dusk),
      twilight)!;

  Color get toolbar => Color.lerp(zenith, const Color(0xff061735), .32)!;
  Color get zenith => blend(0xff101940, 0xff147dcc, 0xff695097, 0xff593575);
  Color get sky => blend(0xff283974, 0xff70d5ff, 0xfffa9893, 0xffee7461);
  Color get horizon => blend(0xff514984, 0xffe6f9ce, 0xffffe3a0, 0xffffbd59);
  Color get ground => blend(0xff153453, 0xfffff2cd, 0xfffcc893, 0xffbe7191);

  void stars(Canvas canvas, Size size) {
    if (daylight == 1) return;
    final pen = Paint();
    for (int i = 0; i < 78; i++) {
      final at = Offset(((i * 137 + 17) % 313) / 313 * size.width,
          ((i * 83 + 13) % 199) / 199 * size.height);
      pen.color =
          Colors.white.withValues(alpha: (1 - daylight) * (.35 + i % 5 * .13));
      canvas.drawCircle(at, i % 7 == 0 ? 1.4 : .8, pen);
      if (i % 7 == 0) {
        canvas.drawLine(at - const Offset(0, 3), at + const Offset(0, 3), pen);
        canvas.drawLine(at - const Offset(2, 0), at + const Offset(2, 0), pen);
      }
    }
  }
}

class SkyArc extends CustomPainter {
  final DaySky time;
  SkyArc(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [time.horizon.withValues(alpha: 0), time.horizon])
              .createShader(Offset.zero & size));
    void orb(double t, bool sun) {
      if (t < -.05 || t > 1.05) return;
      final below = math.max(0.0, (t - .5).abs() - .5);
      final center = Offset(w * (.08 + .84 * t),
          h - 7 - (h - 29) * math.sin(math.pi * t) + below * 440);
      final light = sun ? const Color(0xffffec75) : const Color(0xffe4faff);
      final halo = Rect.fromCircle(center: center, radius: 43);
      canvas.drawCircle(
          center,
          43,
          Paint()
            ..shader = RadialGradient(colors: [
              light.withValues(alpha: .84),
              light.withValues(alpha: 0)
            ]).createShader(halo));
      if (sun) {
        for (int i = 0; i < 12; i++) {
          final v = Offset.fromDirection(i * math.pi / 6);
          canvas.drawLine(
              center + v * 16,
              center + v * 20,
              Paint()
                ..color = light
                ..strokeWidth = 2.3
                ..strokeCap = StrokeCap.round);
        }
      }
      canvas.drawCircle(
          center,
          13,
          Paint()
            ..shader = RadialGradient(
                center: const Alignment(-.32, -.4),
                radius: .8,
                colors: [
                  Colors.white,
                  light,
                  sun ? Colors.orange : const Color(0xff9bb4ed)
                ]).createShader(Rect.fromCircle(center: center, radius: 13)));
      if (!sun) {
        for (final p in [
          const Offset(-6, -3),
          const Offset(2, 6),
          const Offset(6, -5)
        ]) {
          canvas.drawCircle(
              center + p, 2.7, Paint()..color = const Color(0x403f66ad));
        }
      }
    }

    orb(time.sun, true);
    orb(time.moon, false);
    for (int row = 0; row < 2; row++) {
      final ridge = Path()..moveTo(0, h);
      for (double x = 0; x <= w + 2; x += 2) {
        ridge.lineTo(
            x,
            h -
                6 +
                row * 5 +
                3 * math.sin(x * .035 + row) +
                2 * math.cos(x * .07));
      }
      ridge.lineTo(w, h);
      canvas.drawPath(
          ridge..close(),
          Paint()
            ..color = row == 0
                ? time.blend(0xff303b70, 0xff8ec957, 0xffb7828a, 0xffb45c73)
                : time.blend(0xff182c50, 0xff419d58, 0xff70557a, 0xff643f6d));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SkyArc oldDelegate) => oldDelegate.time.hour != time.hour;
}
