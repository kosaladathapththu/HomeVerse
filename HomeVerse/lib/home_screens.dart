import 'placement.dart';
import 'layout_edit.dart';
import 'dream_house.dart';
import 'play.dart';
import 'adventure.dart';
import 'life_progress.dart';
import 'adventure_screen.dart';
import 'calendar_screen.dart' show CalendarPreview;
import 'habits.dart';
import 'package:flutter/material.dart';
import 'game.dart';
import 'world.dart';
import 'arcade_screen.dart';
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
    final next = companionTask(g, now);
    final (count, target) = g.habits.goal(g, now);
    return ScreenBody([
      Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${dayGreeting(now)}, ${g.name}!',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: forest, fontSize: 18, fontWeight: FontWeight.w900)),
          Text('${g.homeName} · Level ${g.level}',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: muted)),
          const SizedBox(height: 5),
          Wrap(spacing: 12, children: [
            for (final label in [
              g.mansionUnlocked ? '${g.xp} XP (MAX)' : '${g.levelXp}/100 XP',
              target == 0 ? 'No tasks today' : 'Goal ${count.clamp(0, target)}/$target',
            ])
              Text(label, style: const TextStyle(fontSize: 12,
                  color: forest, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(child: Progress(g.mansionUnlocked ? 1 : g.levelXp / 100,
                height: 9, color: gold)),
            const SizedBox(width: 12),
            Expanded(child: Progress(target == 0 ? 0 : count.clamp(0, target) / target,
                height: 9, color: green)),
          ]),
        ])),
        const SizedBox(width: 8),
        DailyTreasure(c, compact: true),
        IconButton(
            tooltip: 'Add room',
            onPressed: () => addRoomDialog(context, c),
            icon: const Icon(Icons.add_home_rounded, color: forest))
      ]),
      GameCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          color: next == null ? mintCard : sunCard,
          onTap: () => next != null
              ? enterRoom(context, c, next.room, missionId: next.id)
              : g.habits.definitions.isEmpty
                  ? openPage(context, ResponsibilitySetup(c))
                  : onTab(1),
          child: Row(children: [
            if (next != null)
              SizedBox.square(
                  dimension: 48,
                  child: HabitObjectSprite(next, g.habits.state(next, now)))
            else
              SizedBox(width: 48, height: 64, child: WorldAvatar(g, size: 38, pose: 'wave')),
            const SizedBox(width: 8),
            Expanded(
                child: next == null
                    ? Text(g.habits.definitions.isEmpty
                        ? 'Choose your own real-life adventures.'
                        : companionMessage(g, now, null),
                        style: const TextStyle(color: forest, fontWeight: FontWeight.w800))
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(adventure(next.routine),
                            style: const TextStyle(color: forest, fontSize: 12,
                                fontWeight: FontWeight.w800)),
                        Text('Next · ${next.time} · ${g.roomName(next.room)}',
                            style: const TextStyle(color: forest, fontSize: 12,
                                fontWeight: FontWeight.w800)),
                        Text(next.name, style: const TextStyle(color: forestDeep,
                            fontSize: 17, fontWeight: FontWeight.w900)),
                        Text(companionMessage(g, now, next),
                            style: const TextStyle(color: muted, fontSize: 12)),
                        Text('+${next.xp} XP   +${next.coins} coins',
                            style: const TextStyle(color: forest, fontSize: 12,
                                fontWeight: FontWeight.w700)),
                      ])),
            const SizedBox(width: 6),
            DecoratedBox(
                decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(16)),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    child: Text(next == null ? 'View' : 'Play',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))))
          ])),
      HouseWorld(c),
      CalendarPreview(c, now),
      if (g.mansionUnlocked) DreamHouseBanner(c),
      JourneyPreview(c),
      ArcadeBanner(c),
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
      Wrap(alignment: WrapAlignment.center, children: [
        TextButton.icon(
            icon: const Icon(Icons.bolt),
            label: const Text('Quick Check'),
            onPressed: () => onTab(1)),
        TextButton.icon(
            icon: const Icon(Icons.tune),
            label: const Text('Choose tasks'),
            onPressed: () => openPage(context, ResponsibilitySetup(c))),
        TextButton.icon(
            icon: const Icon(Icons.chair),
            label: const Text('Decorate'),
            onPressed: () => onTab(2)),
        TextButton.icon(
            icon: const Icon(Icons.help_outline_rounded),
            label: const Text('How to play'),
            onPressed: () => openPage(context, const PracticeAdventure())),
      ])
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
  final bool targeting;
  final String? movingId;
  final String? selected;
  final ValueChanged<String>? onSelect;
  final ValueChanged<(double, double)>? onPlace;
  final Future<void> Function(String, double, double)? onMove;
  const RoomCanvas(this.c, this.roomId,
      {this.editable = true,
      this.targeting = false,
      this.movingId,
      this.selected,
      this.onSelect,
      this.onPlace,
      this.onMove,
      super.key});
  @override
  State<RoomCanvas> createState() => _RoomCanvasState();
}

class _RoomCanvasState extends State<RoomCanvas> {
  final camera = TransformationController();
  @override
  void dispose() {
    camera.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(RoomCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roomId != widget.roomId) camera.value = Matrix4.identity();
  }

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

              final size = Size(w, h);
              final obstacles = widget.targeting
                  ? g.roomObstacles(widget.roomId)
                  : const <Map<String, dynamic>>[];
              bool free(double x, double y) =>
                  clearFloor(x, y, obstacles, ignore: widget.movingId);
              final scene = Stack(children: [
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
                if (widget.editable && !widget.targeting)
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
                            onPanCancel: () => setState(() => dragId = null),
                            onPanEnd: widget.editable
                                ? (d) async {
                                    final nx = dragX ?? x, ny = dragY ?? y;
                                    setState(() {
                                      dragId = null;
                                      dragX = null;
                                      dragY = null;
                                    });
                                    try {
                                      final move = widget.onMove;
                                      if (move != null) {
                                        await move(id, nx, ny);
                                      } else {
                                        await widget.c
                                            .change((g) => g.move(id, nx, ny));
                                      }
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
                if (widget.targeting) ...[
                  for (var x = 2; x <= 18; x += 4)
                    for (var y = 2; y <= 18; y += 4)
                      if (free(x / 20, y / 20))
                        Positioned.fromRect(
                            rect: Rect.fromCenter(
                                center:
                                    floorPoint(size, Offset(x / 20, y / 20)),
                                width: 14,
                                height: 14),
                            child: const DecoratedBox(
                                decoration: BoxDecoration(
                                    color: green,
                                    shape: BoxShape.circle,
                                    border: Border.fromBorderSide(BorderSide(
                                        color: Colors.white, width: 2))))),
                  Positioned.fill(
                      child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) {
                            final point =
                                floorCoordinates(size, d.localPosition);
                            final x = snapFloor(point.dx),
                                y = snapFloor(point.dy);
                            if (free(x, y)) {
                              widget.onPlace?.call((x, y));
                              return;
                            }
                            toast(context,
                                'Tap a green dot or another open floor tile.');
                          }))
                ],
                if (items.isEmpty && !widget.targeting)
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
              if (!widget.editable) return scene;
              return ValueListenableBuilder<Matrix4>(
                  valueListenable: camera,
                  child: scene,
                  builder: (ctx, m, child) {
                    final scale = m.getMaxScaleOnAxis();
                    void zoom(double value) {
                      final target = value.clamp(1.0, 3.0);
                      final ratio = target / scale;
                      double shift(double pos) =>
                          (pos * ratio + w * (1 - ratio) / 2)
                              .clamp(w * (1 - target), 0.0)
                              .toDouble();
                      camera.value = Matrix4.identity()
                        ..setEntry(0, 0, target)
                        ..setEntry(1, 1, target)
                        ..setEntry(2, 2, target)
                        ..setEntry(0, 3, shift(m.storage[12]))
                        ..setEntry(1, 3, shift(m.storage[13]));
                    }

                    return Stack(children: [
                      Positioned.fill(
                          child: InteractiveViewer(
                              transformationController: camera,
                              maxScale: 3,
                              panEnabled: scale > 1.001,
                              child: child!)),
                      Positioned(
                          right: 6,
                          top: 6,
                          child: Material(
                              color: Colors.white,
                              elevation: 2,
                              borderRadius: BorderRadius.circular(24),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                        tooltip: 'Zoom out',
                                        onPressed: scale > 1
                                            ? () => zoom(scale - .5)
                                            : null,
                                        icon: const Icon(Icons.remove)),
                                    IconButton(
                                        tooltip: 'Reset zoom',
                                        onPressed: () =>
                                            camera.value = Matrix4.identity(),
                                        icon: const Icon(
                                            Icons.center_focus_strong)),
                                    IconButton(
                                        tooltip: 'Zoom in',
                                        onPressed: scale < 3
                                            ? () => zoom(scale + .5)
                                            : null,
                                        icon: const Icon(Icons.add)),
                                  ])))
                    ]);
                  });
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
  final String? initialItem;
  const BuilderScreen(this.c, {super.key, this.initialItem});
  @override
  State<BuilderScreen> createState() => _BuilderScreenState();
}

class _BuilderScreenState extends State<BuilderScreen> {
  final search = TextEditingController();
  bool moving = false, availableOnly = false;
  bool editing = false, undone = false;
  LayoutEdit? lastEdit;

  Future<bool> editLayout(String room, void Function(GameState) action) async {
    if (editing) return false;
    setState(() => editing = true);
    try {
      String? before, after;
      await c.change((g) {
        before = LayoutEdit.snapshot(g, room);
        action(g);
        after = LayoutEdit.snapshot(g, room);
      });
      if (mounted && before != after && before != null && after != null) {
        setState(() {
          lastEdit = LayoutEdit(room, before!, after!);
          undone = false;
        });
      }
      return before != after;
    } catch (e) {
      if (mounted) toast(context, errorText(e));
      return false;
    } finally {
      if (mounted) setState(() => editing = false);
    }
  }

  Future<void> undoRedo() async {
    final edit = lastEdit;
    if (editing || edit == null) return;
    setState(() => editing = true);
    try {
      await c.change((g) => edit.apply(g, undo: !undone));
      if (mounted) {
        setState(() {
          undone = !undone;
          selected = null;
          placing = null;
          moving = false;
        });
      }
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => editing = false);
    }
  }

  Future<void> placeAt(String room, (double, double) xy) async {
    if (editing) return;
    if (moving && selected != null) {
      final id = selected!;
      if (await editLayout(room, (g) => g.move(id, xy.$1, xy.$2)) && mounted) {
        setState(() => moving = false);
      }
      return;
    }
    final item = placing;
    if (item == null) return;
    String? newId;
    final success = await editLayout(room, (g) {
      if (!g.place(item, room, xy.$1, xy.$2)) {
        throw StateError('No unplaced item available.');
      }
      newId = g.placements.last['id'].toString();
    });
    if (success && mounted) {
      setState(() {
        placing = null;
        selected = newId;
      });
      toast(context, 'Furniture placed!');
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> save(void Function(GameState) action) async {
    try {
      await c.change(action);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> choose(BuildContext ctx, String? id) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final position = Scrollable.of(ctx).position;
    setState(() {
      placing = id;
      moving = id == null;
      if (!moving) selected = null;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (_canvasKey.currentContext == null && position.hasPixels) {
      position.jumpTo(0);
      await WidgetsBinding.instance.endOfFrame;
    }
    final canvas = _canvasKey.currentContext;
    if (canvas != null && canvas.mounted) {
      await Scrollable.ensureVisible(canvas,
          alignment: .2,
          duration: MediaQuery.disableAnimationsOf(canvas)
              ? Duration.zero
              : const Duration(milliseconds: 250));
    }
  }

  final _canvasKey = GlobalKey();
  String? selected, placing;
  String category = 'All';
  GameController get c => widget.c;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    if (item != null &&
        c.game.available(item) > 0 &&
        furniture.any((entry) => entry.id == item)) {
      placing = item;
    }
  }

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
                (!availableOnly || g.available(i.id) > 0) &&
                i.name
                    .toLowerCase()
                    .contains(search.text.trim().toLowerCase()) &&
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
                      moving = false;
                      // Keep the chosen item when deciding which room to decorate.
                    });
                    if (v == null) return;
                    try {
                      await c.change((g) => g.selectedRoom = v);
                    } catch (e) {
                      if (context.mounted) toast(context, errorText(e));
                    }
                  })),
          RoomCanvas(c, room,
              key: _canvasKey,
              selected: selected,
              targeting: placing != null || moving,
              movingId: moving ? selected : null,
              onSelect: (id) => setState(() => selected = id),
              onMove: (id, x, y) async {
                await editLayout(room, (g) => g.move(id, x, y));
              },
              onPlace: (xy) => placeAt(room, xy)),
          Wrap(alignment: WrapAlignment.center, spacing: 6, children: [
            OutlinedButton.icon(
                onPressed: !editing && lastEdit?.room == room && !undone
                    ? undoRedo : null,
                icon: const Icon(Icons.undo_rounded),
                label: const Text('Undo')),
            OutlinedButton.icon(
                onPressed: !editing && lastEdit?.room == room && undone
                    ? undoRedo : null,
                icon: const Icon(Icons.redo_rounded),
                label: const Text('Redo')),
            if (placing != null || moving)
              FilledButton.icon(
                  onPressed: editing ? null : () {
                    final spot = suggestedFloor(c.game.roomObstacles(room),
                        ignore: moving ? selected : null);
                    if (spot == null) {
                      toast(context, 'No clear tile. Try another room.');
                    } else {
                      placeAt(room, spot);
                    }
                  },
                  icon: const Icon(Icons.auto_fix_high_rounded),
                  label: const Text('Quick place')),
          ]),
          if (placing != null || moving)
            GameCard(
                color: sunCard,
                borderColor: gold,
                child: Row(children: [
                  const IconMedallion(Icons.touch_app_rounded,
                      color: gold, iconColor: forestDeep, size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          moving
                              ? 'Tap a green dot or Quick place to move.'
                              : 'Tap a green dot or Quick place for ${itemById(placing!).name}.',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, color: ink))),
                  IconButton(
                      onPressed: () => setState(() {
                            placing = null;
                            moving = false;
                          }),
                      icon: const Icon(Icons.close_rounded, color: forest))
                ])),
          if (current.isNotEmpty && !moving)
            GameCard(
                color: mintCard,
                child: Column(children: [
                  Row(children: [
                    Expanded(
                        child: Text(
                            itemById(current.first['item'].toString()).name,
                            style: Theme.of(context).textTheme.titleMedium)),
                    IconButton(
                        tooltip: 'Deselect',
                        onPressed: () => setState(() => selected = null),
                        icon: const Icon(Icons.close))
                  ]),
                  Wrap(alignment: WrapAlignment.center, children: [
                    Builder(builder:(ctx)=>TextButton.icon(onPressed:()=>choose(ctx,null),
                        icon: const Icon(Icons.open_with),
                        label: const Text('Move'))),
                    TextButton.icon(
                        onPressed: () {
                          final id = selected!;
                          editLayout(room, (g) => g.rotate(id));
                        },
                        icon: const Icon(Icons.rotate_right),
                        label: const Text('Rotate')),
                    TextButton.icon(
                        onPressed: () async {
                          final id = selected!;
                          final changed = await editLayout(
                              room, (g) => g.removePlacement(id));
                          if (changed && mounted && selected == id) {
                            setState(() => selected = null);
                          }
                        },
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const Text('Remove')),
                  ]),
                  const Text('Removed pieces go back to your inventory.',
                      style: TextStyle(color: muted, fontSize: 12))
                ]))
          else if (placing == null && !moving)
            const Text(
                'Tap a piece to edit it, or drag it to move. Pinch to zoom.',
                textAlign: TextAlign.center),
          const SectionTitle('Room themes'),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final (name, wall, floor) in const [
                  ('Original', 0, 0),
                  ('Meadow', 1, 3),
                  ('Honey', 2, 1),
                  ('Lilac', 3, 2),
                  ('Coastal', 0, 1)
                ])
                  Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                          avatar: CircleAvatar(
                              child: DecoratedBox(
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            RoomPainter.walls[wall],
                                            RoomPainter.floors[floor]
                                          ],
                                          stops: const [
                                            .55,
                                            .55
                                          ])),
                                  child: const SizedBox.expand())),
                          label: Text(name),
                          selected: asInt(r['wall']) == wall &&
                              asInt(r['floor']) == floor,
                          onSelected: (_) => save((g) {
                                final roomData = g.roomById(room)!;
                                roomData['wall'] = wall;
                                roomData['floor'] = floor;
                              })))
              ])),
          if (search.text.isEmpty && category == 'All' && !availableOnly) ...[
            const SectionTitle('Recently earned'),
            if (g.recentRewards.isEmpty)
              const Text(
                  'Furniture you earn from games and milestones will appear here.',
                  style: TextStyle(color: muted))
            else
              Builder(
                  builder: (ctx) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        for (final id in g.recentRewards)
                          Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                  avatar: Image.asset(
                                      'assets/art/${itemById(id).art}.png'),
                                  label: Text(g.available(id) > 0
                                      ? itemById(id).name
                                      : '${itemById(id).name} · In use'),
                                  onPressed: g.available(id) > 0
                                      ? () => choose(ctx, id)
                                      : null))
                      ])))
          ],
          SectionTitle('Your furniture',
              action: 'Shop', onTap: () => openPage(context, FurnitureShop(c))),
          TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                  hintText: 'Search furniture',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () => setState(search.clear),
                          icon: const Icon(Icons.clear)))),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(spacing: 6, children: [
                FilterChip(
                    label: const Text('Available'),
                    selected: availableOnly,
                    onSelected: (v) => setState(() => availableOnly = v)),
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
              ])),
          if (owned.isEmpty)
            EmptyState('No matching furniture',
                'Try another category or clear your filters.',
                icon: Icons.search_off,
                action: TextButton(
                    onPressed: () => setState(() {
                          search.clear();
                          category = 'All';
                          availableOnly = false;
                        }),
                    child: const Text('Clear filters')))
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
                      child: _FurnitureTile(
                          item,
                          g.available(item.id),
                          g.owned[item.id]!,
                          placing == item.id,
                          () => choose(listContext, item.id)))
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
