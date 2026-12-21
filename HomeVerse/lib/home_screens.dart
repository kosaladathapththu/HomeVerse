import 'package:flutter/material.dart';
import 'game.dart';
import 'world.dart';
import 'room_match.dart';
import 'collection_screen.dart';
import 'habit_screens.dart';
import 'services.dart';
import 'theme.dart';
import 'main.dart' show openPage;
import 'appliance_screens.dart';
import 'player_screens.dart';

class HomeScreen extends StatelessWidget {
  final GameController c;
  final ValueChanged<int> onTab;
  const HomeScreen(this.c, {required this.onTab, super.key});
  @override
  Widget build(BuildContext context) {
    final g = c.game;
    final now = DateTime.now();
    final tasks = g.habits.scheduled(g, now);
    final done = tasks.where((r) => g.habits.done(r, now)).length;
    return ScreenBody([
      GameCard(
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff126a5e), Color(0xff063e39)]),
          borderColor: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
          child: Column(children: [
            Row(children: [
              CircleAvatar(
                  radius: 26,
                  backgroundColor: sunCard,
                  child: ClipOval(
                      child: Image.asset('assets/art/hero_avatar.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          cacheWidth: 160))),
              const SizedBox(width: 11),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(g.homeName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.6)),
                    const SizedBox(height: 2),
                    Text('Level ${g.level}  •  ${g.levelXp}/100 XP',
                        style: const TextStyle(
                            color: sunCard,
                            fontWeight: FontWeight.w800,
                            fontSize: 12))
                  ])),
              const SizedBox(width: 6),
              GameButton('Add room',
                  icon: Icons.add_rounded,
                  compact: true,
                  color: gold,
                  onPressed: () => addRoomDialog(context, c)),
            ]),
            const SizedBox(height: 11),
            Progress(g.levelXp / 100, color: gold, height: 10),
          ])),
      MatchBanner(c),
      HouseWorld(c),
      if (g.habits.collectibles.isNotEmpty) ...[
        SectionTitle('My collectibles',
            action: 'Album', onTap: () => openPage(context, HabitRewards(c))),
        SizedBox(
            height: 185 *
                MediaQuery.textScalerOf(context).scale(14).clamp(14, 28) /
                14,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final t in Treasure.values)
                if (g.habits.collectibles.contains(t.title))
                  Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: SizedBox(width: 155, child: CollectionTile(c, t))),
            ])),
      ],
      Stats([
        ('${g.rooms.length}', 'Rooms', Icons.meeting_room_rounded, green),
        ('$done/${tasks.length}', 'Habits', Icons.task_alt_rounded, purple),
        ('${g.dueCount}', 'Service due', Icons.build_circle_rounded, coral)
      ]),
      GameButton('Choose your real-life responsibilities',
          icon: Icons.tune_rounded,
          color: purple,
          onPressed: () => openPage(context, ResponsibilitySetup(c))),
      const SectionTitle('Quick activities'),
      Row(children: [
        Expanded(
            child: QuickTile('Daily missions', Icons.task_alt_rounded,
                const Color(0xffffe2b8), () => onTab(1),
                badgeColor: gold, subtitle: 'Earn XP & coins')),
        const SizedBox(width: 10),
        Expanded(
            child: QuickTile('Decorate home', Icons.chair_rounded, lavenderCard,
                () => onTab(2),
                badgeColor: purple,
                iconColor: Colors.white,
                subtitle: 'Style your rooms'))
      ]),
      Row(children: [
        Expanded(
            child: QuickTile('My appliances',
                Icons.local_laundry_service_rounded, skyCard, () => onTab(3),
                badgeColor: const Color(0xff2e9bd6),
                iconColor: Colors.white,
                subtitle: 'Track service dates')),
        const SizedBox(width: 10),
        Expanded(
            child: QuickTile('Energy tracker', Icons.bolt_rounded, mintCard,
                () => openPage(context, EnergyScreen(c)),
                badgeColor: green,
                iconColor: Colors.white,
                subtitle: 'Log daily kWh'))
      ]),
      GameCard(
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xfffff5d6), Color(0xffffe2b3)]),
          borderColor: Colors.white,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const IconMedallion(Icons.local_fire_department_rounded,
                  color: coral, iconColor: Colors.white, size: 46),
              const SizedBox(width: 11),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                        '${g.habits.history.length} real-life activities completed',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                        tasks.isNotEmpty && done == tasks.length
                            ? 'Your daily reward chest is ready in Missions!'
                            : 'Confirm real-life tasks to unlock your daily chest.',
                        style: const TextStyle(
                            color: forest,
                            fontSize: 12,
                            fontWeight: FontWeight.w600))
                  ]))
            ]),
            const SizedBox(height: 11),
            Progress(tasks.isEmpty ? 0 : done / tasks.length,
                color: gold, height: 14),
            const SizedBox(height: 11),
            SizedBox(
                width: double.infinity,
                child: GameButton('View daily missions',
                    icon: Icons.rocket_launch_rounded,
                    color: gold,
                    onPressed: () => onTab(1),
                    compact: true))
          ]))
    ]);
  }
}

class QuickTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final Color badgeColor;
  final Color iconColor;
  final VoidCallback tap;
  const QuickTile(this.title, this.icon, this.color, this.tap,
      {this.subtitle,
      this.badgeColor = gold,
      this.iconColor = forestDeep,
      super.key});
  @override
  Widget build(BuildContext context) => GameCard(
      color: color,
      borderColor: Colors.white.withValues(alpha: .9),
      padding: const EdgeInsets.all(13),
      lip: 4,
      onTap: tap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconMedallion(icon,
              color: badgeColor, iconColor: iconColor, size: 42),
          const Spacer(),
          Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .72),
                  shape: BoxShape.circle),
              child: const Icon(Icons.arrow_forward_rounded,
                  color: forest, size: 16))
        ]),
        const SizedBox(height: 10),
        Text(title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: ink, fontWeight: FontWeight.w900, fontSize: 15)),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: forest, fontSize: 11.5, fontWeight: FontWeight.w700))
        ]
      ]));
}

class RoomsScreen extends StatelessWidget {
  final GameController c;
  final VoidCallback? onBuild;
  const RoomsScreen(this.c, {this.onBuild, super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) => ScreenBody([
                PageTitle('My rooms', 'Manage your real home, room by room',
                    icon: Icons.meeting_room_rounded),
                const Art('homeverse_hero_house',
                    ext: 'png',
                    height: 195,
                    width: double.infinity,
                    radius: 24,
                    framed: true),
                for (final r in c.game.rooms)
                  GameCard(
                      onTap: () => openPage(
                          context, WorldRoomScreen(c, r['id'].toString())),
                      color: roomColor(r['type'].toString()),
                      child: Row(children: [
                        CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.white,
                            child: Icon(roomIcon(r['type'].toString()),
                                color: forest, size: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(r['name'].toString(),
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 6),
                              Progress(c.game.health(r['id'].toString()) / 100),
                              const SizedBox(height: 4),
                              Text(
                                  '${c.game.health(r['id'].toString())}% care score',
                                  style: const TextStyle(
                                      color: muted, fontSize: 12))
                            ])),
                        const SizedBox(width: 10),
                        const Icon(Icons.chevron_right, color: forest)
                      ])),
                GameButton('Add a room',
                    icon: Icons.add_rounded,
                    onPressed: () => addRoomDialog(context, c),
                    color: gold)
              ])));
}

Future<void> addRoomDialog(BuildContext context, GameController c) async {
  final field = TextEditingController();
  String type = 'Bedroom';
  final result = await showDialog<(String, String)>(
      context: context,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
                  title: const Text('Add room'),
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    DropdownButtonFormField<String>(
                        initialValue: type,
                        decoration:
                            const InputDecoration(labelText: 'Room type'),
                        items: roomTypes
                            .map((t) =>
                                DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) => setState(() => type = v!)),
                    const SizedBox(height: 12),
                    TextField(
                        controller: field,
                        decoration: const InputDecoration(
                            labelText: 'Room name (optional)'),
                        maxLength: 35)
                  ]),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, (
                              field.text.trim().isEmpty
                                  ? type
                                  : field.text.trim(),
                              type
                            )),
                        child: const Text('Add'))
                  ])));
  field.dispose();
  if (result != null) {
    try {
      await c.change((g) => g.addRoom(result.$1, result.$2));
    } catch (e) {
      if (!context.mounted) return;
      toast(context, errorText(e));
    }
  }
}

class RoomScreen extends StatelessWidget {
  final GameController c;
  final String roomId;
  final VoidCallback? onBuild;
  const RoomScreen(this.c, this.roomId, {this.onBuild, super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final g = c.game;
            final room = g.roomById(roomId);
            if (room == null) {
              return const Center(child: Text('Room not found'));
            }
            final appliances =
                g.appliances.where((a) => a['room'] == roomId).toList();
            return ScreenBody([
              PageTitle(room['name'].toString(), 'Your personal space',
                  icon: roomIcon(room['type'].toString())),
              RoomCanvas(c, roomId, editable: false),
              Stats([
                (
                  '${g.health(roomId)}%',
                  'Care score',
                  Icons.favorite_rounded,
                  green
                ),
                (
                  '${appliances.length}',
                  'Appliances',
                  Icons.devices_rounded,
                  purple
                ),
                (
                  '${g.placements.where((p) => p['room'] == roomId).length}',
                  'Furniture',
                  Icons.chair_rounded,
                  coral
                )
              ]),
              GameButton('Decorate this room',
                  icon: Icons.brush_rounded, color: gold, onPressed: () async {
                await c.change((g) => g.selectedRoom = roomId);
                if (context.mounted) {
                  openPage(
                      context,
                      Scaffold(
                          appBar: AppBar(title: const Logo(size: 25)),
                          body: BuilderScreen(c)));
                }
              }),
              GameCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const SectionTitle('Room care'),
                    Text('Last cared for: ${room['lastCare']}',
                        style: const TextStyle(color: muted)),
                    const SizedBox(height: 8),
                    GameButton('Mark room tidy',
                        icon: Icons.cleaning_services_rounded,
                        onPressed: () async {
                      try {
                        await c.change((g) {
                          g.roomById(roomId)!['lastCare'] = dayKey();
                          if (!g.isDone('clean')) {
                            g.completeMission('clean', roomId: roomId);
                          }
                        }, reward: true);
                        if (!context.mounted) return;
                        toast(context, 'Room care updated');
                      } catch (e) {
                        if (!context.mounted) return;
                        toast(context, errorText(e));
                      }
                    })
                  ])),
              SectionTitle('Room appliances',
                  action: 'Add',
                  onTap: () =>
                      openPage(context, ApplianceForm(c, roomId: roomId))),
              if (appliances.isEmpty)
                const EmptyState('No appliances yet',
                    'Add real appliances to track maintenance.',
                    icon: Icons.devices_other_rounded),
              for (final a in appliances) ApplianceTile(c, a)
            ]);
          }));
}

class MissionsScreen extends StatelessWidget {
  final GameController c;
  const MissionsScreen(this.c, {super.key});
  static const icons = [
    Icons.cleaning_services_rounded,
    Icons.local_florist_rounded,
    Icons.inventory_rounded,
    Icons.build_rounded,
    Icons.bolt_rounded
  ];
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final g = c.game;
        return ScreenBody([
          PageTitle('Daily missions', 'Small tasks. Big rewards.',
              icon: Icons.task_alt_rounded),
          GameCard(
              color: const Color(0xffd7f0cb),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text('Today’s progress',
                              style: Theme.of(context).textTheme.titleLarge)),
                      Tag('${g.todayDone}/5', icon: Icons.star_rounded)
                    ]),
                    const SizedBox(height: 10),
                    Progress(g.todayDone / 5),
                    const SizedBox(height: 8),
                    Text(
                        g.todayDone == 5
                            ? 'All daily tasks done! Daily bonus collected.'
                            : '${5 - g.todayDone} tasks left. Complete all five for a daily bonus!',
                        style: const TextStyle(
                            color: forest, fontWeight: FontWeight.w700))
                  ])),
          Stats([
            (
              '${g.streak}',
              'Day streak',
              Icons.local_fire_department_rounded,
              coral
            ),
            (
              '${g.missionsDone}',
              'Completed',
              Icons.check_circle_rounded,
              green
            ),
            ('${g.xp}', 'Total XP', Icons.auto_awesome_rounded, purple)
          ]),
          for (final m in dailyMissions)
            GameCard(
                color: g.isDone(m.id)
                    ? const Color(0xffe0f3e5)
                    : const Color(0xfffffdf7),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                              color: roomColors[m.icon],
                              borderRadius: BorderRadius.circular(16)),
                          child: Icon(
                              g.isDone(m.id)
                                  ? Icons.check_circle_rounded
                                  : icons[m.icon],
                              color: forest,
                              size: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(m.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                        decoration: g.isDone(m.id)
                                            ? TextDecoration.lineThrough
                                            : null)),
                            const SizedBox(height: 6),
                            Tag(g.isDone(m.id) ? 'DONE TODAY' : 'TO DO',
                                icon: g.isDone(m.id)
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked,
                                color: g.isDone(m.id) ? forest : purple),
                            Text(m.detail,
                                style: const TextStyle(
                                    color: muted, fontSize: 12)),
                            const SizedBox(height: 7),
                            if (g.isDone(m.id))
                              const Text(
                                  'Rewards collected • Available again tomorrow',
                                  style: TextStyle(
                                      color: forest,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            if (!g.isDone(m.id))
                              Wrap(spacing: 6, children: [
                                Tag('+${m.xp} XP', color: purple),
                                Tag('+${m.coins} coins', color: forest)
                              ]),
                            const SizedBox(height: 10),
                            if (!g.isDone(m.id))
                              GameButton('Mark as done',
                                  compact: true,
                                  icon: g.isDone(m.id)
                                      ? Icons.check_circle
                                      : Icons.check_rounded,
                                  onPressed: g.isDone(m.id)
                                      ? null
                                      : () async {
                                          final confirmed = await showDialog<
                                                  bool>(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                      title: Text(
                                                          'Complete: ${m.name}?'),
                                                      content: const Text(
                                                          'Confirm only after completing this task in your real home. Your reward can be collected once today.'),
                                                      actions: [
                                                        TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                    ctx, false),
                                                            child: const Text(
                                                                'Not yet')),
                                                        FilledButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                    ctx, true),
                                                            child: const Text(
                                                                'Yes, done'))
                                                      ]));
                                          if (confirmed != true ||
                                              !context.mounted) {
                                            return;
                                          }
                                          if (m.id == 'energy' &&
                                              !g.energy.any((e) =>
                                                  e['date'] == dayKey())) {
                                            openPage(context, EnergyScreen(c));
                                            toast(context,
                                                'Log today’s reading first.');
                                            return;
                                          }
                                          String room = g.activeRoom;
                                          if (['clean', 'plants', 'organize']
                                              .contains(m.id)) {
                                            final selected =
                                                await chooseRoom(context, g);
                                            if (selected == null) return;
                                            room = selected;
                                          }
                                          try {
                                            await c.change(
                                                (g) => g.completeMission(m.id,
                                                    roomId: room),
                                                reward: true);
                                            if (!context.mounted) return;
                                            toast(context,
                                                'Mission complete! +${m.xp} XP');
                                          } catch (e) {
                                            if (!context.mounted) return;
                                            toast(context, errorText(e));
                                          }
                                        })
                          ]))
                    ])),
          const GameCard(
              color: Color(0xffffe8bd),
              child: Text(
                  'Missions are self-reported. Only mark a task done after completing it safely in real life.',
                  style: TextStyle(color: forest, fontWeight: FontWeight.w700)))
        ]);
      });
}

Future<String?> chooseRoom(BuildContext context, GameState g) =>
    showDialog<String>(
        context: context,
        builder: (ctx) =>
            SimpleDialog(title: const Text('Which room?'), children: [
              for (final r in g.rooms)
                SimpleDialogOption(
                    onPressed: () => Navigator.pop(ctx, r['id'].toString()),
                    child: Row(children: [
                      Icon(roomIcon(r['type'].toString()), color: green),
                      const SizedBox(width: 12),
                      Text(r['name'].toString())
                    ]))
            ]));

// Interactive room model: normalized floor coordinates remain independent of screen size.
class RoomCanvas extends StatefulWidget {
  final GameController c;
  final String roomId;
  final bool editable;
  final String? selected;
  final ValueChanged<String>? onSelect;
  final ValueChanged<(double, double)>? onPlace;
  const RoomCanvas(this.c, this.roomId,
      {this.editable = true,
      this.selected,
      this.onSelect,
      this.onPlace,
      super.key});
  @override
  State<RoomCanvas> createState() => _RoomCanvasState();
}

class _RoomCanvasState extends State<RoomCanvas> {
  String? dragId;
  double? dragX, dragY;
  @override
  Widget build(BuildContext context) {
    final g = widget.c.game;
    final r = g.roomById(widget.roomId);
    final items = g.placements.where((p) => p['room'] == widget.roomId).toList()
      ..sort((a, b) => (asDouble(a['x']) + asDouble(a['y']))
          .compareTo(asDouble(b['x']) + asDouble(b['y'])));
    return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(builder: (context, b) {
              final w = b.maxWidth, h = b.maxHeight;
              (double, double) normalized(Offset p) {
                final xy = floorCoordinates(Size(w, h), p);
                return (
                  xy.dx.clamp(.05, .95).toDouble(),
                  xy.dy.clamp(.05, .95).toDouble()
                );
              }

              return Stack(children: [
                Positioned.fill(
                    child: RoomBackdrop(
                        type: r?['type']?.toString() ?? '',
                        wall: asInt(r?['wall']),
                        floor: asInt(r?['floor']))),
                Positioned(
                    left: 10,
                    top: 10,
                    child: Tag(r?['name']?.toString() ?? 'Room',
                        icon: Icons.home_rounded)),
                if (widget.editable)
                  Positioned.fill(
                      child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTapUp: (e) {
                            final xy =
                                floorCoordinates(Size(w, h), e.localPosition);
                            if (xy.dx >= 0 &&
                                xy.dx <= 1 &&
                                xy.dy >= 0 &&
                                xy.dy <= 1) {
                              final p = normalized(e.localPosition);
                              widget.onPlace?.call(p);
                            }
                          })),
                for (final p in items) ...[
                  Builder(builder: (context) {
                    final id = p['id'].toString(),
                        item = itemById(p['item'].toString());
                    final x = dragId == id ? dragX! : asDouble(p['x'], .5),
                        y = dragId == id ? dragY! : asDouble(p['y'], .5);
                    return Positioned.fromRect(
                        rect: furnitureRect(Size(w, h), Offset(x, y), item.art),
                        child: GestureDetector(
                            onTap: widget.editable
                                ? () => widget.onSelect?.call(id)
                                : null,
                            onPanStart: widget.editable
                                ? (d) {
                                    widget.onSelect?.call(id);
                                    setState(() {
                                      dragId = id;
                                      dragX = x;
                                      dragY = y;
                                    });
                                  }
                                : null,
                            onPanUpdate: widget.editable
                                ? (d) => setState(() {
                                      dragX = ((dragX ?? x) +
                                              (d.delta.dy / (h * .20) +
                                                      d.delta.dx / (w * .44)) /
                                                  2)
                                          .clamp(.05, .95)
                                          .toDouble();
                                      dragY = ((dragY ?? y) +
                                              (d.delta.dy / (h * .20) -
                                                      d.delta.dx / (w * .44)) /
                                                  2)
                                          .clamp(.05, .95)
                                          .toDouble();
                                    })
                                : null,
                            onPanEnd: widget.editable
                                ? (d) async {
                                    final nx = dragX ?? x, ny = dragY ?? y;
                                    setState(() {
                                      dragId = null;
                                      dragX = null;
                                      dragY = null;
                                    });
                                    try {
                                      await widget.c
                                          .change((g) => g.move(id, nx, ny));
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      toast(context, errorText(e));
                                    }
                                  }
                                : null,
                            child: FloorFurniture(item.art,
                                selected: widget.selected == id,
                                flipped: asInt(p['rotation']).isOdd)));
                  })
                ],
                if (items.isEmpty)
                  Positioned(
                      bottom: 16,
                      left: 12,
                      right: 12,
                      child: const Text(
                          'Choose furniture to make this room yours.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: forest, fontWeight: FontWeight.w700)))
              ]);
            })));
  }
}

class RoomPainter extends WorldRoomPainter {
  const RoomPainter({required super.wall, required super.floor});
  static const walls = WorldRoomPainter.walls;
  static const floors = WorldRoomPainter.floors;
}

class BuilderScreen extends StatefulWidget {
  final GameController c;
  const BuilderScreen(this.c, {super.key});
  @override
  State<BuilderScreen> createState() => _BuilderScreenState();
}

class _BuilderScreenState extends State<BuilderScreen> {
  final _canvasKey = GlobalKey();
  String? selected, placing;
  String category = 'All';
  GameController get c => widget.c;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final g = c.game, room = g.activeRoom;
        if (room.isEmpty) {
          return const Center(child: Text('Create a room first'));
        }
        final r = g.roomById(room)!;
        final owned = furniture
            .where((i) =>
                (g.owned[i.id] ?? 0) > 0 &&
                (category == 'All' || i.category == category))
            .toList();
        final current = g.placements
            .where((p) => p['id'] == selected && p['room'] == room)
            .toList();
        return ScreenBody([
          PageTitle('Build & decorate', 'Make your virtual home your own',
              icon: Icons.construction_rounded),
          GameCard(
              child: DropdownButtonFormField<String>(
                  initialValue: room,
                  decoration: const InputDecoration(labelText: 'Current room'),
                  items: g.rooms
                      .map((r) => DropdownMenuItem(
                          value: r['id'].toString(),
                          child: Text(r['name'].toString(),
                              overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) async {
                    setState(() {
                      selected = null;
                      placing = null;
                    });
                    await c.change((g) => g.selectedRoom = v!);
                  })),
          RoomCanvas(c, room,
              key: _canvasKey,
              selected: selected,
              onSelect: (id) => setState(() => selected = id),
              onPlace: (xy) async {
                final item = placing;
                if (item == null) return;
                try {
                  bool success = false;
                  await c.change((g) {
                    success = g.place(item, room, xy.$1, xy.$2);
                  });
                  if (success) {
                    setState(() => placing = null);
                    if (!context.mounted) return;
                    toast(context, 'Furniture placed!');
                  } else {
                    if (!context.mounted) return;
                    toast(context, 'No unplaced item available');
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  toast(context, errorText(e));
                }
              }),
          if (placing != null)
            GameCard(
                color: sunCard,
                borderColor: gold,
                child: Row(children: [
                  const IconMedallion(Icons.touch_app_rounded,
                      color: gold, iconColor: forestDeep, size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          'Tap the floor to place ${itemById(placing!).name}.',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, color: ink))),
                  IconButton(
                      onPressed: () => setState(() => placing = null),
                      icon: const Icon(Icons.close_rounded, color: forest))
                ])),
          if (current.isNotEmpty)
            GameCard(
                color: mintCard,
                borderColor: green,
                child: Row(children: [
                  const IconMedallion(Icons.chair_rounded,
                      color: green, iconColor: Colors.white, size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          itemById(current.first['item'].toString()).name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, color: ink))),
                  IconButton(
                      tooltip: 'Mirror furniture',
                      onPressed: () => c.change((g) => g.rotate(selected!)),
                      icon: const Icon(Icons.flip_rounded, color: green)),
                  IconButton(
                      tooltip: 'Return to inventory',
                      onPressed: () async {
                        await c.change((g) => g.removePlacement(selected!));
                        setState(() => selected = null);
                      },
                      icon:
                          const Icon(Icons.inventory_2_rounded, color: forest))
                ])),
          GameCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SectionTitle('Room style'),
                const Text('Wall color',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(spacing: 10, children: [
                  for (int i = 0; i < RoomPainter.walls.length; i++)
                    ColorDot(RoomPainter.walls[i], asInt(r['wall']) == i,
                        () => c.change((g) => g.roomById(room)!['wall'] = i))
                ]),
                const SizedBox(height: 10),
                const Text('Floor style',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(spacing: 10, children: [
                  for (int i = 0; i < RoomPainter.floors.length; i++)
                    ColorDot(RoomPainter.floors[i], asInt(r['floor']) == i,
                        () => c.change((g) => g.roomById(room)!['floor'] = i))
                ])
              ])),
          SectionTitle('Your furniture',
              action: 'Shop', onTap: () => openPage(context, FurnitureShop(c))),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final cat in furnitureCategories)
              ChoiceChip(
                  label: Text(cat),
                  selected: category == cat,
                  selectedColor: forest,
                  backgroundColor: Colors.white,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  showCheckmark: false,
                  labelStyle: TextStyle(
                      color: category == cat ? Colors.white : forest,
                      fontWeight: FontWeight.w700),
                  onSelected: (_) => setState(() => category = cat))
          ]),
          if (owned.isEmpty)
            const EmptyState(
                'Nothing here yet', 'Visit the furniture shop to add items.',
                icon: Icons.chair_rounded)
          else
            LayoutBuilder(builder: (listContext, bounds) {
              final columns = bounds.maxWidth < 300 ||
                      MediaQuery.textScalerOf(context).scale(14) > 19
                  ? 1
                  : 2;
              return Wrap(spacing: 12, runSpacing: 12, children: [
                for (final item in owned)
                  SizedBox(
                      width: (bounds.maxWidth - 12 * (columns - 1)) / columns,
                      child: _FurnitureTile(item, g.available(item.id),
                          g.owned[item.id]!, placing == item.id, () async {
                        setState(() {
                          placing = item.id;
                          selected = null;
                        });
                        final duration = MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 350);
                        // The lazy list may have disposed the room while browsing.
                        if (_canvasKey.currentContext == null) {
                          final position = Scrollable.of(listContext).position;
                          if (duration == Duration.zero) {
                            position.jumpTo(0);
                            await WidgetsBinding.instance.endOfFrame;
                          } else {
                            await position.animateTo(0,
                                duration: duration, curve: Curves.easeOut);
                          }
                        }
                        final canvas = _canvasKey.currentContext;
                        if (canvas != null &&
                            canvas.mounted &&
                            placing == item.id) {
                          await Scrollable.ensureVisible(canvas,
                              alignment: .2,
                              duration: duration,
                              curve: Curves.easeOut);
                        }
                      }))
              ]);
            }),
          const Text(
              'Tap furniture to select it. Drag to move it. All changes save automatically.',
              style: TextStyle(color: muted, fontSize: 12),
              textAlign: TextAlign.center)
        ]);
      });
}

class _FurnitureTile extends StatelessWidget {
  final Item item;
  final int available, owned;
  final bool active;
  final VoidCallback onPlace;
  const _FurnitureTile(
      this.item, this.available, this.owned, this.active, this.onPlace);

  @override
  Widget build(BuildContext context) {
    final inUse = available == 0;
    return AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
                color: active ? green : cardBorder, width: active ? 2.4 : 1.7),
            boxShadow: [
              BoxShadow(
                  color: active ? greenDeep : forest.withValues(alpha: .12),
                  offset: const Offset(0, 4)),
              BoxShadow(
                  color: forest.withValues(alpha: .08),
                  blurRadius: 10,
                  offset: const Offset(0, 6))
            ]),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            Container(
                height: 126,
                width: double.infinity,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: RadialGradient(radius: .85, colors: [
                      Colors.white,
                      active ? const Color(0xffc7efcf) : const Color(0xffe7f0de)
                    ])),
                child: Image.asset('assets/art/${item.art}.png',
                    fit: BoxFit.contain, excludeFromSemantics: true)),
            Positioned(
                right: 6,
                top: 6,
                child: Tag('$available/$owned',
                    color: inUse ? muted : green, solid: true))
          ]),
          const SizedBox(height: 8),
          Text(item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 2),
          Text('$available of $owned available',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 11.5, color: muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          GameButton(
              inUse
                  ? 'In use'
                  : active
                      ? 'View room'
                      : 'Place',
              compact: true,
              color: inUse ? const Color(0xffd7dfd9) : gold,
              icon: inUse
                  ? Icons.check_circle_rounded
                  : Icons.add_location_alt_rounded,
              onPressed: inUse ? null : onPlace)
        ]));
  }
}

class ColorDot extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback tap;
  const ColorDot(this.color, this.selected, this.tap, {super.key});
  @override
  Widget build(BuildContext context) => InkWell(
      onTap: tap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 42,
          height: 42,
          decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                  color: selected ? forest : Colors.white,
                  width: selected ? 3 : 2.2),
              boxShadow: [
                BoxShadow(
                    color: selected
                        ? forest.withValues(alpha: .3)
                        : forest.withValues(alpha: .16),
                    offset: const Offset(0, 2.5))
              ]),
          child: selected
              ? const Icon(Icons.check_rounded, color: forest, size: 22)
              : null));
}
