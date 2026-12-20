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
  const WorldAvatar(this.game, {this.size = 48, super.key});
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
                child: Image.asset(
                    game.avatarOutfit == 'Green'
                        ? 'assets/art/habit_avatar_green.png'
                        : 'assets/art/hero_avatar.png',
                    cacheWidth: 256,
                    fit: BoxFit.contain)),
          ])));
}

String roomProp(String type) => switch (type) {
      'Bedroom' => 'bed',
      'Living room' => 'sofa',
      'Kitchen' => 'desk',
      'Bathroom' => 'shelf',
      'Garden' => 'plant',
      'Utility room' => 'wardrobe',
      _ => 'desk'
    };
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
    'lamp' || 'plant' => .18,
    'beanbag' => .23,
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

class HouseWorld extends StatefulWidget {
  final GameController c;
  const HouseWorld(this.c, {super.key});
  @override
  State<HouseWorld> createState() => _HouseWorldState();
}

class _HouseWorldState extends State<HouseWorld> {
  bool entering = false;
  String? destination;
  Future<void> enter(String id) async {
    if (entering) return;
    setState(() {
      entering = true;
      destination = id;
    });
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => WorldRoomScreen(widget.c, id)));
    if (mounted) setState(() => entering = false);
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.c.game, rooms = g.rooms;
    if (rooms.isEmpty) {
      return const SizedBox(
          height: 200, child: Center(child: Text('Add a room to begin.')));
    }
    const cellW = 148.0, cellH = 86.0, stepX = 77.0, stepY = 46.0;
    final cols = rooms.length == 1 ? 1 : 2, rows = (rooms.length / cols).ceil();
    final width = cellW + (rows + cols - 2) * stepX + 24,
        height = cellH + (rows + cols - 2) * stepY + 88;
    Offset center(int i) => Offset(
        12 + cellW / 2 + (rows - 1 + i % cols - i ~/ cols) * stepX,
        48 + cellH / 2 + (i % cols + i ~/ cols) * stepY);
    final order = List<int>.generate(rooms.length, (i) => i)
      ..sort((a, b) => (a % cols + a ~/ cols).compareTo(b % cols + b ~/ cols));
    final sel = rooms.indexWhere((r) => r['id'] == destination);
    final player = center(sel < 0 ? 0 : sel);
    return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
            height: math.min(430.0, math.max(270.0, height * .95)),
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xffb6e8fb), Color(0xffdff0ad)])),
            child: Stack(children: [
              Positioned.fill(
                  child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 3,
                      child: FittedBox(
                          fit: BoxFit.contain,
                          child: SizedBox(
                              width: width,
                              height: height,
                              child: Stack(clipBehavior: Clip.none, children: [
                                for (final i in order)
                                  Positioned(
                                      left: center(i).dx - cellW / 2,
                                      top: center(i).dy - cellH / 2 - 30,
                                      width: cellW,
                                      height: cellH + 35,
                                      child: CustomPaint(
                                          painter: _MapTilePainter(
                                              roomColor(
                                                  rooms[i]['type'].toString()),
                                              g.health(rooms[i]['id']
                                                      .toString()) <
                                                  80))),
                                for (final i in order)
                                  Builder(builder: (context) {
                                    final r = rooms[i],
                                        id = r['id'].toString(),
                                        pt = center(i);
                                    final placed = g.placements
                                        .where((p) => p['room'] == id)
                                        .toList();
                                    final type = r['type'].toString();
                                    return Positioned(
                                        left: pt.dx - 64,
                                        top: pt.dy - 41,
                                        width: 128,
                                        height: 95,
                                        child: Semantics(
                                            button: true,
                                            label: 'Enter ${r['name']}',
                                            child: GestureDetector(
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                onTap: () => enter(id),
                                                child: Stack(
                                                    clipBehavior: Clip.none,
                                                    children: [
                                                      Positioned(
                                                          top: 0,
                                                          left: 35,
                                                          width: 58,
                                                          height: 55,
                                                          child: placed.isEmpty
                                                              ? Icon(
                                                                  roomIcon(
                                                                      type),
                                                                  size: 40,
                                                                  color: forest
                                                                      .withValues(
                                                                          alpha:
                                                                              .56))
                                                              : sprite(itemById(placed
                                                                      .first[
                                                                          'item']
                                                                      .toString())
                                                                  .art)),
                                                      if (g.appliances.any(
                                                          (a) =>
                                                              a['room'] == id))
                                                        const Positioned(
                                                            top: 0,
                                                            right: 2,
                                                            child: Icon(
                                                                Icons
                                                                    .electrical_services_rounded,
                                                                size: 16,
                                                                color: forest)),
                                                      Positioned(
                                                          bottom: 5,
                                                          left: 2,
                                                          right: 2,
                                                          child: Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          4,
                                                                      vertical:
                                                                          5),
                                                              decoration: BoxDecoration(
                                                                  color: const Color(
                                                                      0xfffffdf7),
                                                                  borderRadius: BorderRadius.circular(10),
                                                                  boxShadow: const [
                                                                    BoxShadow(
                                                                        color: Color(
                                                                            0x22446633),
                                                                        blurRadius:
                                                                            5,
                                                                        offset: Offset(
                                                                            0,
                                                                            2))
                                                                  ]),
                                                              child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .min,
                                                                  children: [
                                                                    Text(
                                                                        r['name']
                                                                            .toString(),
                                                                        maxLines:
                                                                            1,
                                                                        overflow:
                                                                            TextOverflow
                                                                                .ellipsis,
                                                                        style: const TextStyle(
                                                                            fontSize:
                                                                                12,
                                                                            fontWeight:
                                                                                FontWeight.w900,
                                                                            color: forest)),
                                                                    Text(
                                                                        '${g.health(id)}%  •  Enter ›',
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                10,
                                                                            fontWeight: FontWeight
                                                                                .w700,
                                                                            color: g.health(id) < 80
                                                                                ? coral
                                                                                : green))
                                                                  ])))
                                                    ]))));
                                  }),
                                AnimatedPositioned(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                    left: player.dx - 24,
                                    top: player.dy - 67,
                                    child: WorldAvatar(g, size: 48)),
                              ]))))),
              const Positioned(
                  left: 10,
                  top: 8,
                  child: Tag('Live home',
                      icon: Icons.home_rounded, color: forest)),
              Positioned(
                  bottom: 8,
                  left: 8,
                  right: 8,
                  child: Center(
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .93),
                              borderRadius: BorderRadius.circular(20)),
                          child: Text(
                              entering
                                  ? 'Entering room…'
                                  : 'Tap a room to enter',
                              style: const TextStyle(
                                  color: forest,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12)))))
            ])));
  }
}

class _MapTilePainter extends CustomPainter {
  final Color color;
  final bool overdue;
  const _MapTilePainter(this.color, this.overdue);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final a = Offset(0, h * .56),
        b = Offset(w * .5, h * .18),
        e = Offset(w, h * .56),
        d = Offset(w * .5, h * .94);
    final aa = a.translate(0, -h * .18),
        bb = b.translate(0, -h * .18),
        ee = e.translate(0, -h * .18);
    face(c, [a, d, d.translate(0, 7), a.translate(0, 7)], shade(color, .28));
    face(c, [d, e, e.translate(0, 7), d.translate(0, 7)], shade(color, .4));
    face(c, [a, b, e, d], color, edge: shade(color, .22));
    face(c, [a, b, bb, aa], Color.lerp(color, Colors.white, .55)!,
        edge: Colors.white);
    face(c, [b, e, ee, bb], shade(color, .12), edge: Colors.white);
    if (overdue) c.drawCircle(d.translate(0, -4), 5, Paint()..color = coral);
  }

  @override
  bool shouldRepaint(covariant _MapTilePainter old) =>
      old.color != color || old.overdue != overdue;
}

class WorldRoomScreen extends StatefulWidget {
  final GameController c;
  final String id;
  const WorldRoomScreen(this.c, this.id, {super.key});
  @override
  State<WorldRoomScreen> createState() => _WorldRoomScreenState();
}

class _WorldRoomScreenState extends State<WorldRoomScreen> {
  Offset player = const Offset(.75, .75);
  GameController get c => widget.c;
  void walk(Offset pos) {
    final target = Offset(
        pos.dx.clamp(.08, .92).toDouble(), pos.dy.clamp(.08, .92).toDouble());
    final objects = c.game.roomObstacles(widget.id);
    if (!clearWalk(player.dx, player.dy, target.dx, target.dy, objects)) {
      toast(context, 'Walk around the furniture.');
      return;
    }
    setState(() => player = target);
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
        final appliances =
            g.appliances.where((a) => a['room'] == widget.id).toList();
        return Scaffold(
            appBar: AppBar(title: Text(name), actions: [
              Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(
                      child: Tag('${g.coins}',
                          icon: Icons.stars_rounded, color: forest)))
            ]),
            body: SafeArea(
                child: ScreenBody([
              Row(children: [
                Expanded(
                    child: Text('Room care • ${g.health(widget.id)}%',
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: forest))),
                Tag('Lv ${g.level}', color: purple)
              ]),
              Progress(g.health(widget.id) / 100),
              RoomStage(
                  game: g,
                  room: r,
                  player: player,
                  onWalk: walk,
                  onDecorate: decorate,
                  onAppliance: openAppliance,
                  onResponsibility: (r) => objectDetails(context, c, r)),
              Row(children: [
                Expanded(
                    child: GameButton('Tidy room',
                        icon: Icons.cleaning_services_rounded,
                        color: gold,
                        onPressed: care)),
                const SizedBox(width: 9),
                Expanded(
                    child: GameButton('Decorate',
                        icon: Icons.chair_rounded, onPressed: decorate))
              ]),
              SectionTitle('Appliances',
                  action: 'Add',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ApplianceForm(c, roomId: widget.id)))),
              if (appliances.isEmpty)
                const Text('No real appliances registered in this room yet.',
                    style: TextStyle(color: muted)),
              for (final a in appliances)
                GameCard(
                    onTap: () => openAppliance(a),
                    child: Row(children: [
                      Art(applianceArt[a['type']] ?? 'login',
                          width: 56, height: 52, fit: BoxFit.contain),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(a['name'].toString(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800))),
                      Tag(g.isDue(a) ? 'Due' : 'Good',
                          color: g.isDue(a) ? coral : green),
                      const Icon(Icons.chevron_right)
                    ])),
              GameButton('Room details',
                  icon: Icons.info_outline,
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => RoomScreen(c, widget.id)))),
              GameButton('Rename room', icon: Icons.edit_rounded,
                  onPressed: () async {
                final field = TextEditingController(text: r['name'].toString());
                final value = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                            title: const Text('Room name'),
                            content: TextField(
                                controller: field,
                                maxLength: 35,
                                autofocus: true),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Cancel')),
                              FilledButton(
                                  onPressed: () =>
                                      Navigator.pop(ctx, field.text.trim()),
                                  child: const Text('Save'))
                            ]));
                if (value != null && value.isNotEmpty) {
                  try {
                    await c
                        .change((g) => g.roomById(widget.id)!['name'] = value);
                  } catch (e) {
                    if (context.mounted) toast(context, errorText(e));
                  }
                }
              }),
              GameButton('Move room earlier in house', icon: Icons.swap_horiz,
                  onPressed: () async {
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
              }),
              GameButton('Return to home',
                  icon: Icons.home_rounded,
                  color: purple,
                  onPressed: () => Navigator.of(context).pop()),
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
                  padding: const EdgeInsets.all(9),
                  onTap: () => onToggle(type),
                  child: Column(children: [
                    Expanded(
                        child: Stack(children: [
                      Positioned.fill(
                          child: CustomPaint(
                              painter: WorldRoomPainter(
                                  wall: (roomIcons[type] ?? 0) % 4, floor: 1))),
                      Align(
                          alignment: const Alignment(0, .2),
                          child: sprite(roomProp(type), width: 72, height: 72)),
                      Positioned(
                          right: 0,
                          top: 0,
                          child: Icon(
                              selected.contains(type)
                                  ? Icons.check_circle
                                  : Icons.add_circle_outline,
                              color: green,
                              size: 25))
                    ])),
                    const SizedBox(height: 5),
                    Text(type,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: forest, fontWeight: FontWeight.w900)),
                    Text(selected.contains(type) ? 'Included' : 'Tap to add',
                        style: const TextStyle(color: muted, fontSize: 11))
                  ]))
          ]);
}

/// The same normalized floor is used by build mode and exploration.
/// Sprite nodes are sorted together with the actor on every animation frame.
class RoomStage extends StatelessWidget {
  final GameState game;
  final Map<String, dynamic> room;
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
      required this.onWalk,
      required this.onDecorate,
      required this.onAppliance,
      this.onResponsibility});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
            aspectRatio: .92,
            child: LayoutBuilder(builder: (context, b) {
              final size = Size(b.maxWidth, b.maxHeight);
              final items =
                  game.placements.where((p) => p['room'] == room['id']);
              final appliances = game.appliances
                  .where((a) => a['room'] == room['id'])
                  .toList();
              final night =
                  DateTime.now().hour < 6 || DateTime.now().hour >= 19;
              final lightsOff = game.habits.definitions.any((r) =>
                  r.active &&
                  r.room == room['id'] &&
                  r.object == 'lamp' &&
                  game.habits.state(r, DateTime.now()) == 'confirmed');
              return InteractiveViewer(
                  minScale: 1,
                  maxScale: 2.5,
                  child: TweenAnimationBuilder<Offset>(
                    tween: Tween(end: player),
                    duration: const Duration(milliseconds: 550),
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
                        nodes.add((
                          point.dx + point.dy,
                          Positioned(
                              left: at.dx - 27,
                              top: at.dy - 48,
                              width: 54,
                              height: 55,
                              child: GestureDetector(
                                  onTap: () => onResponsibility?.call(r),
                                  child: Semantics(
                                      button: true,
                                      label: r.name,
                                      child: HabitObjectSprite(
                                          r,
                                          game.habits
                                              .state(r, DateTime.now())))))
                        ));
                      }
                      final at = floorPoint(size, actor);
                      nodes.add((
                        actor.dx + actor.dy,
                        Positioned(
                            left: at.dx - 26,
                            top: at.dy - 87,
                            child: Transform.flip(
                                flipX: player.dx < actor.dx,
                                child: WorldAvatar(game, size: 52)))
                      ));
                      nodes.sort((a, b) => a.$1.compareTo(b.$1));
                      return Stack(children: [
                        Positioned.fill(
                            child: RoomBackdrop(
                                wall: asInt(room['wall']),
                                floor: asInt(room['floor']))),
                        Positioned.fill(
                            child: IgnorePointer(
                                child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 600),
                                    color: night || lightsOff
                                        ? const Color(0x30312866)
                                        : Colors.transparent))),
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
                        Positioned(
                            left: 10,
                            top: 10,
                            child: Tag(
                                night ? 'Evening at home' : 'Explore your room',
                                icon: night
                                    ? Icons.nightlight_round
                                    : Icons.wb_sunny_rounded,
                                color: forest)),
                        const Positioned(
                            left: 10,
                            right: 10,
                            bottom: 12,
                            child: Text(
                                'Tap to walk   Pinch to zoom   Tap objects',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: forest,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800))),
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
    final art = switch (kind) {
      'bed' || 'pillows' => confirmed ? 'bed' : 'habit_bed_untidy',
      'sofa' || 'cushions' => 'sofa',
      'clothes' => 'wardrobe',
      'desk' || 'surface' || 'utensils' => 'desk',
      'plant' || 'garden' => 'plant',
      'books' || 'study' => 'shelf',
      'computer' => 'tv',
      'sink' => confirmed ? 'habit_sink_clean' : 'habit_sink',
      'washer' || 'fridge' || 'tv' || 'lamp' => kind,
      _ => '',
    };
    return Tooltip(
        message: '${responsibility.name} · $state',
        child: AnimatedContainer(
            duration: const Duration(milliseconds: 450),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: (confirmed ? green : gold).withValues(alpha: .25),
                      blurRadius: confirmed ? 15 : 5)
                ]),
            child: Stack(children: [
              Positioned.fill(
                  child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 450),
                      opacity: state == 'na' ? .35 : 1,
                      child: art.isEmpty
                          ? Icon(objectIcon(kind), size: 38, color: forest)
                          : AnimatedSwitcher(
                              duration: const Duration(milliseconds: 450),
                              child: KeyedSubtree(
                                  key: ValueKey(art), child: sprite(art))))),
              if (!confirmed && !responsibility.safety && state != 'na')
                const Positioned(
                    left: 5,
                    bottom: 2,
                    child: Icon(Icons.scatter_plot,
                        color: Color(0xff936947), size: 22)),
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
                  duration: const Duration(milliseconds: 350),
                  child: Align(
                      key: ValueKey(state),
                      alignment: Alignment.topRight,
                      child: Icon(
                          confirmed
                              ? Icons.auto_awesome
                              : state == 'na'
                                  ? Icons.remove_circle
                                  : Icons.help,
                          size: 18,
                          color: confirmed ? green : coral))),
            ])));
  }
}

class RoomBackdrop extends StatelessWidget {
  final int wall, floor;
  const RoomBackdrop({super.key, this.wall = 0, this.floor = 0});
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        Image.asset('assets/art/room_environment.png',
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
      final color = WorldRoomPainter.walls[wall % 4].withValues(alpha: .4);
      face(
          c,
          [
            a,
            b,
            Offset(s.width * .5, s.height * .20),
            Offset(s.width * .06, s.height * .38)
          ],
          color);
      face(
          c,
          [
            b,
            e,
            Offset(s.width * .94, s.height * .38),
            Offset(s.width * .5, s.height * .20)
          ],
          color);
    }
  }

  @override
  bool shouldRepaint(_MaterialOverlay old) =>
      old.wall != wall || old.floor != floor;
}
