import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Virtual atmosphere only: this never reports the state of a real light.
enum ScenePeriod { morning, day, evening, night }

ScenePeriod scenePeriod(DateTime local) {
  if (local.hour < 6 || local.hour >= 19) return ScenePeriod.night;
  if (local.hour < 10) return ScenePeriod.morning;
  if (local.hour < 17) return ScenePeriod.day;
  return ScenePeriod.evening;
}

String scenePeriodLabel(ScenePeriod period) => switch (period) {
      ScenePeriod.morning => 'Morning glow',
      ScenePeriod.day => 'Sunny home',
      ScenePeriod.evening => 'Golden hour',
      ScenePeriod.night => 'Cozy night',
    };

/// One isolated paint layer per active room. No images, timers or save writes.
class RoomAtmosphere extends StatefulWidget {
  final ScenePeriod period;
  final bool garden, lightsConfirmedOff, animate;
  final bool rain, fan, open, lamp;
  const RoomAtmosphere({
    super.key,
    required this.period,
    this.garden = false,
    this.lightsConfirmedOff = false,
    this.animate = true,
    this.rain = false,
    this.fan = false,
    this.open = false,
    this.lamp = false,
  });

  @override
  State<RoomAtmosphere> createState() => _RoomAtmosphereState();
}

class _RoomAtmosphereState extends State<RoomAtmosphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion =
        AnimationController(vsync: this, duration: const Duration(seconds: 12));
  }

  void _syncMotion() {
    // Tests and off-screen previews must settle; accessibility settings win.
    final binding = WidgetsBinding.instance.runtimeType.toString();
    final enabled = widget.animate &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        !binding.contains('TestWidgetsFlutterBinding');
    if (enabled && !_motion.isAnimating) {
      _motion.repeat();
    } else if (!enabled && _motion.isAnimating) {
      _motion.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant RoomAtmosphere oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: RepaintBoundary(
          child: CustomPaint(
              painter: _AtmospherePainter(
                  _motion,
                  widget.period,
                  widget.garden,
                  widget.lightsConfirmedOff,
                  widget.rain,
                  widget.fan,
                  widget.open,
                  widget.lamp))));
}

class _AtmospherePainter extends CustomPainter {
  final Animation<double> motion;
  final ScenePeriod period;
  final bool garden, lightsOff, rain, fan, open, lamp;

  _AtmospherePainter(this.motion, this.period, this.garden, this.lightsOff,
      this.rain, this.fan, this.open, this.lamp)
      : super(repaint: motion);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (rect.isEmpty) return;
    canvas.save();
    canvas.clipRect(rect);
    final t = motion.value * math.pi * 2;
    final Color tint = switch (period) {
      ScenePeriod.morning => const Color(0x1affd489),
      ScenePeriod.day => const Color(0x08fff5cc),
      ScenePeriod.evening => const Color(0x32ffc18a),
      ScenePeriod.night => const Color(0x40314278),
    };
    canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tint,
                Colors.transparent,
                tint.withValues(alpha: .07)
              ]).createShader(rect));

    if (period == ScenePeriod.night) {
      if (!lightsOff) {
        final glow = Rect.fromCircle(
            center: Offset(size.width * .57, size.height * .28),
            radius: size.width * .30);
        canvas.drawOval(
            glow,
            Paint()
              ..shader = const RadialGradient(
                      colors: [Color(0x38ffe4a2), Color(0x00ffe4a2)])
                  .createShader(glow));
      }
      if (garden) {
        for (int i = 0; i < 7; i++) {
          final phase = t + i * 1.7;
          final point = Offset(
              size.width * (.14 + i * .115 + .025 * math.sin(phase)),
              size.height * (.36 + .12 * math.cos(phase)));
          canvas.drawCircle(
              point,
              1.8,
              Paint()
                ..color = const Color(0xffffeab1)
                    .withValues(alpha: .25 + .50 * (math.sin(phase) + 1) / 2));
        }
      }
    } else {
      // A soft virtual sunlight beam and a few slow drifting motes.
      final beam = Path()
        ..moveTo(size.width * .16, size.height * .22)
        ..lineTo(size.width * .32, size.height * .13)
        ..lineTo(size.width * .78, size.height * .74)
        ..lineTo(size.width * .52, size.height * .80)
        ..close();
      canvas.drawPath(beam, Paint()..color = const Color(0x13fff2b6));
      for (int i = 0; i < 6; i++) {
        final p = t + i * .9;
        final point = Offset(size.width * (.22 + i * .105 + .025 * math.sin(p)),
            size.height * (.32 + .08 * math.cos(p + i)));
        canvas.drawCircle(point, 1.2 + (i % 2) * .5,
            Paint()..color = const Color(0x77fff9df));
      }
      if (garden) {
        for (int i = 0; i < 2; i++) {
          final p = t + i * math.pi;
          final center = Offset(size.width * (.5 + .26 * math.sin(p)),
              size.height * (.42 + .10 * math.cos(p * 2)));
          final wing = 2.0 + 3 * math.sin(p * 18).abs();
          final paint = Paint()
            ..color =
                i == 0 ? const Color(0xddffc65f) : const Color(0xddf19bc0);
          canvas.drawOval(
              Rect.fromCenter(
                  center: center.translate(-wing, 0),
                  width: wing * 2,
                  height: 7),
              paint);
          canvas.drawOval(
              Rect.fromCenter(
                  center: center.translate(wing, 0),
                  width: wing * 2,
                  height: 7),
              paint);
          canvas.drawLine(
              center.translate(0, -3),
              center.translate(0, 3),
              Paint()
                ..color = const Color(0xff59423a)
                ..strokeWidth = 1.3);
        }
      }
    }
    if (lamp) {
      canvas.drawRect(
          rect,
          Paint()
            ..shader = const RadialGradient(
                    center: Alignment(0, -.5),
                    radius: .65,
                    colors: [Color(0x88ffdc81), Colors.transparent])
                .createShader(rect));
    }
    if (open || garden) {
      canvas.save();
      if (!garden) {
        final window = Rect.fromLTWH(size.width * .68, size.height * .13,
            size.width * .21, size.height * .2);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                window.inflate(4), const Radius.circular(6)),
            Paint()..color = const Color(0xff865731));
        canvas.clipRect(window);
        canvas.drawColor(
            period == ScenePeriod.night
                ? const Color(0xff324075)
                : const Color(0xff81ccef),
            BlendMode.srcOver);
        canvas.drawCircle(window.topRight.translate(-15, 16), 9,
            Paint()..color = const Color(0xffffeaae));
      }
      for (int i = 0; i < 4; i++) {
        final x = ((motion.value + i * .25) % 1) * size.width * 1.3 -
            size.width * .15;
        final y = size.height * (.18 + .045 * (i % 3));
        for (int j = -1; j <= 1; j++) {
          canvas.drawCircle(
              Offset(x + 12 * j, y + 4 * j.abs()),
              j == 0 ? 13 : 9,
              Paint()
                ..color =
                    rain ? const Color(0xaa73829b) : const Color(0x99ffffff));
        }
      }
      if (rain) {
        canvas.drawColor(const Color(0x25355f8f), BlendMode.srcOver);
        final pen = Paint()
          ..color = const Color(0xaaddf7ff)
          ..strokeWidth = 1.6;
        for (int i = 0; i < 85; i++) {
          final y = (motion.value * 12 + i * .618) % 1;
          final p =
              Offset((i * .327 - y * .16) % 1 * size.width, y * size.height);
          canvas.drawLine(p, p.translate(-2, 10), pen);
        }
      }
      canvas.restore();
    }
    if (fan) {
      canvas.save();
      canvas.translate(size.width * .5, size.height * .15);
      canvas.scale(1, .52);
      canvas.rotate(t * 15);
      for (int i = 0; i < 4; i++) {
        canvas.rotate(math.pi / 2);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(2, -6, 38, 12), const Radius.circular(5)),
            Paint()..color = const Color(0xff98633e));
      }
      canvas.drawCircle(
          Offset.zero, 8, Paint()..color = const Color(0xffffde7f));
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter old) =>
      old.rain != rain ||
      old.fan != fan ||
      old.open != open ||
      old.lamp != lamp ||
      old.motion != motion ||
      old.period != period ||
      old.garden != garden ||
      old.lightsOff != lightsOff;
}

/// A short-lived destination marker. It never intercepts room taps.
class DestinationRipple extends StatelessWidget {
  const DestinationRipple({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
        child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 650),
            builder: (context, value, child) => Opacity(
                opacity: (1 - value).clamp(0.0, 1.0).toDouble(),
                child: Transform.scale(scale: .55 + value * .8, child: child)),
            child: DecoratedBox(
                decoration: BoxDecoration(
                    color: const Color(0x33ffe59a),
                    border:
                        Border.all(color: const Color(0xffffd45c), width: 2),
                    borderRadius: BorderRadius.circular(40)))));
  }
}
