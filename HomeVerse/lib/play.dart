import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';
import 'services.dart';
import 'theme.dart';

Widget artPiece(String id, {double? width, double? height}) =>
    Image.asset('assets/art/$id.png',
        key: ValueKey(id),
        width: width,
        height: height,
        fit: BoxFit.contain,
        cacheWidth: id.startsWith('play_') ? 240 : 384);

void burst(BuildContext context, String text,
    {bool chest = false, bool cat = false}) {
  final overlay = Overlay.of(context);
  final reduce = MediaQuery.disableAnimationsOf(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
      builder: (_) => Positioned.fill(
          child: IgnorePointer(
              child: Material(
                  type: MaterialType.transparency,
                  child: Center(
                      child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: chest ? 2100 : 1500),
                          onEnd: () {
                            entry.remove();
                            entry.dispose();
                          },
                          builder: (_, v, child) => Opacity(
                              opacity: ((1 - v) * 5).clamp(0, 1),
                              child: Transform.translate(
                                  offset: Offset(0, reduce ? 0 : 30 - v * 90),
                                  child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        if (!reduce)
                                          for (int i = 0; i < 18; i++)
                                            Transform.translate(
                                                offset: Offset.fromDirection(
                                                    i * math.pi / 9,
                                                    150 *
                                                        Curves.easeOut
                                                            .transform(v)),
                                                child: Icon(
                                                    i.isEven
                                                        ? Icons.star_rounded
                                                        : Icons
                                                            .monetization_on_rounded,
                                                    color: i % 3 == 0
                                                        ? Colors.orange
                                                        : gold,
                                                    size: 14 + i % 4 * 4.0)),
                                        Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (chest)
                                                DecoratedBox(
                                                    decoration:
                                                        const BoxDecoration(
                                                            gradient:
                                                                RadialGradient(
                                                                    colors: [
                                                          gold,
                                                          Colors.transparent
                                                        ])),
                                                    child: AnimatedSwitcher(
                                                        duration:
                                                            const Duration(
                                                                milliseconds:
                                                                    260),
                                                        child: artPiece(
                                                            v < .18
                                                                ? 'play_chest'
                                                                : 'play_chest_done',
                                                            height: 155))),
                                              if (cat)
                                                artPiece('play_cat_done',
                                                    height: 72),
                                              Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 18,
                                                      vertical: 12),
                                                  decoration: BoxDecoration(
                                                      color: forestDeep,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              24),
                                                      border: Border.all(
                                                          color: gold,
                                                          width: 2)),
                                                  child: Text(text,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w900)))
                                            ])
                                      ])))))))));
  overlay.insert(entry);
}

class FirstVisit extends StatefulWidget {
  final GameController c;
  final Widget welcome;
  const FirstVisit(this.c, this.welcome, {super.key});
  @override
  State<FirstVisit> createState() => _FirstVisitState();
}

class _FirstVisitState extends State<FirstVisit> {
  int step = 0;
  void finish() => setState(() => widget.c.sawIntro = true);
  void confirm() {
    if (step != 1) return;
    setState(() => step = 2);
    widget.c.demoBedDay = dayKey();
    widget.c.celebrate();
    burst(context, 'Nice work!   +20 XP   +10 coins');
  }

  @override
  Widget build(BuildContext context) {
    if (widget.c.sawIntro) return widget.welcome;
    return Scaffold(
        backgroundColor: cream,
        body: SafeArea(
            child: Column(children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                const Expanded(
                    child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Logo(size: 27))),
                TextButton(onPressed: finish, child: const Text('Skip tour'))
              ])),
          Expanded(
              child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Stack(fit: StackFit.expand, children: [
                        AnimatedSwitcher(
                            duration: const Duration(milliseconds: 450),
                            child: Image.asset(
                                step == 0
                                    ? 'assets/art/homeverse_hero_house.png'
                                    : 'assets/art/room_bedroom.png',
                                key: ValueKey(step == 0),
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                cacheWidth: 820)),
                        if (step > 0)
                          Align(
                              alignment: const Alignment(-.5, .36),
                              child: FractionallySizedBox(
                                  widthFactor: .6,
                                  heightFactor: .47,
                                  child: GestureDetector(
                                      onTap: step == 1 ? confirm : null,
                                      child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            AnimatedSwitcher(
                                                duration: const Duration(
                                                    milliseconds: 460),
                                                child: artPiece(step == 1
                                                    ? 'habit_bed_untidy'
                                                    : 'bed')),
                                            if (step == 1)
                                              const Align(
                                                  alignment:
                                                      Alignment.topCenter,
                                                  child: GentleFloat(
                                                      child: Icon(
                                                          Icons
                                                              .arrow_circle_down_rounded,
                                                          color: gold,
                                                          size: 42)))
                                          ])))),
                        AnimatedAlign(
                            duration: const Duration(milliseconds: 450),
                            alignment: Alignment(step == 0 ? 0 : .78, .78),
                            child: FractionallySizedBox(
                                heightFactor: step == 0 ? 0.55 : .42,
                                child: artPiece([
                                  'play_wave',
                                  'play_reach',
                                  'play_win'
                                ][step]))),
                        Positioned(
                            left: 14,
                            right: 14,
                            top: 14,
                            child: GameCard(
                                child: Text(
                                    [
                                      "Welcome home! Let’s make today a little better.",
                                      "Have you made your real bed today?",
                                      "Every little thing you do in real life helps your virtual home grow!"
                                    ][step],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        color: forest,
                                        fontWeight: FontWeight.w900))))
                      ])))),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: GameButton(
                  [
                    'Enter bedroom',
                    "Yes, I’ve done it!",
                    'Create my home'
                  ][step],
                  color: gold,
                  onPressed: step == 0
                      ? () => setState(() => step = 1)
                      : step == 1
                          ? confirm
                          : finish)),
          if (step == 1)
            TextButton(
                onPressed: () {
                  widget.c.laterBed = true;
                  finish();
                },
                child: const Text('Remind me later'))
          else
            Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                    step == 2
                        ? 'Start a new home with a bedroom to keep this reward.'
                        : 'Play the game. Improve your life.',
                    textAlign: TextAlign.center))
        ])));
  }
}

class DailyTreasure extends StatelessWidget {
  final GameController c;
  final bool compact;
  const DailyTreasure(this.c, {super.key, this.compact = false});
  Future<void> open(BuildContext context) async {
    bool won = false;
    try {
      await c.change((g) => won = g.habits.chest(g, DateTime.now()));
      if (won) {
        c.celebrate();
        if (context.mounted) {
          burst(context, 'Daily treasure!\n+40 XP   +30 coins   +1 gem',
              chest: true);
        }
      }
    } catch (e) {
      if (context.mounted) toast(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = c.game, now = DateTime.now();
    final (count, target) = g.habits.goal(g, now);
    final claimed = g.habits.bonuses.contains('${dayKey(now)}:chest');
    final ready = !claimed && target > 0 && count >= target;
    final label = claimed
        ? 'Collected'
        : ready
            ? 'Open chest'
            : target == 0
                ? 'No tasks'
                : '$count/$target';
    final icon = GentleFloat(
        distance: ready ? 5 : 2,
        child: artPiece(claimed ? 'play_chest_done' : 'play_chest',
            height: compact ? 44 : 104));
    if (compact) {
      return InkWell(
          onTap: ready ? () => open(context) : null,
          child: Column(children: [
            icon,
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11))
          ]));
    }
    return GameCard(
        gradient: const LinearGradient(colors: [sunCard, Color(0xffffdf94)]),
        child: Column(children: [
          const Text('Daily treasure',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w900, color: forest)),
          icon,
          const Text('40 XP   •   30 coins   •   1 gem'),
          const SizedBox(height: 8),
          GameButton(label,
              color: gold, onPressed: ready ? () => open(context) : null),
          const SizedBox(height: 8),
          const Text(
              'Daily goal • Skipped and non-applicable activities are excluded.',
              textAlign: TextAlign.center),
          Wrap(spacing: 6, children: [
            for (final n in {1, 3, 5, if (g.dailyTarget > 0) g.dailyTarget, 0})
              ChoiceChip(
                  label: Text(n == 0 ? 'All' : '$n'),
                  selected: g.dailyTarget == n,
                  onSelected: (_) async {
                    try {
                      await c.change((g) => g.dailyTarget = n);
                    } catch (e) {
                      if (context.mounted) toast(context, errorText(e));
                    }
                  })
          ])
        ]));
  }
}

class Kitten extends StatelessWidget {
  final GameState g;
  final bool playing;
  final double size;
  const Kitten(this.g, {super.key, this.playing = false, this.size = 64});
  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: size,
      child: Stack(fit: StackFit.expand, children: [
        AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: artPiece(g.habits.bonuses.contains('pet:dog')
                ? 'corgi'
                : playing
                    ? 'play_cat_done'
                    : 'play_cat')),
        if (g.petBow)
          Align(
              alignment: const Alignment(.02, .35),
              child: Icon(Icons.favorite, color: coral, size: size * .2))
      ]));
}

class PetPlay extends StatefulWidget {
  final GameController c;
  const PetPlay(this.c, {super.key});
  @override
  State<PetPlay> createState() => _PetPlayState();
}

class _PetPlayState extends State<PetPlay> {
  bool jump = false;
  bool snack = false;
  Future<void> save(void Function(GameState) action) async {
    try {
      await widget.c.change(action);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.c.game;
    return GameCard(
        color: lavenderCard,
        child: Column(children: [
          SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Cat')),
                ButtonSegment(value: true, label: Text('Corgi'))
              ],
              selected: {
                g.habits.bonuses.contains('pet:dog')
              },
              onSelectionChanged: (v) async {
                await save((g) {
                  if (v.first) {
                    g.habits.bonuses.add('pet:dog');
                  } else {
                    g.habits.bonuses.remove('pet:dog');
                  }
                });
                if (mounted) setState(() {});
              }),
          Text(g.petName,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          GestureDetector(
              onTap: () async {
                if (jump) return;
                setState(() => jump = true);
                widget.c.celebrate();
                await Future<void>.delayed(const Duration(milliseconds: 900));
                if (mounted) setState(() => jump = false);
              },
              child: AnimatedSlide(
                  offset: jump ? const Offset(.18, -.12) : Offset.zero,
                  duration: const Duration(milliseconds: 320),
                  child: Kitten(g, playing: jump, size: 114))),
          Text(snack
              ? 'Yum!'
              : jump
                  ? (g.habits.bonuses.contains('pet:dog') ? 'Woof!' : 'Purr!')
                  : 'Tap to play'),
          TextButton.icon(
              icon: const Icon(Icons.restaurant),
              label: const Text('Feed a treat'),
              onPressed: snack
                  ? null
                  : () async {
                      setState(() => snack = true);
                      await Future<void>.delayed(const Duration(seconds: 1));
                      if (mounted) setState(() => snack = false);
                    }),
          Wrap(children: [
            TextButton(
                onPressed: () async {
                  String value = g.petName;
                  final name = await showDialog<String>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                              title: const Text('Name your cat'),
                              content: TextFormField(
                                  initialValue: value,
                                  maxLength: 18,
                                  onChanged: (s) => value = s),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, value.trim()),
                                    child: const Text('Save'))
                              ]));
                  if (name != null && name.isNotEmpty) {
                    await save((g) => g.petName = name);
                  }
                },
                child: const Text('Rename')),
            TextButton(
                onPressed: () => save((g) => g.petBow = !g.petBow),
                child: Text(g.petBow ? 'Remove charm' : 'Heart charm')),
            TextButton(
                onPressed: () => save((g) => g.catFollows = !g.catFollows),
                child: Text(g.catFollows ? 'Stay here' : 'Follow me'))
          ])
        ]));
  }
}
