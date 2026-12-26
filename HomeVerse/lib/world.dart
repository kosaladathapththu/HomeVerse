import 'dream_house.dart';
import 'avatar_art.dart';
import 'play.dart';
import 'adventure.dart';
import 'life_progress.dart';
import 'scene_life.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';
import 'habits.dart';
import 'habit_screens.dart';
import 'placement.dart';
import 'theme.dart';
import 'services.dart';
import 'home_screens.dart' show BuilderScreen, RoomScreen;
import 'appliance_screens.dart' show ApplianceDetail, ApplianceForm;

// The world is drawn from the saved rooms, furniture and appliance records.
// Coordinates remain normalized and do not depend on device resolution.
Offset floorPoint(Size s, Offset p) => Offset(
    s.width * (.5 + .44 * (p.dx - p.dy)),
    s.height * (.47 + .20 * (p.dx + p.dy)));
Offset floorCoordinates(Size s, Offset p) {
  final a = (p.dx / s.width - .5) / .44, b = (p.dy / s.height - .47) / .20;
  return Offset((b + a) / 2, (b - a) / 2);
}

Path polygon(List<Offset> points) => Path()..addPolygon(points, true);
Color shade(Color c, double amount) =>
    Color.lerp(c, const Color(0xff34443b), amount)!;
void face(Canvas c, List<Offset> points, Color color, {Color? edge}) {
  final p = polygon(points);
  c.drawPath(p, Paint()..color = color);
  if (edge != null) {
    c.drawPath(
        p,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
  }
}

class WorldRoomPainter extends CustomPainter {
  final int wall, floor;
  const WorldRoomPainter({this.wall = 0, this.floor = 0});
  static const walls = [
    Color(0xffc5def3),
    Color(0xffccebd0),
    Color(0xfff1d3be),
    Color(0xffdcd2f8)
  ];
  static const floors = [
    Color(0xffd6a16f),
    Color(0xffedcf99),
    Color(0xffb9c4cc),
    Color(0xff9ec3a4)
  ];
  @override
  void paint(Canvas c, Size s) {
    final bg = Paint()
      ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xffaee4f8), Color(0xffe9f4cd)])
          .createShader(Offset.zero & s);
    c.drawRect(Offset.zero & s, bg);
    c.drawCircle(Offset(s.width * .83, s.height * .13), s.width * .07,
        Paint()..color = const Color(0xffffe19a));
    final a = floorPoint(s, const Offset(0, 1)),
        b = floorPoint(s, Offset.zero),
        d = floorPoint(s, const Offset(1, 1)),
        e = floorPoint(s, const Offset(1, 0));
    final lift = s.height * .23, depth = s.height * .035;
    final aa = a.translate(0, -lift),
        bb = b.translate(0, -lift),
        ee = e.translate(0, -lift);
    final wc = walls[wall % walls.length], fc = floors[floor % floors.length];
    c.drawOval(
        Rect.fromCenter(
            center: Offset(s.width * .5, s.height * .83),
            width: s.width * .88,
            height: s.height * .13),
        Paint()..color = const Color(0x27718558));
    face(c, [a, d, d.translate(0, depth), a.translate(0, depth)],
        shade(fc, .27));
    face(c, [d, e, e.translate(0, depth), d.translate(0, depth)],
        shade(fc, .37));
    face(c, [b, e, d, a], fc);
    for (int i = 1; i < 8; i++) {
      final t = i / 8,
          pen = Paint()
            ..color = shade(fc, .2).withValues(alpha: .36)
            ..strokeWidth = .8;
      c.drawLine(floorPoint(s, Offset(t, 0)), floorPoint(s, Offset(t, 1)), pen);
      c.drawLine(floorPoint(s, Offset(0, t)), floorPoint(s, Offset(1, t)), pen);
    }
    face(c, [a, b, bb, aa], wc);
    face(c, [b, e, ee, bb], shade(wc, .10));
    c.drawLine(
        aa,
        bb,
        Paint()
          ..color = Colors.white.withValues(alpha: .8)
          ..strokeWidth = 3);
    c.drawLine(
        bb,
        ee,
        Paint()
          ..color = Colors.white.withValues(alpha: .8)
          ..strokeWidth = 3);
    Offset window(double t, double z) =>
        Offset.lerp(a, b, t)!.translate(0, -lift * z);
    final win = [
      window(.2, .30),
      window(.68, .30),
      window(.68, .83),
      window(.2, .83)
    ];
    face(c, win, const Color(0xffa8e2f2));
    c.drawPath(
        polygon(win),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4);
    c.drawLine(
        window(.44, .30),
        window(.44, .83),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2);
    c.drawLine(
        window(.2, .565),
        window(.68, .565),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant WorldRoomPainter old) =>
      old.wall != wall || old.floor != floor;
}

class WorldAvatar extends StatelessWidget {
  final GameState game;
  final double size;
  final String? pose, outfitOverride, hairOverride;
  const WorldAvatar(this.game,
      {this.size = 48,
      this.pose,
      this.outfitOverride,
      this.hairOverride,
      super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: SizedBox(
          width: size,
          height: size * 1.65,
          child: Stack(children: [
            Positioned(
                left: size * .22,
                right: size * .22,
                bottom: 0,
                height: size * .15,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: const Color(0x40312c26)))),
            Positioned.fill(
                child: AvatarArt(
              outfit: outfitOverride ?? game.avatarOutfit,
              hair: hairOverride ?? game.avatarHair,
              pose: pose,
            )),
            if ((hairOverride ?? game.avatarHair) == 'Side part' &&
                (outfitOverride ?? game.avatarOutfit) == 'Green' &&
                pose == null)
              Positioned.fill(
                  child: ClipRect(
                      clipper: const _HairClip(),
                      child: Image.asset('assets/art/play_hair.png',
                          cacheWidth: 196, fit: BoxFit.contain))),
            if (game.catFollows)
              Positioned(
                  right: 0,
                  bottom: 0,
                  child:
                      Kitten(game, size: size * .68, playing: pose == 'win')),
          ])));
}

class _HairClip extends CustomClipper<Rect> {
  const _HairClip();
  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width, size.height * .25);
  @override
  bool shouldReclip(_HairClip oldClipper) => false;
}

String roomAsset(String type) {
  final key = switch (type) {
    'Bedroom' => 'bedroom',
    'Living room' => 'living',
    'Kitchen' => 'kitchen',
    'Bathroom' => 'bathroom',
    'Study' || 'Study room' => 'study',
    'Garden' => 'garden',
    'Utility room' => 'utility',
    _ => 'environment',
  };
  return 'assets/art/room_$key.png';
}

Widget sprite(String name, {double? width, double? height}) =>
    Image.asset('assets/art/$name.png',
        cacheWidth: 256,
        width: width,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.chair_rounded, color: forest));

// The floor coordinate marks the middle of the contact shadow.
// The transparent furniture sprites include headroom above the object.
Rect furnitureRect(Size room, Offset point, String art) {
  final bed = art == 'bed' || art == 'woodbed';
  final scale = switch (art) {
    'bed' || 'woodbed' || 'sofa' => .39,
    'lamp' || 'plant' || 'herbs' || 'reading' || 'lantern' => .18,
    'beanbag' || 'stool' || 'nightstand' || 'hamper' || 'chair' => .23,
    _ => .31,
  };
  final side = room.shortestSide * scale;
  final anchor = floorPoint(room, point);
  final inset = side * .4;
  final x = anchor.dx.clamp(inset, room.width - inset);
  final y =
      anchor.dy.clamp(room.height * (bed ? .585 : .53), room.height * .815);
  return Rect.fromLTWH(x - side / 2, y - side * (bed ? .71 : .80), side, side);
}

class FloorFurniture extends StatelessWidget {
  final String art;
  final bool flipped, selected;
  const FloorFurniture(this.art,
      {required this.flipped, this.selected = false, super.key});

  @override
  Widget build(BuildContext context) {
    final bed = art == 'bed' || art == 'woodbed';
    return Stack(fit: StackFit.expand, children: [
      Align(
        alignment: Alignment(0, bed ? 1.16 : 1.28),
        child: FractionallySizedBox(
          widthFactor: .61,
          heightFactor: bed ? .61 : .53,
          child: Transform.scale(
            scaleY: bed ? .48 : .38,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  color: const Color(0x442b180e),
                  borderRadius: BorderRadius.circular(10),
                  border: selected
                      ? Border.all(color: const Color(0xffffe396), width: 3)
                      : null,
                  boxShadow: [
                    const BoxShadow(color: Color(0x882c160a), blurRadius: 10),
                    if (selected)
                      const BoxShadow(color: Color(0x99ffbf41), blurRadius: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      Transform.flip(flipX: flipped, child: sprite(art)),
    ]);
  }
}

void enterRoom(BuildContext context, GameController c, String id,
    {String? missionId}) {
  Navigator.push(
      context,
      PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) =>
              WorldRoomScreen(c, id, missionId: missionId),
          transitionsBuilder: (_, a, __, child) => FadeTransition(
              opacity: a,
              child: ScaleTransition(
                  scale: Tween(begin: .88, end: 1.0).animate(
                      CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                  child: child))));
}

class HouseWorld extends StatefulWidget {
  final GameController c;
  const HouseWorld(this.c, {super.key});
  @override
  State<HouseWorld> createState() => _HouseWorldState();
}

class _HouseWorldState extends State<HouseWorld> {
  String? focused;
  final strip = ScrollController();

  @override
  void dispose() {
    strip.dispose();
    super.dispose();
  }

  void select(int index) {
    final rooms = widget.c.game.rooms;
    setState(() => focused = rooms[index]['id'].toString());
    if (strip.hasClients) {
      final offset = index * 108.0 + 50 - strip.position.viewportDimension / 2;
      strip.animateTo(offset.clamp(0.0, strip.position.maxScrollExtent),
          duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.c.game;
    final rooms = game.rooms;
    if (rooms.isEmpty) return const Text('Add a room to begin.');
    final id =
        game.roomById(focused ?? '') == null ? game.activeRoom : focused!;
    final index = rooms.indexWhere((room) => room['id'] == id);
    final room = rooms[index];
    final now = DateTime.now();
    final scheduled = game.habits.scheduled(game, now);
    final tasks = scheduled.where((r) =>
        r.room == id && !['na', 'skipped'].contains(game.habits.state(r, now)));
    final pending = <String, int>{};
    for (final task in scheduled) {
      if (game.habits.reminderTime(task, now) != null) {
        pending.update(task.room, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final remaining = pending[id] ?? 0;
    void enter() => enterRoom(context, widget.c, id);
    return Column(children: [
      Container(
          decoration: BoxDecoration(
              color: const Color(0xfffffdf7),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: cardBorder, width: 2),
              boxShadow: [
                BoxShadow(
                    color: forest.withValues(alpha: .16),
                    offset: const Offset(0, 5)),
                BoxShadow(
                    color: forest.withValues(alpha: .12),
                    offset: const Offset(0, 10),
                    blurRadius: 16)
              ]),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            Semantics(
                button: true,
                label: 'Enter ${room['name']}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: enter,
                  onHorizontalDragEnd: (details) {
                    final speed = details.primaryVelocity ?? 0;
                    if (speed.abs() > 80) {
                      select((index + (speed < 0 ? 1 : -1)) % rooms.length);
                    }
                  },
                  child: Stack(children: [
                    IgnorePointer(
                        child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      child: RoomStage(
                          key: ValueKey(id),
                          game: game,
                          room: room,
                          preview: true,
                          player: const Offset(.81, .55),
                          onWalk: (_) {},
                          onDecorate: enter,
                          onAppliance: (_) {}),
                    )),
                    Positioned(
                        left: 12,
                        top: 12,
                        child: Tag(room['type'].toString(),
                            icon: roomIcon(room['type'].toString()),
                            color: forest,
                            solid: true)),
                    if (tasks.isNotEmpty)
                      Positioned(
                          right: 12,
                          top: 12,
                          child: Tag(
                              remaining == 0
                                  ? 'NO TASKS LEFT'
                                  : '$remaining LEFT',
                              icon: remaining == 0
                                  ? Icons.check_circle_rounded
                                  : Icons.bolt_rounded,
                              color: remaining == 0 ? green : gold,
                              solid: true)),
                  ]),
                )),
            Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 13),
                decoration: const BoxDecoration(
                    color: Color(0xfffffdf7),
                    border:
                        Border(top: BorderSide(color: cardBorder, width: 1.5))),
                child: Row(children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(room['name'].toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -.4,
                                color: ink)),
                        const SizedBox(height: 2),
                        Text(
                            tasks.isEmpty
                                ? '${game.health(id)}% room care'
                                : remaining == 0
                                    ? 'No pending activities'
                                    : '$remaining of ${tasks.length} left today',
                            style: const TextStyle(
                                color: muted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700)),
                      ])),
                  const SizedBox(width: 10),
                  GameButton('Enter',
                      icon: Icons.arrow_forward_rounded,
                      color: gold,
                      compact: true,
                      onPressed: enter),
                ])),
          ])),
      const SizedBox(height: 10),
      Row(children: [
        Tag('ROOMS · ${index + 1} / ${rooms.length}',
            icon: Icons.meeting_room_rounded, color: forest),
        const Spacer(),
        if (rooms.length > 1) ...[
          Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorder, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                        color: forest.withValues(alpha: .14),
                        offset: const Offset(0, 2))
                  ]),
              child: IconButton(
                  tooltip: 'Previous room',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => select((index - 1) % rooms.length),
                  icon: const Icon(Icons.chevron_left_rounded, color: forest))),
          const SizedBox(width: 6),
          Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorder, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                        color: forest.withValues(alpha: .14),
                        offset: const Offset(0, 2))
                  ]),
              child: IconButton(
                  tooltip: 'Next room',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => select((index + 1) % rooms.length),
                  icon:
                      const Icon(Icons.chevron_right_rounded, color: forest))),
        ],
      ]),
      const SizedBox(height: 8),
      SizedBox(
          height: 120,
          child: ListView.separated(
              controller: strip,
              scrollDirection: Axis.horizontal,
              itemCount: rooms.length,
              separatorBuilder: (_, __) => const SizedBox(width: 9),
              itemBuilder: (context, i) {
                final r = rooms[i];
                final active = i == index;
                final left = pending[r['id']] ?? 0;
                return Semantics(
                    selected: active,
                    button: true,
                    child: InkWell(
                        onTap: () {
                          select(i);
                          enterRoom(context, widget.c, r['id'].toString());
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 102,
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                                color: active
                                    ? forest
                                    : left > 0
                                        ? sunCard
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                    color: left > 0
                                        ? gold
                                        : active
                                            ? forest
                                            : cardBorder,
                                    width: active || left > 0 ? 2.4 : 1.5),
                                boxShadow: [
                                  BoxShadow(
                                      color: active
                                          ? forestDeep
                                          : forest.withValues(alpha: .14),
                                      offset: const Offset(0, 3))
                                ]),
                            child: Column(children: [
                              Expanded(
                                  child: ClipRRect(
                                      borderRadius: BorderRadius.circular(13),
                                      child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Image.asset(
                                                roomAsset(r['type'].toString()),
                                                fit: BoxFit.cover,
                                                cacheWidth: 240),
                                            if (left > 0)
                                              Positioned(
                                                  right: 3,
                                                  top: 3,
                                                  child: CircleAvatar(
                                                      backgroundColor: gold,
                                                      radius: 13,
                                                      child: Text('$left',
                                                          semanticsLabel:
                                                              '$left pending',
                                                          style: const TextStyle(
                                                              color: forestDeep,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900))))
                                          ]))),
                              Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 3),
                                  child: Text(r['name'].toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color:
                                              active ? Colors.white : forest))),
                            ]))));
              })),
    ]);
  }
}

class WorldRoomScreen extends StatefulWidget {
  final GameController c;
  final String id;
  final String? missionId;
  const WorldRoomScreen(this.c, this.id, {this.missionId, super.key});
  @override
  State<WorldRoomScreen> createState() => _WorldRoomScreenState();
}

class _WorldRoomScreenState extends State<WorldRoomScreen> {
  Offset player = const Offset(.75, .75);
  String? pose;
  bool approaching = false;
  Future<void> sceneMenu(Map<String, dynamic> room) async {
    final garden = room['type'] == 'Garden';
    final action = await showModalBottomSheet<String>(
        context: context,
        builder: (ctx) => SafeArea(
                child: Wrap(children: [
              const ListTile(
                  title: Text('Virtual room effects'),
                  subtitle: Text('Real home checks stay unchanged.')),
              for (final (id, name, icon) in [
                if (!garden) ('open', 'Window', Icons.window),
                ('rain', 'Rain', Icons.water_drop),
                if (!garden) ('fan', 'Ceiling fan', Icons.wind_power),
                ('lamp', 'Warm light', Icons.lightbulb)
              ])
                SwitchListTile(
                    secondary: Icon(icon),
                    title: Text(name),
                    value: room[id] == true,
                    onChanged: (_) => Navigator.pop(ctx, id))
            ])));
    if (!mounted || action == null) return;
    try {
      await c.change((game) {
        final target = game.rooms.firstWhere((r) => r['id'] == widget.id);
        target[action] = target[action] != true;
        if (action == 'rain' && target[action] == true) target['open'] = true;
        if (action == 'open' && target[action] != true) target['rain'] = false;
      });
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> followRoute(List<(double, double)> route) async {
    if (!mounted || route.isEmpty) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      final end = route.last;
      setState(() => player = Offset(end.$1, end.$2));
      return;
    }
    for (final (x, y) in route) {
      if (!mounted) return;
      if ((player - Offset(x, y)).distance < .001) continue;
      // Recheck in case the layout changed during an animation.
      if (!clearWalk(
          player.dx, player.dy, x, y, c.game.roomObstacles(widget.id))) {
        return;
      }
      setState(() => player = Offset(x, y));
      await Future<void>.delayed(const Duration(milliseconds: 550));
    }
  }

  Future<void> interact(Responsibility r) async {
    if (approaching || !mounted) return;
    setState(() => approaching = true);
    try {
      final all = c.game.habits.definitions
          .where((e) => e.active && e.room == widget.id)
          .toList();
      if (!all.contains(r)) return;
      final point = responsibilityPosition(r, all.indexOf(r), all.length);
      final obstacles = c.game.roomObstacles(widget.id);
      List<(double, double)>? best;
      for (final d in [
        const Offset(.19, 0),
        const Offset(0, .19),
        const Offset(-.19, 0),
        const Offset(0, -.19)
      ]) {
        final end = Offset(point.x, point.y) + d;
        final route =
            walkingRoute(player.dx, player.dy, end.dx, end.dy, obstacles);
        if (route != null && (best == null || route.length < best.length)) {
          best = route;
        }
        if (best?.length == 1) break;
      }
      if (best != null) await followRoute(best);
      if (!mounted) return;
      final before = c.game.habits.done(r, DateTime.now());
      await objectDetails(context, c, r);
      if (!mounted ||
          before ||
          !c.game.habits.done(r, DateTime.now()) ||
          MediaQuery.disableAnimationsOf(context)) {
        return;
      }
      setState(() => pose = 'reach');
      await Future<void>.delayed(const Duration(milliseconds: 260));
      if (!mounted) return;
      setState(() => pose = 'win');
      await Future<void>.delayed(const Duration(milliseconds: 700));
    } finally {
      if (mounted) {
        setState(() {
          pose = null;
          approaching = false;
        });
      }
    }
  }

  GameController get c => widget.c;
  Future<void> walk(Offset pos) async {
    if (approaching) return;
    final target = Offset(
        pos.dx.clamp(.08, .92).toDouble(), pos.dy.clamp(.08, .92).toDouble());
    final route = walkingRoute(player.dx, player.dy, target.dx, target.dy,
        c.game.roomObstacles(widget.id));
    if (route == null) {
      toast(context, 'Choose another clear floor tile.');
      return;
    }
    setState(() => approaching = true);
    try {
      await followRoute(route);
    } finally {
      if (mounted) setState(() => approaching = false);
    }
  }

  void decorate() async {
    try {
      await c.change((g) => g.selectedRoom = widget.id);
      if (mounted) {
        await Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Decorate room')),
                body: BuilderScreen(c))));
      }
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> care() async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Care for your real room'),
                content: const Text(
                    'Have you actually cleaned or tidied this room today? Only confirm after completing the real-world task.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Not yet')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Done'))
                ]));
    if (confirmed != true || !mounted) return;
    try {
      bool earned = false;
      await c.change((g) {
        final r = g.roomById(widget.id);
        if (r == null) return;
        r['lastCare'] = dayKey();
        earned = g.completeMission('clean', roomId: widget.id);
      }, reward: true);
      if (mounted) {
        toast(
            context,
            earned
                ? 'Room cared for! +20 XP, +10 coins'
                : 'Room care updated. Daily reward already earned.');
      }
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  void openAppliance(Map<String, dynamic> a) =>
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ApplianceDetail(c, a['id'].toString())));
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final g = c.game, r = g.roomById(widget.id);
        if (r == null) {
          return Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Room not found')));
        }
        final name = r['name'].toString();
        final pending = pendingAdventures(g, DateTime.now(), room: widget.id);
        final mission =
            pending.where((task) => task.id == widget.missionId).firstOrNull ??
                pending.firstOrNull;
        final appliances =
            g.appliances.where((a) => a['room'] == widget.id).toList();
        return Scaffold(
            appBar: AppBar(title: Text(name), actions: [
              Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(
                      child: CurrencyPill(
                          value: '${g.coins}',
                          icon: Icons.monetization_on_rounded,
                          color: gold,
                          iconColor: forestDeep,
                          textColor: forestDeep)))
            ]),
            body: SafeArea(
                child: ScreenBody([
              if (mission != null)
                GameCard(
                    color: sunCard,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(children: [
                            SizedBox(
                                width: 48,
                                height: 64,
                                child: WorldAvatar(c.game,
                                    size: 38, pose: 'wave')),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  const Text('Your next little adventure',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: forest,
                                          fontWeight: FontWeight.w800)),
                                  Text(mission.name,
                                      style: const TextStyle(
                                          fontSize: 17,
                                          color: ink,
                                          fontWeight: FontWeight.w900)),
                                  Text(
                                      '${pending.length} left in this room · +${mission.xp} XP',
                                      style: const TextStyle(
                                          color: muted, fontSize: 12)),
                                ])),
                          ]),
                          const SizedBox(height: 7),
                          Text(objectPrompt(mission),
                              style:
                                  const TextStyle(color: muted, fontSize: 12)),
                          const SizedBox(height: 8),
                          GameButton('Go to activity',
                              color: gold,
                              icon: Icons.arrow_forward_rounded,
                              compact: true,
                              onPressed:
                                  approaching ? null : () => interact(mission)),
                        ])),
              GameCard(
                  color: mintCard,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  child: Column(children: [
                    Row(children: [
                      const IconMedallion(Icons.favorite_rounded,
                          color: green, iconColor: Colors.white, size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text('Room care • ${g.health(widget.id)}%',
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: forest))),
                      IconButton(
                          tooltip: 'Virtual room effects',
                          onPressed: () => sceneMenu(r),
                          icon: const Icon(Icons.tune_rounded)),
                      Tag('Lv ${g.level}',
                          icon: Icons.star_rounded, color: purple, solid: true)
                    ]),
                    const SizedBox(height: 8),
                    Progress(g.health(widget.id) / 100, height: 13),
                  ])),
              Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: cardBorder, width: 2),
                      boxShadow: [
                        BoxShadow(
                            color: forest.withValues(alpha: .16),
                            offset: const Offset(0, 5))
                      ]),
                  child: RoomStage(
                      game: g,
                      room: r,
                      player: player,
                      onWalk: walk,
                      onDecorate: decorate,
                      onAppliance: openAppliance,
                      pose: pose,
                      focusMissionId: mission?.id,
                      onResponsibility: interact)),
              if (g.mansionUnlocked) RoomPassages(c, widget.id),
              Row(children: [
                Expanded(
                    child: GameButton('Tidy room',
                        icon: Icons.cleaning_services_rounded,
                        color: gold,
                        onPressed: care)),
                const SizedBox(width: 10),
                Expanded(
                    child: GameButton('Decorate',
                        icon: Icons.chair_rounded, onPressed: decorate))
              ]),
              SectionTitle('Appliances',
                  action: 'Add',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ApplianceForm(c, roomId: widget.id)))),
              if (appliances.isEmpty)
                const GameCard(
                    child: Row(children: [
                  IconMedallion(Icons.devices_other_rounded,
                      color: skyCard, iconColor: forest, size: 42),
                  SizedBox(width: 12),
                  Expanded(
                      child: Text(
                          'No real appliances registered in this room yet.',
                          style: TextStyle(
                              color: muted, fontWeight: FontWeight.w600)))
                ])),
              for (final a in appliances)
                MenuTile(
                    title: a['name'].toString(),
                    subtitle: a['type'].toString(),
                    icon: Icons.devices_rounded,
                    badgeColor:
                        g.isDue(a) ? coral.withValues(alpha: .2) : mintCard,
                    iconColor: g.isDue(a) ? coral : forest,
                    badge: g.isDue(a) ? 'DUE' : null,
                    onTap: () => openAppliance(a)),
              const SectionTitle('Room tools'),
              Row(children: [
                Expanded(
                    child: GameButton('Room details',
                        icon: Icons.info_outline_rounded,
                        compact: true,
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => RoomScreen(c, widget.id))))),
                const SizedBox(width: 9),
                Expanded(
                    child: GameButton('Rename room',
                        icon: Icons.edit_rounded,
                        color: purple,
                        compact: true, onPressed: () async {
                  final value = await showNameDialog(context,
                      title: 'Room name',
                      initialName: r['name'].toString(),
                      maxLength: 35,
                      autofocus: true);
                  if (context.mounted && value != null && value.isNotEmpty) {
                    try {
                      await c.change(
                          (g) => g.roomById(widget.id)!['name'] = value);
                    } catch (e) {
                      if (context.mounted) toast(context, errorText(e));
                    }
                  }
                })),
              ]),
              Row(children: [
                Expanded(
                    child: GameButton('Move earlier',
                        icon: Icons.swap_horiz_rounded,
                        color: gold,
                        compact: true, onPressed: () async {
                  try {
                    await c.change((g) {
                      final index =
                          g.rooms.indexWhere((room) => room['id'] == widget.id);
                      if (index > 0) {
                        final room = g.rooms.removeAt(index);
                        g.rooms.insert(index - 1, room);
                      }
                    });
                  } catch (e) {
                    if (context.mounted) toast(context, errorText(e));
                  }
                })),
                const SizedBox(width: 9),
                Expanded(
                    child: GameButton('Return to home',
                        icon: Icons.home_rounded,
                        color: forest,
                        compact: true,
                        onPressed: () => Navigator.of(context).pop())),
              ]),
            ])));
      });
}

class VisualRoomPicker extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  const VisualRoomPicker(this.selected, this.onToggle, {super.key});
  @override
  Widget build(BuildContext context) => GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.10,
          children: [
            for (final type in roomTypes)
              GameCard(
                  color:
                      selected.contains(type) ? roomColor(type) : Colors.white,
                  borderColor: selected.contains(type) ? green : cardBorder,
                  padding: const EdgeInsets.all(8),
                  lip: selected.contains(type) ? 4 : 3,
                  onTap: () => onToggle(type),
                  child: Column(children: [
                    Expanded(
                        child: Stack(children: [
                      Positioned.fill(
                          child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(roomAsset(type),
                                  fit: BoxFit.cover, cacheWidth: 320))),
                      Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                  color: selected.contains(type)
                                      ? green
                                      : Colors.white.withValues(alpha: .9),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 1.5)),
                              child: Icon(
                                  selected.contains(type)
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  color: selected.contains(type)
                                      ? Colors.white
                                      : forest,
                                  size: 18)))
                    ])),
                    const SizedBox(height: 6),
                    Text(type,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: forest,
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5)),
                    Text(selected.contains(type) ? 'Included' : 'Tap to add',
                        style: TextStyle(
                            color: selected.contains(type) ? forest : muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700))
                  ]))
          ]);
}

/// The same normalized floor is used by build mode and exploration.
/// Sprite nodes are sorted together with the actor on every animation frame.
class RoomStage extends StatelessWidget {
  final String? pose;
  final String? focusMissionId;
  final GameState game;
  final Map<String, dynamic> room;
  final bool preview;
  final bool showAvatar;
  final Offset player;
  final ValueChanged<Offset> onWalk;
  final VoidCallback onDecorate;
  final ValueChanged<Map<String, dynamic>> onAppliance;
  final ValueChanged<Responsibility>? onResponsibility;
  const RoomStage(
      {super.key,
      required this.game,
      required this.room,
      required this.player,
      this.preview = false,
      this.showAvatar = true,
      required this.onWalk,
      required this.onDecorate,
      required this.onAppliance,
      this.pose,
      this.focusMissionId,
      this.onResponsibility});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(builder: (context, b) {
              final size = Size(b.maxWidth, b.maxHeight);
              final items =
                  game.placements.where((p) => p['room'] == room['id']);
              final appliances = game.appliances
                  .where((a) => a['room'] == room['id'])
                  .toList();
              final now = DateTime.now();
              final period = scenePeriod(now);
              final night = period == ScenePeriod.night;
              final reducedMotion = MediaQuery.disableAnimationsOf(context);
              final lightsOff = game.habits.definitions.any((r) =>
                  r.active &&
                  r.room == room['id'] &&
                  r.object == 'lamp' &&
                  game.habits.state(r, now) == 'confirmed');
              return InteractiveViewer(
                  minScale: 1,
                  maxScale: 2.5,
                  child: TweenAnimationBuilder<Offset>(
                    tween: Tween(end: player),
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 550),
                    curve: Curves.easeInOut,
                    builder: (context, actor, _) {
                      final nodes = <(double, Widget)>[];
                      for (final p in items) {
                        final point =
                            Offset(asDouble(p['x'], .5), asDouble(p['y'], .5));
                        final item = itemById(p['item'].toString());
                        final rect = furnitureRect(size, point, item.art);
                        nodes.add((
                          point.dx + point.dy,
                          Positioned.fromRect(
                            rect: rect,
                            child: Semantics(
                              button: true,
                              label: item.name,
                              child: GestureDetector(
                                onTap: onDecorate,
                                child: FloorFurniture(item.art,
                                    flipped: asInt(p['rotation']).isOdd),
                              ),
                            ),
                          )
                        ));
                      }
                      for (var i = 0; i < appliances.length; i++) {
                        final a = appliances[i],
                            point = Offset(
                                .12 + (i % 4) * .22, .12 + (i ~/ 4) * .18);
                        final at = floorPoint(size, point), due = game.isDue(a);
                        nodes.add((
                          point.dx + point.dy,
                          Positioned(
                              left: at.dx - 25,
                              top: at.dy - 48,
                              width: 50,
                              height: 52,
                              child: Semantics(
                                  button: true,
                                  label:
                                      '${a['name']}${due ? ', maintenance due' : ''}',
                                  child: GestureDetector(
                                      onTap: () => onAppliance(a),
                                      child: Stack(children: [
                                        Positioned.fill(
                                            child: Art(
                                                applianceArt[a['type']] ??
                                                    'login',
                                                fit: BoxFit.contain,
                                                radius: 9)),
                                        if (due)
                                          const Positioned(
                                              right: 0,
                                              top: 0,
                                              child: Icon(Icons.warning_rounded,
                                                  color: coral, size: 20))
                                      ]))))
                        ));
                      }
                      final responsibilities = game.habits.definitions
                          .where((r) => r.active && r.room == room['id'])
                          .toList();
                      for (var i = 0; i < responsibilities.length; i++) {
                        final r = responsibilities[i];
                        final position = responsibilityPosition(
                            r, i, responsibilities.length);
                        final point = Offset(position.x, position.y);
                        final at = floorPoint(size, point);
                        final scale = switch (r.object) {
                          'bed' || 'sofa' => .36,
                          'desk' || 'sink' || 'clothes' => .28,
                          'door' || 'window' || 'curtains' => .23,
                          _ => .18
                        };
                        // Keep busy rooms tappable without letting large sprites hide nearby tasks.
                        final crowdLimit = responsibilities.length <= 2
                            ? 0.38
                            : responsibilities.length <= 5
                                ? 0.24
                                : .17;
                        final side = math.max(48.0,
                            size.shortestSide * math.min(scale, crowdLimit));
                        nodes.add((
                          point.dx + point.dy,
                          Positioned(
                              left: (at.dx - side / 2)
                                  .clamp(0.0, math.max(0.0, size.width - side)),
                              top: at.dy - side * .81,
                              width: side,
                              height: side,
                              child: GestureDetector(
                                  onTap: () => onResponsibility?.call(r),
                                  child: Semantics(
                                      button: true,
                                      label: r.name,
                                      child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            HabitObjectSprite(
                                                r,
                                                game.habits
                                                    .state(r, DateTime.now())),
                                            if (r.id == focusMissionId)
                                              const IgnorePointer(
                                                  child: Align(
                                                      alignment:
                                                          Alignment.topRight,
                                                      child: GentleFloat(
                                                          distance: 3,
                                                          child: Icon(
                                                              Icons
                                                                  .stars_rounded,
                                                              size: 25,
                                                              color:
                                                                  goldDeep)))),
                                          ]))))
                        ));
                      }
                      final at = floorPoint(size, actor);
                      final walking = (player - actor).distance > .001;
                      final destination = floorPoint(size, player);
                      // Isometric left/right depends on both floor axes.
                      final faceLeft = destination.dx < at.dx;
                      if (showAvatar) {
                        nodes.add((
                          actor.dx + actor.dy,
                          Positioned(
                              left: at.dx - 26,
                              top: at.dy - 87,
                              child: Transform.flip(
                                  flipX: faceLeft,
                                  child: GentleFloat(
                                      distance:
                                          walking || pose != null ? 0 : 1.5,
                                      child: WorldAvatar(game,
                                          size: 52,
                                          pose: walking
                                              ? ((actor.dx * 16 + actor.dy * 16)
                                                      .floor()
                                                      .isEven
                                                  ? "step1"
                                                  : "step2")
                                              : pose))))
                        ));
                      }
                      nodes.sort((a, b) => a.$1.compareTo(b.$1));
                      return Stack(children: [
                        Positioned.fill(
                            child: RoomBackdrop(
                                type: room['type'].toString(),
                                wall: asInt(room['wall']),
                                floor: asInt(room['floor']))),
                        Positioned.fill(
                            child: RoomAtmosphere(
                                period: period,
                                garden: room['type'] == 'Garden',
                                rain: room['rain'] == true,
                                open: room['open'] == true,
                                fan: room['fan'] == true,
                                lamp: room['lamp'] == true,
                                lightsConfirmedOff: lightsOff,
                                animate: !preview && showAvatar)),
                        if (!preview && showAvatar && walking)
                          Positioned(
                              key: ValueKey(player),
                              left: destination.dx - 22,
                              top: destination.dy - 8,
                              width: 44,
                              height: 16,
                              child: const DestinationRipple()),
                        Positioned.fill(
                            child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapUp: (e) {
                                  final p =
                                      floorCoordinates(size, e.localPosition);
                                  if (p.dx >= 0 &&
                                      p.dx <= 1 &&
                                      p.dy >= 0 &&
                                      p.dy <= 1) {
                                    onWalk(p);
                                  }
                                })),
                        ...nodes.map((n) => n.$2),
                        if (!preview) ...[
                          Positioned(
                              left: 10,
                              top: 10,
                              child: Tag(
                                  room['rain'] == true
                                      ? 'Rain showers'
                                      : scenePeriodLabel(period),
                                  icon: night
                                      ? Icons.nightlight_round
                                      : Icons.wb_sunny_rounded,
                                  color: night ? purple : forest,
                                  solid: true)),
                          Positioned(
                              left: 16,
                              right: 16,
                              bottom: 10,
                              child: Center(
                                  child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: .9),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                              color: cardBorder, width: 1.4),
                                          boxShadow: [
                                            BoxShadow(
                                                color: forest.withValues(
                                                    alpha: .16),
                                                offset: const Offset(0, 2))
                                          ]),
                                      child: const Text(
                                          'Tap to walk · Pinch to zoom · Tap objects',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color: forest,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900))))),
                        ],
                      ]);
                    },
                  ));
            })),
      );
}

class HabitObjectSprite extends StatelessWidget {
  final Responsibility responsibility;
  final String state;
  const HabitObjectSprite(this.responsibility, this.state, {super.key});
  @override
  Widget build(BuildContext context) {
    final kind = responsibility.object;
    final confirmed = state == 'confirmed';
    final paused = state == 'na' || state == 'skipped';
    final reduced = MediaQuery.disableAnimationsOf(context);
    final motion = reduced ? Duration.zero : const Duration(milliseconds: 450);
    final art = switch (kind) {
      'bed' || 'pillows' => confirmed ? 'bed' : 'habit_bed_untidy',
      'sofa' || 'cushions' => 'sofa',
      'clothes' => 'wardrobe',
      'desk' ||
      'bin' ||
      'iron' ||
      'door' ||
      'lamp' ||
      'window' =>
        confirmed ? 'play_${kind}_done' : 'play_$kind',
      'curtains' => confirmed ? 'play_window' : 'play_window_done',
      'surface' || 'utensils' => 'desk',
      'plant' || 'garden' => 'plant',
      'books' || 'study' => 'shelf',
      'computer' => 'tv',
      'sink' => confirmed ? 'habit_sink_clean' : 'habit_sink',
      'washer' || 'fridge' || 'tv' => kind,
      _ => '',
    };
    return Tooltip(
        message: '${responsibility.name} · ${observationLabel(state)}',
        child: AnimatedContainer(
            duration: motion,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: (confirmed
                              ? green
                              : paused
                                  ? muted
                                  : gold)
                          .withValues(alpha: paused ? .08 : .25),
                      blurRadius: confirmed ? 15 : 5)
                ]),
            child: Stack(children: [
              Positioned.fill(
                  child: AnimatedOpacity(
                      duration: motion,
                      opacity: paused ? .48 : 1,
                      child: art.isEmpty
                          ? Icon(objectIcon(kind), size: 38, color: forest)
                          : AnimatedSwitcher(
                              duration: motion,
                              child: KeyedSubtree(
                                  key: ValueKey(art), child: sprite(art))))),
              if (!confirmed &&
                  !paused &&
                  (responsibility.due(DateTime.now()) ||
                      responsibility.recurrence == 'Optional'))
                const Positioned(
                    left: 0,
                    top: 4,
                    child: GentleFloat(
                        distance: 3,
                        child: Icon(Icons.arrow_circle_down_rounded,
                            color: gold, size: 21))),
              if (kind == 'plant' && confirmed)
                const Positioned(
                    bottom: 2,
                    right: 2,
                    child: GentleFloat(
                        distance: 4,
                        child: Icon(Icons.water_drop,
                            color: Colors.lightBlue, size: 20))),
              if (kind == 'plant' && confirmed)
                Positioned.fill(
                    child: IgnorePointer(
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(colors: [
                                  gold.withValues(alpha: .5),
                                  Colors.transparent
                                ]))))),
              AnimatedSwitcher(
                  duration: reduced
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  child: Align(
                      key: ValueKey(state),
                      alignment: Alignment.topRight,
                      child: Icon(
                          confirmed
                              ? Icons.auto_awesome
                              : state == 'na'
                                  ? Icons.remove_circle
                                  : state == 'skipped'
                                      ? Icons.pause_circle_outline_rounded
                                      : Icons.help,
                          size: 18,
                          color: confirmed
                              ? green
                              : paused
                                  ? muted
                                  : coral))),
            ])));
  }
}

class RoomBackdrop extends StatelessWidget {
  final int wall, floor;
  final String type;
  const RoomBackdrop(
      {required this.type, super.key, this.wall = 0, this.floor = 0});
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        Image.asset(roomAsset(type),
            fit: BoxFit.fill,
            cacheWidth: 960,
            errorBuilder: (_, __, ___) => CustomPaint(
                painter: WorldRoomPainter(wall: wall, floor: floor))),
        IgnorePointer(
            child: CustomPaint(painter: _MaterialOverlay(wall, floor))),
      ]);
}

class _MaterialOverlay extends CustomPainter {
  final int wall, floor;
  const _MaterialOverlay(this.wall, this.floor);
  @override
  void paint(Canvas c, Size s) {
    final a = floorPoint(s, const Offset(0, 1)),
        b = floorPoint(s, Offset.zero),
        e = floorPoint(s, const Offset(1, 0)),
        d = floorPoint(s, const Offset(1, 1));
    if (floor != 0) {
      face(c, [a, b, e, d],
          WorldRoomPainter.floors[floor % 4].withValues(alpha: .42));
    }
    if (wall != 0) {
      final color = WorldRoomPainter.walls[wall % 4].withValues(alpha: .24);
      face(
          c,
          [
            a,
            b,
            Offset(s.width * .5, s.height * .085),
            Offset(s.width * .06, s.height * .30)
          ],
          color);
      face(
          c,
          [
            b,
            e,
            Offset(s.width * .94, s.height * .30),
            Offset(s.width * .5, s.height * .085)
          ],
          color);
    }
  }

  @override
  bool shouldRepaint(_MaterialOverlay old) =>
      old.wall != wall || old.floor != floor;
}
