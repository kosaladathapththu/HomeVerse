import 'package:flutter/material.dart';
import 'game.dart';

const forest = Color(0xff07533e),
    green = Color(0xff148753),
    lime = Color(0xff80cf45),
    gold = Color(0xffffc847),
    purple = Color(0xff9152cc),
    sky = Color(0xffcaefff),
    cream = Color(0xfffff4df),
    ink = Color(0xff20352f),
    muted = Color(0xff61746c),
    peach = Color(0xffffe0c8),
    coral = Color(0xffd9543e);
ThemeData homeTheme() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: green, surface: cream),
    scaffoldBackgroundColor: cream,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
        headlineLarge: TextStyle(
            fontWeight: FontWeight.w900,
            color: ink,
            fontSize: 31,
            letterSpacing: -1),
        headlineSmall: TextStyle(
            fontWeight: FontWeight.w900,
            color: ink,
            fontSize: 24,
            letterSpacing: -.6),
        titleLarge:
            TextStyle(fontWeight: FontWeight.w800, color: ink, fontSize: 20),
        titleMedium:
            TextStyle(fontWeight: FontWeight.w800, color: ink, fontSize: 16),
        bodyMedium: TextStyle(color: ink, fontSize: 14)),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xffdfd6c4))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xffdfd6c4))),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
    snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating, backgroundColor: forest));
void toast(BuildContext context, String message) {
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
  Color(0xffd8ddff),
  Color(0xffffdfae),
  Color(0xffc7ebcd),
  Color(0xffc7e9ff),
  Color(0xffdbeeb0),
  Color(0xffead8fa),
  Color(0xffffd5c8)
];
Color roomColor(String type) => roomColors[roomIcons[type] ?? 0];

class Art extends StatelessWidget {
  final String name;
  final double? height, width;
  final BoxFit fit;
  final double radius;
  const Art(this.name,
      {super.key,
      this.height,
      this.width,
      this.fit = BoxFit.cover,
      this.radius = 16});
  @override
  Widget build(BuildContext context) => ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
          height: height,
          width: width,
          padding: const {
            'bed',
            'woodbed',
            'sofa',
            'wardrobe',
            'desk',
            'shelf',
            'beanbag',
            'lamp',
            'plant',
            'tv',
            'ac',
            'fridge',
            'washer',
            'heater',
            'fan'
          }.contains(name)
              ? const EdgeInsets.all(10)
              : EdgeInsets.zero,
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xfff4f7ec), Color(0xffe6eddc)])),
          child: Image.asset(
              'assets/art/$name.${const {
                'bed',
                'woodbed',
                'sofa',
                'wardrobe',
                'desk',
                'shelf',
                'beanbag',
                'lamp',
                'plant',
                'tv',
                'ac',
                'fridge',
                'washer',
                'heater',
                'fan'
              }.contains(name) ? 'png' : 'jpg'}',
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
}

class GameCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const GameCard(
      {super.key,
      required this.child,
      this.color = const Color(0xfffffdf7),
      this.padding = const EdgeInsets.all(14),
      this.onTap});
  @override
  Widget build(BuildContext context) => Container(
      decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: Colors.white, width: 1.6),
          boxShadow: [
            BoxShadow(
                color: forest.withValues(alpha: .11),
                offset: const Offset(0, 4),
                blurRadius: 9)
          ]),
      child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(21),
          child: InkWell(
              borderRadius: BorderRadius.circular(21),
              onTap: onTap,
              child: Padding(padding: padding, child: child))));
}

class GameButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final fg = color == gold ? forest : Colors.white;
    return Opacity(
        opacity: onPressed == null ? 0.5 : 1.0,
        child: Material(
            color: Colors.transparent,
            child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onPressed,
                child: Container(
                    constraints: BoxConstraints(minHeight: compact ? 42 : 54),
                    padding: EdgeInsets.symmetric(
                        horizontal: compact ? 10 : 16,
                        vertical: compact ? 9 : 13),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.lerp(color, Colors.white, .22)!,
                              color
                            ]),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: .8),
                            width: 1.5),
                        boxShadow: [
                          BoxShadow(
                              color: color.withValues(alpha: .30),
                              offset: const Offset(0, 3),
                              blurRadius: 4)
                        ]),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, color: fg, size: compact ? 19 : 23),
                            const SizedBox(width: 7)
                          ],
                          Flexible(
                              child: Text(text,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: fg,
                                      fontWeight: FontWeight.w900,
                                      fontSize: compact ? 13 : 16)))
                        ])))));
  }
}

class Progress extends StatelessWidget {
  final double value;
  final Color color;
  const Progress(this.value, {super.key, this.color = lime});
  @override
  Widget build(BuildContext context) => ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: LinearProgressIndicator(
          value: value.clamp(0, 1).toDouble(),
          minHeight: 11,
          backgroundColor: const Color(0xffe3e6d8),
          valueColor: AlwaysStoppedAnimation(color)));
}

class Tag extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const Tag(this.text, {super.key, this.color = green, this.icon});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4)
        ],
        Text(text,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w800, fontSize: 12))
      ]));
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onTap;
  const SectionTitle(this.text, {super.key, this.action, this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Row(children: [
        Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
        if (action != null)
          TextButton(
              onPressed: onTap,
              child: Text(action!,
                  style: const TextStyle(
                      color: forest, fontWeight: FontWeight.w800)))
      ]));
}

class Stats extends StatelessWidget {
  final List<(String, String, IconData, Color)> items;
  const Stats(this.items, {super.key});
  @override
  Widget build(BuildContext context) => GameCard(
          child: Row(children: [
        for (final i in items)
          Expanded(
              child: Column(children: [
            Icon(i.$3, color: i.$4, size: 25),
            const SizedBox(height: 4),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(i.$1,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: i.$4))),
            Text(i.$2,
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600, color: muted),
                textAlign: TextAlign.center)
          ]))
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
          child: Column(children: [
        Icon(icon, size: 52, color: green),
        const SizedBox(height: 8),
        Text(title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(body,
            textAlign: TextAlign.center, style: const TextStyle(color: muted)),
        if (action != null) ...[const SizedBox(height: 16), action!]
      ]));
}

class ScreenBody extends StatelessWidget {
  final List<Widget> children;
  const ScreenBody(this.children, {super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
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
        Icon(Icons.cottage_rounded, color: gold, size: size + 4),
        const SizedBox(width: 4),
        Text('Home',
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: size,
                color: forest,
                letterSpacing: -1.5)),
        Text('Verse',
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: size,
                color: purple,
                letterSpacing: -1.5))
      ]);
}

class PageTitle extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  const PageTitle(this.title, this.subtitle,
      {super.key, this.icon = Icons.home_rounded});
  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                gradient:
                    const LinearGradient(colors: [gold, Color(0xffffa449)]),
                borderRadius: BorderRadius.circular(17)),
            child: Icon(icon, size: 28, color: forest)),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          Text(subtitle,
              style: const TextStyle(color: muted, fontWeight: FontWeight.w600))
        ]))
      ]);
}
