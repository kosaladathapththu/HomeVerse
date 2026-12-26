import 'day_sky.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';
import 'performance.dart';

const forest = Color(0xff07533e),
    forestDeep = Color(0xff043628),
    green = Color(0xff148f58),
    greenDeep = Color(0xff0c643c),
    lime = Color(0xff7dd842),
    gold = Color(0xffffc847),
    goldDeep = Color(0xffd48f12),
    purple = Color(0xff8b4fd9),
    purpleDeep = Color(0xff5f2fa3),
    sky = Color(0xffcceeff),
    cream = Color(0xfffdf6e9),
    creamWarm = Color(0xfff8ebd2),
    ink = Color(0xff1a2e28),
    muted = Color(0xff5c7068),
    peach = Color(0xffffe0c8),
    coral = Color(0xffe3543d),
    coralDeep = Color(0xffb23622),
    cardBorder = Color(0xffe8dfd0),
    mintCard = Color(0xffddf5d4),
    sunCard = Color(0xfffff0c9),
    lavenderCard = Color(0xffefe3fc),
    skyCard = Color(0xffdaf2ff);

Color darken(Color c, [double amount = .2]) =>
    Color.lerp(c, const Color(0xff091d16), amount)!;

Color lighten(Color c, [double amount = .22]) =>
    Color.lerp(c, Colors.white, amount)!;

bool _ambientAnimationsAllowed(BuildContext context) {
  if (MediaQuery.disableAnimationsOf(context)) return false;
  final binding = WidgetsBinding.instance.runtimeType.toString();
  return !binding.contains('TestWidgetsFlutterBinding');
}

class _SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const _SmoothPageTransitionsBuilder();
  @override
  Widget buildTransitions<T>(
      PageRoute<T> route,
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child) {
    final curved =
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
        opacity: curved,
        child: SlideTransition(
            position:
                Tween<Offset>(begin: const Offset(0, .04), end: Offset.zero)
                    .animate(curved),
            child: child));
  }
}

ThemeData homeTheme() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        primary: green,
        secondary: gold,
        tertiary: purple,
        surface: cream),
    scaffoldBackgroundColor: cream,
    fontFamily: 'Roboto',
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: _SmoothPageTransitionsBuilder(),
      TargetPlatform.iOS: _SmoothPageTransitionsBuilder(),
      TargetPlatform.windows: _SmoothPageTransitionsBuilder(),
      TargetPlatform.linux: _SmoothPageTransitionsBuilder(),
      TargetPlatform.macOS: _SmoothPageTransitionsBuilder(),
    }),
    appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: forest,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
            color: forest,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -.4)),
    textTheme: const TextTheme(
        headlineLarge: TextStyle(
            fontWeight: FontWeight.w900,
            color: ink,
            fontSize: 31,
            letterSpacing: -1.1),
        headlineSmall: TextStyle(
            fontWeight: FontWeight.w900,
            color: ink,
            fontSize: 23,
            letterSpacing: -.65),
        titleLarge: TextStyle(
            fontWeight: FontWeight.w900,
            color: ink,
            fontSize: 19,
            letterSpacing: -.35),
        titleMedium:
            TextStyle(fontWeight: FontWeight.w800, color: ink, fontSize: 15.5),
        bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.35)),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfffffefb),
        hintStyle: const TextStyle(color: muted, fontWeight: FontWeight.w500),
        labelStyle: const TextStyle(color: forest, fontWeight: FontWeight.w700),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: cardBorder, width: 1.5)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: cardBorder, width: 1.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: green, width: 2.2)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
    chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: forest,
        disabledColor: const Color(0xffe9e4d9),
        side: const BorderSide(color: cardBorder, width: 1.4),
        shape: const StadiumBorder(),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: const TextStyle(
            color: forest, fontWeight: FontWeight.w800, fontSize: 12.5),
        secondaryLabelStyle: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
    switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : forest),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? green : const Color(0xffe0e6dd)),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? greenDeep
                : const Color(0xffc3cfc6))),
    dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xfffffefb),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: cardBorder, width: 1.6)),
        titleTextStyle: const TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -.3)),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Color(0xfffffefb), shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30)))),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: forest, textStyle: const TextStyle(fontWeight: FontWeight.w800))),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: forest, contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: gold, width: 1.6))));

void toast(BuildContext context, String message) {
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

String errorText(Object e) => e.toString().replaceFirst('Bad state: ', '');

const roomSymbols = [
  Icons.bed_rounded,
  Icons.weekend_rounded,
  Icons.kitchen_rounded,
  Icons.bathtub_rounded,
  Icons.local_florist_rounded,
  Icons.local_laundry_service_rounded,
  Icons.desk_rounded
];
IconData roomIcon(String type) => roomSymbols[roomIcons[type] ?? 0];

const roomColors = [
  Color(0xffdde3ff),
  Color(0xffffe2b5),
  Color(0xffccefd2),
  Color(0xffccebff),
  Color(0xffdff0b6),
  Color(0xffeedcfa),
  Color(0xffffdad0)
];
Color roomColor(String type) => roomColors[roomIcons[type] ?? 0];

/// Smooth one-shot staggered entrance animation (timer-free & test-safe).
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;
  final double offsetY;
  const FadeSlideIn(
      {super.key, required this.child, this.index = 0, this.offsetY = 18});
  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final step = math.min(widget.index, 6);
    final totalMs = 360 + step * 55;
    final start = (step * 55) / totalMs;
    _ctrl = AnimationController(
        vsync: this, duration: Duration(milliseconds: totalMs));
    _anim = CurvedAnimation(
        parent: _ctrl, curve: Interval(start, 1, curve: Curves.easeOutCubic));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.value = 1;
    } else {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _anim,
      child: widget.child,
      builder: (context, child) {
        final v = _anim.value;
        return Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Transform.translate(
                offset: Offset(0, widget.offsetY * (1 - v)), child: child));
      });
}

/// Gentle continuous floating motion for hero illustrations & icons.
class GentleFloat extends StatefulWidget {
  final Widget child;
  final double distance;
  final Duration duration;
  const GentleFloat(
      {super.key,
      required this.child,
      this.distance = 6,
      this.duration = const Duration(milliseconds: 2800)});
  @override
  State<GentleFloat> createState() => _GentleFloatState();
}

class _GentleFloatState extends State<GentleFloat>
    with SingleTickerProviderStateMixin {
  AnimationController? _ctrl;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ambientAnimationsAllowed(context) && _ctrl == null) {
      _ctrl = AnimationController(vsync: this, duration: widget.duration)
        ..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _ctrl;
    if (c == null) return widget.child;
    return AnimatedBuilder(
        animation: c,
        child: widget.child,
        builder: (_, child) => Transform.translate(
            offset: Offset(
                0,
                math.sin(c.value * math.pi) * widget.distance -
                    widget.distance / 2),
            child: child));
  }
}

/// Sweeping glossy highlight band for modern progress meters & featured badges.
class ShimmerSweep extends StatefulWidget {
  final Widget child;
  final bool active;
  final double opacity;
  const ShimmerSweep(
      {super.key, required this.child, this.active = true, this.opacity = .32});
  @override
  State<ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<ShimmerSweep>
    with SingleTickerProviderStateMixin {
  AnimationController? _ctrl;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.active && _ambientAnimationsAllowed(context) && _ctrl == null) {
      _ctrl = AnimationController(
          vsync: this, duration: const Duration(milliseconds: 2400))
        ..repeat();
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _ctrl;
    if (c == null || !widget.active) return widget.child;
    return Stack(children: [
      widget.child,
      Positioned.fill(
          child: IgnorePointer(
              child: AnimatedBuilder(
                  animation: c,
                  builder: (_, __) {
                    final x = -1.4 + c.value * 2.8;
                    return FractionallySizedBox(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                gradient: LinearGradient(
                                    begin: Alignment(x - .4, -1),
                                    end: Alignment(x + .4, 1),
                                    colors: [
                              Colors.white.withValues(alpha: 0),
                              Colors.white.withValues(alpha: widget.opacity),
                              Colors.white.withValues(alpha: 0)
                            ]))));
                  })))
    ]);
  }
}

/// Soft ambient backdrop glow orbs for a rich modern surface.
class AmbientBackdrop extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  const AmbientBackdrop({super.key, required this.child, this.colors});
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors ??
                  const [
                    Color(0xfffff9ef),
                    cream,
                    Color(0xfff4f8ed),
                    creamWarm
                  ])),
      child: Stack(children: [
        Positioned(
            top: -90,
            right: -70,
            child: IgnorePointer(
                child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          gold.withValues(alpha: .16),
                          Colors.transparent
                        ]))))),
        Positioned(
            top: 220,
            left: -100,
            child: IgnorePointer(
                child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          lime.withValues(alpha: .12),
                          Colors.transparent
                        ]))))),
        child
      ]));
}

class Art extends StatelessWidget {
  final String name;
  final String? ext;
  final double? height, width;
  final BoxFit fit;
  final double radius;
  final bool framed;
  const Art(this.name,
      {super.key,
      this.ext,
      this.height,
      this.width,
      this.fit = BoxFit.cover,
      this.radius = 22,
      this.framed = false});
  @override
  Widget build(BuildContext context) {
    final isFurniture = furniture.any((item) => item.art == name);
    final fileExt = ext ?? (isFurniture ? 'png' : 'jpg');
    final logicalWidth = width ??
        ((isFurniture || fit == BoxFit.contain) ? height : null) ??
        MediaQuery.sizeOf(context).width;
    final decodeWidth =
        artDecodeWidth(logicalWidth, MediaQuery.devicePixelRatioOf(context));
    final image = ClipRRect(
        borderRadius: BorderRadius.circular(framed ? radius - 4 : radius),
        child: Container(
            height: height,
            width: width,
            padding: isFurniture ? const EdgeInsets.all(10) : EdgeInsets.zero,
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isFurniture
                        ? const [Colors.white, Color(0xffe7f0de)]
                        : const [Color(0xfff4f7ec), Color(0xffe6eddc)])),
            child: Image.asset('assets/art/$name.$fileExt',
                cacheWidth: decodeWidth,
                height: height,
                width: width,
                fit: fit,
                errorBuilder: (_, __, ___) => Container(
                    height: height ?? 72,
                    width: width ?? 72,
                    color: sky,
                    child: const Icon(Icons.image_not_supported_outlined,
                        color: forest)))));
    if (!framed) return image;
    return Container(
        padding: const EdgeInsets.all(4.5),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
                color: Colors.white.withValues(alpha: .95), width: 1.8),
            boxShadow: [
              BoxShadow(
                  color: forest.withValues(alpha: .10),
                  offset: const Offset(0, 4),
                  blurRadius: 0),
              BoxShadow(
                  color: forest.withValues(alpha: .14),
                  offset: const Offset(0, 14),
                  blurRadius: 26,
                  spreadRadius: -4)
            ]),
        child: image);
  }
}

class GameCard extends StatefulWidget {
  final Widget child;
  final Color color;
  final Color? borderColor;
  final Gradient? gradient;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double lip;
  final VoidCallback? onTap;
  const GameCard(
      {super.key,
      required this.child,
      this.color = const Color(0xfffffefb),
      this.borderColor,
      this.gradient,
      this.padding = const EdgeInsets.all(14),
      this.radius = 24,
      this.lip = 3.5,
      this.onTap});
  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final edge = widget.borderColor ??
        (widget.gradient != null
            ? Colors.white.withValues(alpha: .85)
            : Color.lerp(widget.color, forest, .12)!);
    final lipColor = widget.gradient != null
        ? forest.withValues(alpha: .14)
        : darken(widget.color, .11);
    final interactive = widget.onTap != null;
    return AnimatedScale(
        scale: _pressed && interactive ? .975 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: Container(
            decoration: BoxDecoration(
                color: widget.gradient == null ? widget.color : null,
                gradient: widget.gradient,
                borderRadius: BorderRadius.circular(widget.radius),
                border: Border.all(color: edge, width: 1.6),
                boxShadow: [
                  if (widget.lip > 0)
                    BoxShadow(
                        color: lipColor,
                        offset: Offset(0, _pressed ? 1.5 : widget.lip),
                        blurRadius: 0),
                  BoxShadow(
                      color: forest.withValues(alpha: .08),
                      offset: Offset(0, widget.lip + 6),
                      blurRadius: 18,
                      spreadRadius: -4)
                ]),
            child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(widget.radius),
                child: InkWell(
                    borderRadius: BorderRadius.circular(widget.radius),
                    onTap: widget.onTap,
                    onHighlightChanged: interactive
                        ? (v) => setState(() => _pressed = v)
                        : null,
                    child: Padding(
                        padding: widget.padding, child: widget.child)))));
  }
}

class GameButton extends StatefulWidget {
  final String text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  final bool compact;
  const GameButton(this.text,
      {super.key,
      this.icon,
      this.onPressed,
      this.color = green,
      this.compact = false});
  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final base = widget.color;
    final isLight = base == gold || base.computeLuminance() > .55;
    final fg = isLight ? forestDeep : Colors.white;
    final lipColor = base == gold
        ? goldDeep
        : base == green
            ? greenDeep
            : base == purple
                ? purpleDeep
                : base == coral
                    ? coralDeep
                    : darken(base, .26);
    final lipHeight = widget.compact ? 3.5 : 4.5;
    final drop = pressed && enabled ? lipHeight - 1 : 0.0;
    final radius = BorderRadius.circular(widget.compact ? 16 : 20);
    return Opacity(
        opacity: enabled ? 1.0 : .48,
        child: Padding(
            padding: EdgeInsets.only(bottom: lipHeight),
            child: GestureDetector(
                onTapDown:
                    enabled ? (_) => setState(() => pressed = true) : null,
                onTapUp:
                    enabled ? (_) => setState(() => pressed = false) : null,
                onTapCancel:
                    enabled ? () => setState(() => pressed = false) : null,
                child: AnimatedScale(
                    scale: pressed && enabled ? .975 : 1.0,
                    duration: const Duration(milliseconds: 90),
                    curve: Curves.easeOutCubic,
                    child: AnimatedContainer(
                        duration: const Duration(milliseconds: 70),
                        curve: Curves.easeOut,
                        transform: Matrix4.translationValues(0, drop, 0),
                        decoration:
                            BoxDecoration(borderRadius: radius, boxShadow: [
                          BoxShadow(
                              color: lipColor,
                              offset: Offset(0, lipHeight - drop),
                              blurRadius: 0),
                          if (!pressed && enabled)
                            BoxShadow(
                                color: base.withValues(alpha: .32),
                                offset: const Offset(0, 10),
                                blurRadius: 18,
                                spreadRadius: -4)
                        ]),
                        child: Material(
                            color: Colors.transparent,
                            borderRadius: radius,
                            child: InkWell(
                                borderRadius: radius,
                                onTap: widget.onPressed,
                                child: Ink(
                                    decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [lighten(base, .22), base]),
                                        borderRadius: radius,
                                        border: Border.all(
                                            color: isLight
                                                ? Colors.white
                                                    .withValues(alpha: .9)
                                                : Colors.white
                                                    .withValues(alpha: .42),
                                            width: 1.5)),
                                    child: ClipRRect(
                                        borderRadius: radius,
                                        child: ShimmerSweep(
                                            active: enabled &&
                                                !widget.compact &&
                                                base == gold,
                                            opacity: .22,
                                            child: Stack(children: [
                                              Positioned(
                                                  left: 12,
                                                  right: 12,
                                                  top: 3,
                                                  height:
                                                      widget.compact ? 5 : 7,
                                                  child: DecoratedBox(
                                                      decoration: BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(10),
                                                          color: Colors.white
                                                              .withValues(
                                                                  alpha: isLight
                                                                      ? .48
                                                                      : .22)))),
                                              Container(
                                                  constraints: BoxConstraints(
                                                      minHeight: widget.compact
                                                          ? 42
                                                          : 54),
                                                  alignment: Alignment.center,
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: widget.compact
                                                          ? 12
                                                          : 18,
                                                      vertical: widget.compact
                                                          ? 9
                                                          : 13),
                                                  child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        if (widget.icon !=
                                                            null) ...[
                                                          Icon(widget.icon,
                                                              color: fg,
                                                              size:
                                                                  widget.compact
                                                                      ? 18
                                                                      : 22),
                                                          const SizedBox(
                                                              width: 7)
                                                        ],
                                                        Flexible(
                                                            child: Text(
                                                                widget.text,
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                style: TextStyle(
                                                                    color: fg,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w900,
                                                                    letterSpacing:
                                                                        -.2,
                                                                    fontSize: widget
                                                                            .compact
                                                                        ? 13
                                                                        : 15.5)))
                                                      ]))
                                            ])))))))))));
  }
}

class Progress extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const Progress(this.value, {super.key, this.color = lime, this.height = 14});
  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0).toDouble();
    return Container(
        height: height,
        decoration: BoxDecoration(
            color: const Color(0xffe1e7d8),
            borderRadius: BorderRadius.circular(height),
            border:
                Border.all(color: forest.withValues(alpha: .14), width: 1.3)),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(builder: (context, constraints) {
          return TweenAnimationBuilder<double>(
              tween: Tween<double>(end: target),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) {
                final w = constraints.maxWidth * v;
                if (w <= 0) return const SizedBox.shrink();
                return Align(
                    alignment: Alignment.centerLeft,
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(height),
                        child: ShimmerSweep(
                            active: v > .08,
                            opacity: .34,
                            child: Container(
                                width: w,
                                height: height,
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [lighten(color, .3), color]),
                                    borderRadius:
                                        BorderRadius.circular(height)),
                                child: Align(
                                    alignment: Alignment.topCenter,
                                    child: Container(
                                        margin: const EdgeInsets.fromLTRB(
                                            4, 2, 4, 0),
                                        height: height * .28,
                                        decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: .46),
                                            borderRadius: BorderRadius.circular(
                                                height))))))));
              });
        }));
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool solid;
  const Tag(this.text,
      {super.key, this.color = green, this.icon, this.solid = false});
  @override
  Widget build(BuildContext context) {
    final fg = solid
        ? (color == gold ? forestDeep : Colors.white)
        : (color == gold ? forestDeep : color);
    final bg = solid ? color : color.withValues(alpha: .13);
    final border = solid ? darken(color, .16) : color.withValues(alpha: .32);
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: 1.3),
            boxShadow: solid
                ? [
                    BoxShadow(
                        color: darken(color, .2).withValues(alpha: .25),
                        offset: const Offset(0, 2),
                        blurRadius: 4)
                  ]
                : null),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4)
          ],
          Flexible(
              child: Text(text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w900,
                      fontSize: 11.5,
                      letterSpacing: .15)))
        ]));
  }
}

class CurrencyPill extends StatelessWidget {
  final String value;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final Color textColor;
  final VoidCallback? onTap;
  const CurrencyPill(
      {super.key,
      required this.value,
      required this.icon,
      required this.color,
      required this.iconColor,
      required this.textColor,
      this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [lighten(color, .25), color]),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: Colors.white.withValues(alpha: .9), width: 1.4),
              boxShadow: [
                BoxShadow(
                    color: darken(color, .22),
                    offset: const Offset(0, 2.5),
                    blurRadius: 0),
                BoxShadow(
                    color: color.withValues(alpha: .28),
                    offset: const Offset(0, 5),
                    blurRadius: 10)
              ]),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: iconColor, size: 17),
            const SizedBox(width: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                    color: textColor))
          ])));
}

class IconMedallion extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final double size;
  final double tilt;
  const IconMedallion(this.icon,
      {super.key,
      this.color = gold,
      this.iconColor = forest,
      this.size = 48,
      this.tilt = 0});
  @override
  Widget build(BuildContext context) {
    final badge = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [lighten(color, .28), color]),
            borderRadius: BorderRadius.circular(size * .34),
            border: Border.all(color: Colors.white, width: 1.8),
            boxShadow: [
              BoxShadow(
                  color: darken(color, .22),
                  offset: const Offset(0, 3),
                  blurRadius: 0),
              BoxShadow(
                  color: color.withValues(alpha: .25),
                  offset: const Offset(0, 8),
                  blurRadius: 12,
                  spreadRadius: -3)
            ]),
        child: Icon(icon, size: size * .54, color: iconColor));
    return tilt == 0 ? badge : Transform.rotate(angle: tilt, child: badge);
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onTap;
  const SectionTitle(this.text, {super.key, this.action, this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(children: [
        Container(
            width: 5,
            height: 20,
            margin: const EdgeInsets.only(right: 9),
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xffffdf7a), gold]),
                borderRadius: BorderRadius.circular(4),
                boxShadow: const [
                  BoxShadow(color: goldDeep, offset: Offset(0, 1.5))
                ])),
        Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
        if (action != null)
          InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                      color: mintCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: green.withValues(alpha: .35), width: 1.3)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(action!,
                        style: const TextStyle(
                            color: forest,
                            fontSize: 12,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(width: 2),
                    const Icon(Icons.chevron_right_rounded,
                        size: 16, color: forest)
                  ])))
      ]));
}

class Stats extends StatelessWidget {
  final List<(String, String, IconData, Color)> items;
  const Stats(this.items, {super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        for (int idx = 0; idx < items.length; idx++) ...[
          if (idx > 0) const SizedBox(width: 9),
          Expanded(
              child: GameCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
                  radius: 22,
                  lip: 3,
                  color: Color.lerp(Colors.white, items[idx].$4, .08)!,
                  borderColor: items[idx].$4.withValues(alpha: .26),
                  child: Column(children: [
                    Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                            color: items[idx].$4.withValues(alpha: .15),
                            shape: BoxShape.circle),
                        child: Icon(items[idx].$3,
                            color: items[idx].$4, size: 20)),
                    const SizedBox(height: 5),
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(items[idx].$1,
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -.4,
                                color: darken(items[idx].$4, .2)))),
                    const SizedBox(height: 1),
                    Text(items[idx].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: muted),
                        textAlign: TextAlign.center)
                  ])))
        ]
      ]);
}

class MenuTile extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color badgeColor;
  final Color iconColor;
  final String? badge;
  final VoidCallback onTap;
  const MenuTile(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon,
      this.badgeColor = mintCard,
      this.iconColor = forest,
      this.badge,
      required this.onTap});
  @override
  Widget build(BuildContext context) => GameCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      lip: 3,
      child: Row(children: [
        IconMedallion(icon, color: badgeColor, iconColor: iconColor, size: 44),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(
                  color: muted, fontSize: 12, fontWeight: FontWeight.w600))
        ])),
        if (badge != null) ...[
          Tag(badge!, color: coral, solid: true),
          const SizedBox(width: 6)
        ],
        Container(
            width: 30,
            height: 30,
            decoration:
                const BoxDecoration(color: cream, shape: BoxShape.circle),
            child: const Icon(Icons.chevron_right_rounded,
                color: forest, size: 20))
      ]));
}

class EmptyState extends StatelessWidget {
  final String title, body;
  final IconData icon;
  final Widget? action;
  const EmptyState(this.title, this.body,
      {super.key, this.icon = Icons.home_rounded, this.action});
  @override
  Widget build(BuildContext context) => GameCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      color: const Color(0xfffffefb),
      child: Column(children: [
        GentleFloat(
            distance: 4,
            child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: mintCard.withValues(alpha: .72),
                    shape: BoxShape.circle),
                child: IconMedallion(icon,
                    color: gold, iconColor: forestDeep, size: 58))),
        const SizedBox(height: 12),
        Text(title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, fontWeight: FontWeight.w500)),
        if (action != null) ...[const SizedBox(height: 16), action!]
      ]));
}

/// Keep contrast independent of the sky behind a scrolling label.
class SkyPanel extends StatelessWidget {
  static const shade = Color(0xe6103054);
  final Widget child;
  final bool dark;
  const SkyPanel(this.child, {this.dark = false, super.key});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: dark ? shade : cream, borderRadius: BorderRadius.circular(18)),
      child: child);
}

class ScreenBody extends StatelessWidget {
  final List<Widget> children;
  final bool scenic;
  const ScreenBody(this.children, {this.scenic = false, super.key});
  @override
  Widget build(BuildContext context) {
    final list =
        ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 28), children: [
      for (int i = 0; i < children.length; i++) ...[
        FadeSlideIn(
            index: i,
            child:
                scenic && (children[i] is Text || children[i] is SectionTitle)
                    ? SkyPanel(children[i])
                    : children[i]),
        if (i < children.length - 1) SizedBox(height: scenic ? 8 : 12)
      ]
    ]);
    if (!scenic) return AmbientBackdrop(child: list);
    final sky = DaySky(DateTime.now());
    final theme = Theme.of(context);
    final controls = theme.copyWith(
        textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
                foregroundColor: forest, backgroundColor: cream)),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
                foregroundColor: forest, backgroundColor: cream)));
    return DecoratedBox(
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [sky.zenith, sky.sky, sky.horizon, sky.ground],
                stops: const [0, .3, .64, 1])),
        child: CustomPaint(
            painter: _GardenSky(sky),
            child: Theme(data: controls, child: list)));
  }
}

class _GardenSky extends CustomPainter {
  final DaySky sky;
  const _GardenSky(this.sky);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    sky.stars(canvas, Size(w, h * .65));
    for (final (x, y, r) in [
      (.04, .21, 32.0),
      (.94, .16, 24.0),
      (.78, .31, 35.0)
    ]) {
      final p = Offset(x * w, y * h);
      final cloud = Path()
        ..addOval(Rect.fromCircle(center: p, radius: r))
        ..addOval(
            Rect.fromCircle(center: p + Offset(-r, r * .31), radius: r * .69))
        ..addOval(
            Rect.fromCircle(center: p + Offset(r, r * .24), radius: r * .76));
      canvas.drawPath(
          cloud,
          Paint()
            ..color = Colors.white.withValues(alpha: .08 + .32 * sky.daylight));
    }
    for (final right in [false, true]) {
      canvas.save();
      if (right) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }
      for (final (y, r, color) in [
        (.69, 34.0, 0xff94d956),
        (.79, 52.0, 0xff69c445),
        (.91, 58.0, 0xff36a454),
        (1.0, 64.0, 0xff168456)
      ]) {
        canvas.drawCircle(
            Offset(-r * .5, h * y),
            r,
            Paint()
              ..color = Color.lerp(const Color(0xff173658), Color(color),
                  .18 + .82 * sky.daylight)!);
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(7, h * y - r * .52), width: 7, height: 13),
            Paint()
              ..color = const Color(0xffeaff90)
                  .withValues(alpha: .1 + .4 * sky.daylight));
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_GardenSky oldDelegate) =>
      oldDelegate.sky.hour != sky.hour;
}

class GameHeading extends StatelessWidget {
  final String title, detail, art;
  const GameHeading(this.title, this.detail, this.art, {super.key});
  @override
  Widget build(BuildContext context) => SkyPanel(
      Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                  shadows: [
                    Shadow(
                        color: Color(0xff07548e),
                        offset: Offset(0, 2),
                        blurRadius: 2)
                  ])),
          Text(detail,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Color(0xff064070), blurRadius: 4)]))
        ])),
        Image.asset('assets/art/$art.png',
            height: 70, width: 78, cacheWidth: 200, fit: BoxFit.contain)
      ]),
      dark: true);
}

/// Modern HomeVerse brand logo mark using the generated icon asset.
class Logo extends StatelessWidget {
  final double size;
  final bool bright;
  final bool showWordmark;
  const Logo(
      {super.key,
      this.size = 30,
      this.bright = false,
      this.showWordmark = true});
  @override
  Widget build(BuildContext context) {
    final markSize = size * 1.7;
    final mark = Container(
      width: markSize,
      height: markSize,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(markSize * .25),
          border: Border.all(color: bright ? Colors.white : forest, width: 1.4),
          boxShadow: const [
            BoxShadow(
                color: Color(0x29002324), offset: Offset(0, 2), blurRadius: 4)
          ]),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(markSize * .25 - 1.4),
          child: Image.asset('assets/art/homeverse_logo.png',
              fit: BoxFit.contain, cacheWidth: 256)),
    );
    final name = Text.rich(
        TextSpan(text: 'Home', children: [
          TextSpan(
              text: 'Verse',
              style: TextStyle(color: bright ? gold : purpleDeep))
        ]),
        maxLines: 1,
        softWrap: false,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            color: bright ? Colors.white : forest,
            letterSpacing: -.65,
            height: 1.12));
    return Semantics(
        label: 'HomeVerse',
        image: true,
        excludeSemantics: true,
        child: LayoutBuilder(builder: (context, bounds) {
          // Keep the mark recognizable even with large resource counters.
          final room = bounds.maxWidth - markSize - size * .28;
          if (!showWordmark || room < 70) {
            return FittedBox(fit: BoxFit.scaleDown, child: mark);
          }
          return FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                mark,
                SizedBox(width: size * .28),
                ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: room),
                    child: FittedBox(fit: BoxFit.scaleDown, child: name))
              ]));
        }));
  }
}

class PageTitle extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  const PageTitle(this.title, this.subtitle,
      {super.key, this.icon = Icons.home_rounded, this.color = gold});
  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        IconMedallion(icon,
            color: color,
            iconColor: color == gold ? forestDeep : Colors.white,
            size: 50,
            tilt: -0.05),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(
                  color: muted, fontWeight: FontWeight.w700, fontSize: 13))
        ]))
      ]);
}

Future<String?> showNameDialog(BuildContext context,
    {required String title,
    required String initialName,
    int maxLength = 40,
    bool autofocus = false}) {
  var name = initialName;
  return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
              title: Text(title),
              content: TextFormField(
                  initialValue: initialName,
                  onChanged: (value) => name = value,
                  autofocus: autofocus,
                  maxLength: maxLength,
                  decoration: const InputDecoration(labelText: 'Name')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, name.trim()),
                    child: const Text('Save'))
              ]));
}
