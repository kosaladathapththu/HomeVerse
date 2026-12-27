import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';
import 'services.dart';
import 'theme.dart';
import 'world.dart';

/// The first two saved rooms share the ground floor. Open landings
/// keep both wings accessible even if the top floor has only one room.
List<int> connectedRooms(int index, int count) {
  if (index < 0 || index >= count) return [];
  return [
    for (final i in [index ^ 1, index - 2, index + 2])
      if (i >= 0 && i < count) i
  ];
}

class DreamHouseBanner extends StatelessWidget {
  final GameController c;
  const DreamHouseBanner(this.c, {super.key});
  @override
  Widget build(BuildContext context) {
    final g = c.game;
    return GameCard(
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => DreamHouse(c))),
        padding: const EdgeInsets.all(10),
        gradient: const LinearGradient(
            colors: [Color(0xff293354), Color(0xff583584)]),
        child: Row(children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset('assets/art/homeverse_hero_house.png',
                  width: 74, height: 70, fit: BoxFit.cover, cacheWidth: 200)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    g.mansionUnlocked
                        ? 'Enter Dream House'
                        : 'Road to level 100',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 17)),
                Text(
                    g.mansionUnlocked
                        ? '${g.rooms.length} rooms under one roof'
                        : '${GameState.finalXp - g.xp} XP to Dream House',
                    style: const TextStyle(color: sunCard, fontSize: 12)),
                if (!g.mansionUnlocked) ...[
                  const SizedBox(height: 5),
                  Progress(g.xp / GameState.finalXp, height: 7, color: gold)
                ]
              ])),
          Icon(
              g.mansionUnlocked
                  ? Icons.arrow_forward_rounded
                  : Icons.lock_rounded,
              color: gold)
        ]));
  }
}

class RoomPassages extends StatelessWidget {
  final GameController c;
  final String id;
  const RoomPassages(this.c, this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final rooms = c.game.rooms;
    final index = rooms.indexWhere((r) => r['id'] == id);
    return Wrap(
        spacing: 6,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: [
          for (final i in connectedRooms(index, rooms.length))
            ActionChip(
                avatar: Icon(
                    i ~/ 2 == index ~/ 2
                        ? Icons.door_front_door_rounded
                        : i > index
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                    size: 18,
                    color: forest),
                label: Text(rooms[i]['name'].toString(),
                    overflow: TextOverflow.ellipsis),
                onPressed: () => Navigator.pushReplacement(
                    context,
                    PageRouteBuilder<void>(
                        pageBuilder: (_, __, ___) =>
                            WorldRoomScreen(c, rooms[i]['id'].toString()),
                        transitionsBuilder: (_, anim, __, child) =>
                            SlideTransition(
                                position: Tween(
                                        begin:
                                            i ~/ 2 == index ~/ 2
                                                ? Offset(i > index ? 1 : -1, 0)
                                                : Offset(0, i > index ? -1 : 1),
                                        end: Offset.zero)
                                    .animate(CurvedAnimation(
                                        parent: anim,
                                        curve: Curves.easeOutCubic)),
                                child: child))))
        ]);
  }
}

class DreamHouse extends StatelessWidget {
  final GameController c;
  const DreamHouse(this.c, {super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final g = c.game;
        final rooms = g.rooms;
        return Scaffold(
            backgroundColor: const Color(0xff162745),
            appBar: AppBar(
                title: Text(g.mansionUnlocked ? g.homeName : 'Dream House'),
                backgroundColor: const Color(0xff162745),
                foregroundColor: Colors.white),
            body: SafeArea(
                child: Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: ListView(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 28),
                            children: [
                              if (!g.mansionUnlocked) ...[
                                ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Image.asset(
                                        'assets/art/homeverse_hero_house.png',
                                        height: 208,
                                        fit: BoxFit.cover,
                                        cacheWidth: 760)),
                                const SizedBox(height: 14),
                                const Text('One house, all your rooms',
                                    style: TextStyle(
                                        color: gold,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 22)),
                                const Text(
                                    'Reach level 100 to connect your decorated rooms with doors and stairways.',
                                    style: TextStyle(color: Colors.white)),
                                const SizedBox(height: 12),
                                Progress(g.xp / GameState.finalXp, color: gold),
                                for (final (gate, id) in GameState.milestones
                                    .where((entry) => entry.$1 >= 50))
                                  ListTile(
                                      leading: Image.asset(
                                          'assets/art/${itemById(id).art}.png',
                                          width: 50,
                                          cacheWidth: 125),
                                      title: Text('Level $gate',
                                          style: const TextStyle(
                                              color: sunCard,
                                              fontWeight: FontWeight.bold)),
                                      subtitle: Text(
                                          gate == 100
                                              ? 'Dream House + patio lantern'
                                              : itemById(id).name,
                                          style: const TextStyle(
                                              color: Colors.white)),
                                      trailing: Icon(
                                          g.level >= gate ? Icons.stars_rounded : Icons.lock_outline,
                                          color: gold))
                              ] else ...[
                                const Text('★   DREAM HOUSE   ★',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        letterSpacing: 2,
                                        color: gold,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 21)),
                                const Text(
                                    'Tap a room to enter. Use its doors and stairs to explore.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white)),
                                const SizedBox(height: 12),
                                const AspectRatio(
                                    aspectRatio: 4,
                                    child: CustomPaint(painter: _Roof())),
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9),
                                    child: DecoratedBox(
                                        decoration: BoxDecoration(
                                            color: const Color(0xff69372f),
                                            border: Border.all(
                                                color: const Color(0xffedb666),
                                                width: 4),
                                            boxShadow: const [
                                              BoxShadow(
                                                  color: Colors.black38,
                                                  blurRadius: 16)
                                            ]),
                                        child: Column(children: [
                                          for (int floor =
                                                  (rooms.length - 1) ~/ 2;
                                              floor >= 0 && rooms.isNotEmpty;
                                              floor--)
                                            Column(children: [
                                              Row(children: [
                                                Expanded(
                                                    child: _RoomWindow(
                                                        c, rooms[2 * floor])),
                                                SizedBox(
                                                    width: 28,
                                                    child: Column(children: [
                                                      const Icon(
                                                          Icons.stairs_rounded,
                                                          color: gold,
                                                          size: 21),
                                                      Text('${floor + 1}',
                                                          style: const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900)),
                                                      if (2 * floor + 1 <
                                                          rooms.length)
                                                        const Icon(
                                                            Icons
                                                                .meeting_room_rounded,
                                                            color: sunCard,
                                                            size: 20)
                                                    ])),
                                                if (2 * floor + 1 <
                                                    rooms.length)
                                                  Expanded(
                                                      child: _RoomWindow(c,
                                                          rooms[2 * floor + 1]))
                                                else
                                                  const Expanded(
                                                      child: _Balcony())
                                              ]),
                                              Container(
                                                  height: 8,
                                                  decoration: const BoxDecoration(
                                                      gradient: LinearGradient(
                                                          begin: Alignment
                                                              .topCenter,
                                                          end: Alignment
                                                              .bottomCenter,
                                                          colors: [
                                                        Color(0xffffd898),
                                                        Color(0xffa75e35)
                                                      ])))
                                            ])
                                        ]))),
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (final art in [
                                        'topiary',
                                        'flowers',
                                        'play_door',
                                        'flowers',
                                        'topiary'
                                      ])
                                        Flexible(
                                            child: Image.asset(
                                                'assets/art/$art.png',
                                                height: 76,
                                                cacheWidth: 170))
                                    ])
                              ]
                            ])))));
      });
}

class _Balcony extends StatelessWidget {
  const _Balcony();
  @override
  Widget build(BuildContext context) => Column(children: [
        AspectRatio(
            aspectRatio: 1.26,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/art/room_garden.png',
                  fit: BoxFit.cover, cacheWidth: 420),
              const Positioned.fill(
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                    Colors.transparent,
                    Color(0x44554314)
                  ])))),
              Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                      heightFactor: .56,
                      child: Image.asset('assets/art/bench.png',
                          cacheWidth: 180))),
              for (final x in [-1.0, 1.0])
                Align(
                    alignment: Alignment(x, 1),
                    child: FractionallySizedBox(
                        widthFactor: .33,
                        child: Image.asset('assets/art/first_bloom.png',
                            cacheWidth: 128))),
              const Align(
                  alignment: Alignment.bottomCenter,
                  child: Divider(height: 6, thickness: 5, color: gold))
            ])),
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 5),
            child: Text('Sky terrace',
                style: TextStyle(color: sunCard, fontWeight: FontWeight.w800)))
      ]);
}

class _RoomWindow extends StatelessWidget {
  final GameController c;
  final Map<String, dynamic> room;
  const _RoomWindow(this.c, this.room);
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      label: room['name'].toString(),
      child: GestureDetector(
          onTap: () => enterRoom(context, c, room['id'].toString()),
          child: Column(children: [
            AspectRatio(
                aspectRatio: 1.26,
                child: ClipRect(
                    child: IgnorePointer(
                        child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox.square(
                                dimension: 360,
                                child: RoomStage(
                                    game: c.game,
                                    room: room,
                                    preview: true,
                                    player: const Offset(.75, .75),
                                    onWalk: (_) {},
                                    onDecorate: () {},
                                    onAppliance: (_) {},
                                    showAvatar:
                                        room['id'] == c.game.activeRoom)))))),
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
                child: Text(room['name'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: sunCard, fontWeight: FontWeight.w800)))
          ])));
}

class _Roof extends CustomPainter {
  const _Roof();
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final p = Paint();
    canvas.drawRect(Rect.fromLTWH(.78 * w, .16 * h, .085 * w, .7 * h),
        p..color = const Color(0xffab5745));
    canvas.drawRect(
        Rect.fromLTWH(.765 * w, .1 * h, .115 * w, .12 * h), p..color = sunCard);
    final roof = Path()
      ..moveTo(0, h)
      ..lineTo(w * .19, h * .16)
      ..lineTo(w * .81, h * .16)
      ..lineTo(w, h)
      ..close();
    canvas.save();
    canvas.clipPath(roof);
    canvas.drawPaint(p
      ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xff619b99), Color(0xff144956)])
          .createShader(Offset.zero & s));
    p.shader = null;
    for (double y = h * .22; y < h; y += h * .16) {
      canvas.drawLine(
          Offset(0, y),
          Offset(w, y),
          p
            ..color = Colors.black26
            ..strokeWidth = 3);
      for (double x = 0; x < w; x += w / 16) {
        canvas.drawLine(
            Offset(x, y),
            Offset(x + (x - w / 2) * .05, y + h * .16),
            p
              ..color = Colors.white24
              ..strokeWidth = 1);
      }
    }
    canvas.restore();
    canvas.drawLine(
        Offset(0, h - 3),
        Offset(w, h - 3),
        p
          ..color = gold
          ..strokeWidth = 6);
    final center = Offset(w / 2, h * .61);
    canvas.drawCircle(center, h * .36, p..color = const Color(0xff6c4030));
    canvas.drawCircle(center, h * .29, p..color = gold);
    canvas.drawCircle(center, h * .24, p..color = sunCard);
    for (int i = 0; i < 4; i++) {
      canvas.drawLine(
          center,
          center + Offset.fromDirection(math.pi * i / 2, h * .25),
          p
            ..color = const Color(0xff975436)
            ..strokeWidth = 3);
    }
  }

  @override
  bool shouldRepaint(_Roof old) => false;
}
