import 'album_art.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';
import 'home_screens.dart' show BuilderScreen;
import 'play.dart' show artPiece;
import 'services.dart';
import 'theme.dart';

class CollectionTile extends StatelessWidget {
  final GameController c;
  final Treasure t;
  const CollectionTile(this.c, this.t, {super.key});
  @override
  Widget build(BuildContext context) {
    final g = c.game;
    final open = g.habits.collectibles.contains(t.title);
    final a = g.activity(t);
    final label = !open
        ? t.requirement
        : a.dead
            ? 'Replant'
            : a.won
                ? 'Open reward'
                : t.mission;
    return GameCard(
        onTap: open
            ? () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => CollectionScreen(c, t)))
            : null,
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: open
                ? [Colors.white, g.earned(t) ? sunCard : mintCard]
                : [Colors.white, const Color(0xfff2f3ec)]),
        borderColor: open ? green : cardBorder,
        padding: const EdgeInsets.all(8),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Expanded(
              child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(
                child: Image.asset('assets/art/${t.artwork}.png',
                    fit: BoxFit.contain,
                    cacheWidth: 240,
                    color: open ? null : muted.withValues(alpha: .42),
                    colorBlendMode: BlendMode.srcIn,
                    semanticLabel: t.title)),
            if (t.plant && open && a.growth > 0 && !a.won)
              Positioned(
                  bottom: 0,
                  left: 16,
                  right: 16,
                  child: Progress(a.growth / a.target, height: 6)),
            if (!open)
              const Positioned(
                  bottom: 0,
                  right: 4,
                  child: Icon(Icons.lock_rounded, size: 20, color: muted)),
            if (g.earned(t))
              const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(Icons.stars_rounded, color: goldDeep))
          ])),
          Text(t.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontWeight: FontWeight.w900, fontSize: 14, color: ink)),
          const SizedBox(height: 5),
          Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 7),
              decoration: BoxDecoration(
                  color: open ? forest : Colors.transparent,
                  borderRadius: BorderRadius.circular(14)),
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12,
                      color: open ? Colors.white : muted,
                      fontWeight: FontWeight.bold)))
        ]));
  }
}

/// Show what the prize actually does and open the existing, validated builder.
class _GiftDecoration extends StatelessWidget {
  final GameController c;
  final String itemId;
  const _GiftDecoration(this.c, this.itemId);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final item = itemById(itemId);
        final available = c.game.available(itemId);
        return GameCard(
            color: sunCard,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    SizedBox.square(dimension: 72, child: artPiece(item.art)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          const Text('Your collectible reward',
                              style: TextStyle(
                                  color: forest, fontWeight: FontWeight.w800)),
                          Text(item.name,
                              style: Theme.of(context).textTheme.titleLarge),
                          Text(
                              available > 0
                                  ? '$available ready to place in your home'
                                  : 'Your reward is already placed or in use.',
                              style: const TextStyle(color: muted)),
                        ])),
                  ]),
                  const SizedBox(height: 10),
                  GameButton(
                      available > 0
                          ? 'Decorate with my reward'
                          : 'View my rooms',
                      icon: Icons.chair_rounded,
                      color: gold,
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => Scaffold(
                                  appBar: AppBar(
                                      title: const Text('Use my reward')),
                                  body: BuilderScreen(c,
                                      initialItem:
                                          available > 0 ? itemId : null))))),
                ]));
      });
}

class CollectionScreen extends StatefulWidget {
  final GameController c;
  final Treasure item;
  const CollectionScreen(this.c, this.item, {super.key});
  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  Treasure get t => widget.item;
  GameState get g => widget.c.game;
  bool busy = false;
  Future<void> change(
      {Care? care, int? tile, bool reset = false, bool toggle = false}) async {
    if (busy) return;
    setState(() => busy = true);
    bool prize = false;
    try {
      await widget.c.change((game) {
        if (toggle && game.earned(t)) {
          if (t == Treasure.cat) game.catFollows = !game.catFollows;
          if (t == Treasure.outfit) {
            game.avatarOutfit = game.avatarOutfit == 'Green' ? 'Blue' : 'Green';
          }
        } else {
          prize = game.play(t, care: care, tile: tile, reset: reset);
        }
      });
      if (prize) {
        await widget.c.celebrate();
        if (mounted) {
          await showPrize(context, widget.c,
              title: t.prize,
              image: t.furniturePrize ?? t.artwork,
              furniture: t.furniturePrize,
              bonus: '+20 XP  /  +30 coins');
        }
      }
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = g.activity(t);
    final done = g.earned(t);
    final gift = t.furniturePrize;
    return Scaffold(
        appBar: AppBar(title: Text(t.title)),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                        children: [
                          AlbumScene(
                              t.index,
                              t.mission,
                              done ? 'Gift collected' : 'First win gift',
                              gift ?? t.artwork,
                              large: true),
                          const SizedBox(height: 10),
                          Text('${t.prize}  /  +20 XP  /  +30 coins',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: purpleDeep,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 14),
                          if (done && gift != null)
                            Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _GiftDecoration(widget.c, gift)),
                          if (done && !a.won)
                            const Padding(
                                padding: EdgeInsets.only(bottom: 10),
                                child: Text(
                                    'Practice replay · Your first-win prize stays yours.',
                                    style: TextStyle(color: muted))),
                          if (t.plant) ...garden(a) else ...puzzle(a),
                          if (a.note.isNotEmpty || a.won)
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: GameCard(
                                    color: a.dead
                                        ? peach
                                        : a.won
                                            ? sunCard
                                            : skyCard,
                                    child: Text(
                                        a.won
                                            ? switch (t) {
                                                Treasure.cat =>
                                                  'Your cat made it home! Take it along on your walks.',
                                                Treasure.garden =>
                                                  'Orchard is ready. Open Build to decorate your new room.',
                                                Treasure.outfit =>
                                                  'Your green outfit is ready to wear.',
                                                _ =>
                                                  '${a.note} Find your reward in Build.'
                                              }
                                            : a.note,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: forest)))),
                          if (done &&
                              (t == Treasure.cat || t == Treasure.outfit))
                            GameButton(
                                t == Treasure.cat
                                    ? (g.catFollows
                                        ? 'Let cat rest'
                                        : 'Take cat along')
                                    : (g.avatarOutfit == 'Green'
                                        ? 'Wear blue'
                                        : 'Wear green'),
                                onPressed:
                                    busy ? null : () => change(toggle: true)),
                          if (a.dead || a.won)
                            Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: GameButton(
                                    t.plant ? 'Plant a new seed' : 'Play again',
                                    color: gold,
                                    onPressed: busy
                                        ? null
                                        : () => change(reset: true)))
                          else if (!t.plant)
                            TextButton(
                                onPressed:
                                    busy ? null : () => change(reset: true),
                                child: const Text('Reset puzzle'))
                        ])))));
  }

  String weather(int delta) => delta == 1
      ? '🌧 +1'
      : delta == -2
          ? '☀ −2'
          : '⛅ −1';
  List<Widget> garden(CollectionGame a) => [
        GameCard(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: a.dead
                    ? [creamWarm, peach]
                    : [skyCard, Colors.white, mintCard]),
            child: Column(children: [
              Row(children: [
                Text('Turn ${a.turn + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                const Spacer(),
                for (int i = 0; i < 3; i++)
                  Icon(Icons.favorite_rounded,
                      color: i < a.health ? coral : Colors.black12)
              ]),
              SizedBox(
                  height: 154, width: double.infinity, child: PlantView(a)),
              Text(
                  '${a.dead ? "Wilted" : a.won ? "Fully grown" : a.growth == 0 ? "Seed" : a.growth < 3 ? "Sprout" : "Growing"}  •  ${a.growth}/${a.target}',
                  style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Progress(a.growth / a.target, color: green)
            ])),
        if (!a.dead && !a.won) ...[
          const SizedBox(height: 12),
          Text(
              'Water this turn  ${weather(a.weather(0))}     Next  ${weather(a.weather(1))}',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, color: forest)),
          meter('Water', a.water, 10, Colors.blue),
          if (a.fern) meter('Humidity', a.humidity, 10, purple),
          meter('Nutrients', a.food, 3, goldDeep),
          const SizedBox(height: 8),
          Text(
              'Choose one action, then weather applies. Keep water${a.fern ? " and humidity" : ""} at 3–7. Outside 2–8 costs a heart. Each nutrient lasts two growth turns.${a.fern ? " Rain adds 2 humidity. Other weather removes 1." : ""}'),
          const SizedBox(height: 8),
          const Text('More than 3 nutrients kills the plant immediately.',
              style: TextStyle(fontWeight: FontWeight.bold, color: coralDeep)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (action, label, icon) in [
              (Care.water, 'Water +3', Icons.water_drop),
              (
                Care.feed,
                a.food > 1 ? 'Feed +2 • lethal' : 'Fertilizer +2',
                Icons.grass
              ),
              (Care.drain, 'Drain −3', Icons.filter_alt),
              if (a.fern) (Care.mist, 'Mist +3', Icons.cloud),
              if (a.fern) (Care.vent, 'Vent −3', Icons.air),
              (Care.wait, 'Wait', Icons.hourglass_bottom)
            ])
              FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: action == Care.feed && a.food > 1
                          ? coralDeep
                          : forest),
                  onPressed: busy ? null : () => change(care: action),
                  icon: Icon(icon, size: 17),
                  label: Text(label))
          ])
        ]
      ];
  Widget meter(String name, int value, int max, Color color) => Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(children: [
        SizedBox(
            width: 100,
            child: Text('$name $value',
                style: const TextStyle(fontWeight: FontWeight.w800))),
        Expanded(
            child: Row(children: [
          for (int i = 0; i < max; i++)
            Expanded(
                child: Container(
                    height: 13,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                        color: i < value ? color : Colors.black12,
                        borderRadius: BorderRadius.circular(5))))
        ]))
      ]));
  List<Widget> puzzle(CollectionGame a) {
    final cottage = t == Treasure.cottage || t.lights != null,
        cat = t == Treasure.cat,
        outfit = t == Treasure.outfit || t.order != null;
    final n = cottage
        ? 3
        : outfit
            ? 2
            : 4;
    final cloth = t.labels.isNotEmpty
        ? t.labels
        : const ['🌹 Rose', '⭐ Gold', '💧 Blue', '🌿 Mint'];
    return [
      Text(
          t.lights != null
              ? '${t.clue} Each tap flips that tile and its horizontal and vertical neighbors.'
              : t.order != null
                  ? t.clue
                  : switch (t) {
                      Treasure.cottage =>
                        'Light all nine windows. Each switch flips its window and the windows directly above, below and beside it.',
                      Treasure.outfit =>
                        'Arrange four patches. Gold goes last. Rose comes immediately before Mint. Blue is earlier than Rose.',
                      Treasure.cat =>
                        'Collect both fish and reach the house in 10 moves. Tap an adjacent tile to walk. Avoid rocks.',
                      _ =>
                        'Plant four trees so no two share a row, column or diagonal. Tap again to remove a tree.'
                    },
          style: const TextStyle(fontSize: 16, height: 1.35)),
      const SizedBox(height: 14),
      if (outfit)
        Text(
            a.board == 0
                ? (t.order != null ? 'Tap in order' : 'Choose your first patch')
                : a.board
                    .toString()
                    .split('')
                    .map((x) => cloth[int.parse(x) - 1])
                    .join('  '),
            textAlign: TextAlign.center),
      if (cat)
        Text(
            'Fish  ${(a.board & 16 != 0 ? 1 : 0) + (a.board & 32 != 0 ? 1 : 0)}/2'),
      GameCard(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: cottage
                  ? [const Color(0xff34537a), const Color(0xff171b38)]
                  : [const Color(0xffade7be), const Color(0xff429981)]),
          child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: n,
              mainAxisSpacing: 7,
              crossAxisSpacing: 7,
              childAspectRatio: outfit ? 1.6 : 1,
              children: [
                for (int i = 0; i < n * n; i++)
                  Builder(builder: (_) {
                    final on = a.board & (1 << i) != 0;
                    final used =
                        outfit && a.board.toString().contains('${i + 1}');
                    final symbol = cottage
                        ? (on ? (t == Treasure.hedge ? '🌿' : '✨') : '＋')
                        : outfit
                            ? cloth[i]
                            : cat
                                ? (i == a.position
                                    ? '🐈'
                                    : CollectionGame.walls.contains(i)
                                        ? '🪨'
                                        : i == 15
                                            ? '🏡'
                                            : i == 3 && a.board & 16 == 0 ||
                                                    i == 8 && a.board & 32 == 0
                                                ? '🐟'
                                                : '·')
                                : on
                                    ? '🌳'
                                    : '＋';
                    final sprite = cottage && on
                        ? (t == Treasure.hedge ? 'hedge' : 'lantern')
                        : cat && i == a.position
                            ? 'play_cat'
                            : cat && i == 15
                                ? 'homeverse_cottage'
                                : !cat && !cottage && !outfit && on
                                    ? 'topiary'
                                    : null;
                    return Material(
                        color: cottage
                            ? (on ? gold : forest)
                            : used
                                ? Colors.black12
                                : cream,
                        borderRadius: BorderRadius.circular(13),
                        child: InkWell(
                            borderRadius: BorderRadius.circular(13),
                            onTap: busy || a.won || a.outOfMoves || used
                                ? null
                                : () => change(tile: i),
                            child: Center(
                                child: sprite != null
                                    ? Padding(
                                        padding: const EdgeInsets.all(5),
                                        child: artPiece(sprite))
                                    : FittedBox(
                                        child: Text(symbol,
                                            style: TextStyle(
                                                fontSize: outfit ? 18 : 29,
                                                color: cottage
                                                    ? Colors.white
                                                    : forest,
                                                fontWeight:
                                                    FontWeight.bold))))));
                  })
              ])),
      const SizedBox(height: 8),
      Text(cat ? '${10 - a.steps} moves left' : 'Moves: ${a.steps}',
          textAlign: TextAlign.center)
    ];
  }
}

class PlantView extends StatelessWidget {
  final CollectionGame a;
  const PlantView(this.a, {super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
      tween: Tween(end: a.growth / a.target),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOut,
      builder: (_, growth, __) =>
          CustomPaint(painter: _PlantPainter(growth, a.fern, a.dead)));
}

class _PlantPainter extends CustomPainter {
  final double growth;
  final bool fern, dead;
  _PlantPainter(this.growth, this.fern, this.dead);
  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 160, size.height / 160);
    canvas.translate(size.width / 2, size.height);
    canvas.scale(scale);
    final p = Paint()..strokeCap = StrokeCap.round;
    void oval(double x, double y, double w, double h, Color color) =>
        canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: w, height: h),
            p..color = color);
    oval(0, -7, 112, 14, Colors.black12);
    final tip = dead ? -62.0 : -53 - 72 * growth;
    final leaf = dead ? const Color(0xff916238) : green;
    canvas.drawLine(
        const Offset(0, -45),
        Offset(0, tip),
        p
          ..color = leaf
          ..strokeWidth = 5);
    for (int i = 0; i < (growth * (fern ? 8 : 4)).ceil(); i++) {
      for (final side in [-1, 1]) {
        canvas.save();
        canvas.translate(0, -53 - i * (fern ? 8.0 : 15.0));
        canvas.scale(side.toDouble(), 1);
        canvas.rotate(dead ? 0.7 : -.47);
        final length = (fern ? 46.0 : 32.0) - i * 2;
        oval(length / 2, 0, length, fern ? 10 : 16,
            i.isEven || dead ? leaf : const Color(0xff70ba37));
        canvas.restore();
      }
    }
    if (!dead && !fern && growth > .65) {
      canvas.save();
      canvas.translate(0, tip);
      canvas.scale((growth - .65) / .35);
      for (int i = 0; i < 8; i++) {
        canvas.rotate(math.pi / 4);
        oval(0, -14, 16, 28,
            i.isEven ? const Color(0xffef5579) : const Color(0xffff8a9e));
      }
      oval(0, 0, 22, 22, gold);
      canvas.restore();
    }
    canvas.drawPath(
        Path()
          ..moveTo(-37, -44)
          ..lineTo(37, -44)
          ..lineTo(28, -7)
          ..lineTo(-28, -7)
          ..close(),
        p..color = const Color(0xffcb6141));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(-42, -51, 84, 13), const Radius.circular(6)),
        p..color = const Color(0xfffa9260));
    oval(0, -24, 12, 12, gold);
  }

  @override
  bool shouldRepaint(_PlantPainter old) =>
      growth != old.growth || dead != old.dead || fern != old.fern;
}
