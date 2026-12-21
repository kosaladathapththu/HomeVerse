import 'package:flutter/material.dart';
import 'game.dart';

const forest = Color(0xff07533e),
    forestDeep = Color(0xff04392a),
    green = Color(0xff148753),
    greenDeep = Color(0xff0d623b),
    lime = Color(0xff7dd842),
    gold = Color(0xffffc847),
    goldDeep = Color(0xffd89515),
    purple = Color(0xff9152cc),
    purpleDeep = Color(0xff67329c),
    sky = Color(0xffcaefff),
    cream = Color(0xfffff4df),
    creamWarm = Color(0xfffbe9c9),
    ink = Color(0xff1e332d),
    muted = Color(0xff5b7067),
    peach = Color(0xffffe0c8),
    coral = Color(0xffe0523c),
    coralDeep = Color(0xffad3523),
    cardBorder = Color(0xffe6dbc6),
    mintCard = Color(0xffddf4d0),
    sunCard = Color(0xffffecc0),
    lavenderCard = Color(0xffece0fa),
    skyCard = Color(0xffd9f1ff);

Color darken(Color c, [double amount = .2]) =>
    Color.lerp(c, const Color(0xff0a1f18), amount)!;

Color lighten(Color c, [double amount = .22]) =>
    Color.lerp(c, Colors.white, amount)!;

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
    appBarTheme: const AppBarTheme(
        backgroundColor: cream,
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
            letterSpacing: -1),
        headlineSmall: TextStyle(
            fontWeight: FontWeight.w900,
            color: ink,
            fontSize: 23,
            letterSpacing: -.6),
        titleLarge: TextStyle(
            fontWeight: FontWeight.w900,
            color: ink,
            fontSize: 19,
            letterSpacing: -.3),
        titleMedium:
            TextStyle(fontWeight: FontWeight.w800, color: ink, fontSize: 15.5),
        bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.32)),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: muted, fontWeight: FontWeight.w500),
        labelStyle:
            const TextStyle(color: forest, fontWeight: FontWeight.w700),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: cardBorder, width: 1.6)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: cardBorder, width: 1.6)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: green, width: 2.2)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
    chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: forest,
        disabledColor: const Color(0xffe9e4d9),
        side: const BorderSide(color: cardBorder, width: 1.5),
        shape: const StadiumBorder(),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
        backgroundColor: const Color(0xfffffdf7),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: const BorderSide(color: cardBorder, width: 2)),
        titleTextStyle: const TextStyle(
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -.3)),
    bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xfffffdf7),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)))),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.w900),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)))),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
            foregroundColor: forest,
            textStyle: const TextStyle(fontWeight: FontWeight.w800))),
    snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: forest,
        contentTextStyle: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: gold, width: 1.6))));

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

class Art extends StatelessWidget {
  final String name;
  final double? height, width;
  final BoxFit fit;
  final double radius;
  final bool framed;
  const Art(this.name,
      {super.key,
      this.height,
      this.width,
      this.fit = BoxFit.cover,
      this.radius = 20,
      this.framed = false});
  @override
  Widget build(BuildContext context) {
    final isFurniture = furniture.any((item) => item.art == name);
    final image = ClipRRect(
        borderRadius: BorderRadius.circular(framed ? radius - 3 : radius),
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
            child: Image.asset(
                'assets/art/$name.${isFurniture ? 'png' : 'jpg'}',
                cacheWidth: 640,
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
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: cardBorder, width: 2),
            boxShadow: [
              BoxShadow(
                  color: forest.withValues(alpha: .16),
                  offset: const Offset(0, 5),
                  blurRadius: 0),
              BoxShadow(
                  color: forest.withValues(alpha: .12),
                  offset: const Offset(0, 10),
                  blurRadius: 16)
            ]),
        child: image);
  }
}

class GameCard extends StatelessWidget {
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
      this.color = const Color(0xfffffdf7),
      this.borderColor,
      this.gradient,
      this.padding = const EdgeInsets.all(14),
      this.radius = 23,
      this.lip = 4,
      this.onTap});
  @override
  Widget build(BuildContext context) {
    final edge = borderColor ??
        (gradient != null
            ? Colors.white.withValues(alpha: .72)
            : Color.lerp(color, forest, .16)!);
    final lipColor =
        gradient != null ? forest.withValues(alpha: .18) : darken(color, .14);
    return Container(
        decoration: BoxDecoration(
            color: gradient == null ? color : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: edge, width: 1.8),
            boxShadow: [
              if (lip > 0)
                BoxShadow(
                    color: lipColor, offset: Offset(0, lip), blurRadius: 0),
              BoxShadow(
                  color: forest.withValues(alpha: .08),
                  offset: Offset(0, lip + 4),
                  blurRadius: 10)
            ]),
        child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
            child: InkWell(
                borderRadius: BorderRadius.circular(radius),
                onTap: onTap,
                child: Padding(padding: padding, child: child))));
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
    final radius = BorderRadius.circular(widget.compact ? 15 : 19);
    return Opacity(
        opacity: enabled ? 1.0 : .48,
        child: Padding(
            padding: EdgeInsets.only(bottom: lipHeight),
            child: GestureDetector(
                onTapDown: enabled ? (_) => setState(() => pressed = true) : null,
                onTapUp: enabled ? (_) => setState(() => pressed = false) : null,
                onTapCancel:
                    enabled ? () => setState(() => pressed = false) : null,
                child: AnimatedContainer(
                    duration: const Duration(milliseconds: 70),
                    curve: Curves.easeOut,
                    transform: Matrix4.translationValues(0, drop, 0),
                    decoration: BoxDecoration(
                        borderRadius: radius,
                        boxShadow: [
                          BoxShadow(
                              color: lipColor,
                              offset: Offset(0, lipHeight - drop),
                              blurRadius: 0),
                          if (!pressed && enabled)
                            BoxShadow(
                                color: base.withValues(alpha: .28),
                                offset: const Offset(0, 7),
                                blurRadius: 10)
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
                                        colors: [lighten(base, .2), base]),
                                    borderRadius: radius,
                                    border: Border.all(
                                        color: isLight
                                            ? Colors.white.withValues(alpha: .85)
                                            : Colors.white.withValues(alpha: .42),
                                        width: 1.6)),
                                child: Stack(children: [
                                  Positioned(
                                      left: 10,
                                      right: 10,
                                      top: 3,
                                      height: widget.compact ? 5 : 7,
                                      child: DecoratedBox(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.white.withValues(
                                                  alpha: isLight ? .42 : .2)))),
                                  Container(
                                      constraints: BoxConstraints(
                                          minHeight: widget.compact ? 42 : 52),
                                      alignment: Alignment.center,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: widget.compact ? 11 : 18,
                                          vertical: widget.compact ? 9 : 13),
                                      child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (widget.icon != null) ...[
                                              Icon(widget.icon,
                                                  color: fg,
                                                  size: widget.compact ? 18 : 22),
                                              const SizedBox(width: 7)
                                            ],
                                            Flexible(
                                                child: Text(widget.text,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: fg,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        letterSpacing: -.2,
                                                        fontSize: widget.compact
                                                            ? 13
                                                            : 15.5)))
                                          ]))
                                ]))))))));
  }
}

class Progress extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const Progress(this.value,
      {super.key, this.color = lime, this.height = 14});
  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0).toDouble();
    return Container(
        height: height,
        decoration: BoxDecoration(
            color: const Color(0xffdfe6d4),
            borderRadius: BorderRadius.circular(height),
            border: Border.all(
                color: forest.withValues(alpha: .16), width: 1.4)),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(builder: (context, constraints) {
          return TweenAnimationBuilder<double>(
              tween: Tween<double>(end: target),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) {
                final w = constraints.maxWidth * v;
                if (w <= 0) return const SizedBox.shrink();
                return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                        width: w,
                        height: height,
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [lighten(color, .28), color]),
                            borderRadius: BorderRadius.circular(height)),
                        child: Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                                margin: const EdgeInsets.fromLTRB(4, 2, 4, 0),
                                height: height * .28,
                                decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .42),
                                    borderRadius:
                                        BorderRadius.circular(height))))));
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
    final bg = solid ? color : color.withValues(alpha: .14);
    final border = solid ? darken(color, .18) : color.withValues(alpha: .35);
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: 1.3)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4)
          ],
          Text(text,
              style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w900,
                  fontSize: 11.5,
                  letterSpacing: .1))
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
                  colors: [lighten(color, .22), color]),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: Colors.white.withValues(alpha: .85), width: 1.4),
              boxShadow: [
                BoxShadow(
                    color: darken(color, .24),
                    offset: const Offset(0, 2.5),
                    blurRadius: 0)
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
                colors: [lighten(color, .26), color]),
            borderRadius: BorderRadius.circular(size * .34),
            border: Border.all(color: Colors.white, width: 1.8),
            boxShadow: [
              BoxShadow(
                  color: darken(color, .25),
                  offset: const Offset(0, 3),
                  blurRadius: 0)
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
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
                color: gold,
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
                  radius: 20,
                  lip: 3.5,
                  color: Color.lerp(Colors.white, items[idx].$4, .09)!,
                  borderColor: items[idx].$4.withValues(alpha: .28),
                  child: Column(children: [
                    Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                            color: items[idx].$4.withValues(alpha: .16),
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
      lip: 3.5,
      child: Row(children: [
        IconMedallion(icon, color: badgeColor, iconColor: iconColor, size: 44),
        const SizedBox(width: 12),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
            decoration: const BoxDecoration(
                color: cream, shape: BoxShape.circle),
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
      color: const Color(0xfffffdf9),
      child: Column(children: [
        Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: mintCard.withValues(alpha: .7),
                shape: BoxShape.circle),
            child: IconMedallion(icon,
                color: gold, iconColor: forestDeep, size: 58)),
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

class ScreenBody extends StatelessWidget {
  final List<Widget> children;
  const ScreenBody(this.children, {super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 28), children: [
        for (int i = 0; i < children.length; i++) ...[
          children[i],
          if (i < children.length - 1) const SizedBox(height: 12)
        ]
      ]);
}

class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 30});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            padding: EdgeInsets.all(size * .14),
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xffffe27a), gold]),
                borderRadius: BorderRadius.circular(size * .34),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: const [
                  BoxShadow(color: goldDeep, offset: Offset(0, 2.5))
                ]),
            child: Icon(Icons.cottage_rounded, color: forestDeep, size: size * .85)),
        SizedBox(width: size * .22),
        Text('Home',
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: size,
                color: forest,
                letterSpacing: -1.2,
                shadows: [
                  Shadow(
                      color: Colors.white.withValues(alpha: .8),
                      offset: const Offset(0, 1.5))
                ])),
        Text('Verse',
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: size,
                color: purple,
                letterSpacing: -1.2,
                shadows: [
                  Shadow(
                      color: Colors.white.withValues(alpha: .8),
                      offset: const Offset(0, 1.5))
                ]))
      ]);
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
            tilt: -0.06),
        const SizedBox(width: 12),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(
                      color: muted, fontWeight: FontWeight.w700, fontSize: 13))
            ]))
      ]);
}
