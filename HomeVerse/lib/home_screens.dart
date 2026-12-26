import 'day_sky.dart';
import 'avatar_art.dart';
import 'placement.dart';
import 'layout_edit.dart';
import 'dream_house.dart';
import 'play.dart';
import 'life_progress.dart';
import 'adventure_screen.dart';
import 'calendar_screen.dart' show CalendarPreview;
import 'package:flutter/material.dart';
import 'game.dart';
import 'world.dart';
import 'arcade_screen.dart';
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
    void more() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheet) => SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  ListTile(
                      leading: const Icon(Icons.add_home_rounded),
                      title: const Text('Add room'),
                      onTap: () {
                        Navigator.pop(sheet);
                        addRoomDialog(context, c);
                      }),
                  ListTile(
                      leading: const Icon(Icons.tune),
                      title: const Text('Choose tasks'),
                      onTap: () {
                        Navigator.pop(sheet);
                        openPage(context, ResponsibilitySetup(c));
                      }),
                  ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('How to play'),
                      onTap: () {
                        Navigator.pop(sheet);
                        openPage(context, const PracticeAdventure());
                      }),
                  if (g.mansionUnlocked) DreamHouseBanner(c),
                  JourneyPreview(c),
                  const SizedBox(height: 10),
                  ArcadeBanner(c),
                  ListTile(
                      leading: const Icon(Icons.collections_bookmark),
                      title: const Text('My collectibles'),
                      onTap: () {
                        Navigator.pop(sheet);
                        onTab(3);
                      })
                ]))));
    return ScreenBody([
      SkyPanel(
          Row(children: [
            Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                    color: sunCard,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2)),
                child: ClipOval(
                    // Frame the top quarter of the full-height character sprite.
                    child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: 136,
                            maxWidth: 136,
                            minHeight: 204,
                            maxHeight: 204,
                            child: AvatarArt(
                                outfit: g.avatarOutfit, hair: g.avatarHair))))),
            const SizedBox(width: 8),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(g.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                  Text(
                      'Level ${g.level}   /   ${g.mansionUnlocked ? g.xp : g.levelXp} XP',
                      style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  Progress(g.mansionUnlocked ? 1 : g.levelXp / 100,
                      height: 6, color: gold)
                ])),
            const SizedBox(width: 12),
            DailyTreasure(c, compact: true),
            IconButton(
                tooltip: 'More options',
                onPressed: more,
                icon: const Icon(Icons.more_horiz, color: Colors.white))
          ]),
          dark: true),
      ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: CustomPaint(
              painter: SkyArc(DaySky(now)), child: const SizedBox(height: 54))),
      HouseWorld(c, overview: true),
      GameCard(
          color: sunCard,
          padding: const EdgeInsets.all(6),
          radius: 20,
          child: Row(children: [
            for (final (label, icon, tint, action)
                in <(String, IconData, Color, VoidCallback)>[
              (
                'Missions',
                Icons.assignment_turned_in_rounded,
                purple,
                () => onTab(1)
              ),
              (
                'Appliances',
                Icons.handyman_rounded,
                const Color(0xffd96004),
                () => openPage(
                    context,
                    Scaffold(
                        appBar: AppBar(title: const Text('Appliances')),
                        body: InventoryScreen(c)))
              ),
              ('Build', Icons.construction_rounded, green, () => onTab(2)),
              (
                'Reports',
                Icons.bar_chart_rounded,
                const Color(0xff0974bc),
                () => openPage(context, EnergyScreen(c))
              )
            ])
              Expanded(
                  child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: GameCard(
                          onTap: action,
                          radius: 14,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 3, vertical: 9),
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                lighten(tint, .32),
                                darken(tint, .22),
                                darken(tint, .4)
                              ],
                              stops: const [
                                0,
                                .56,
                                1
                              ]),
                          child: Column(children: [
                            Icon(icon, color: Colors.white, size: 28),
                            FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(label,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900)))
                          ]))))
          ])),
      GameCard(
          color: sunCard,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          onTap: () {
            if (next != null) {
              enterRoom(context, c, next.room, missionId: next.id);
            } else if (g.habits.definitions.isEmpty) {
              openPage(context, ResponsibilitySetup(c));
            } else {
              onTab(1);
            }
          },
          child: Row(children: [
            if (next != null)
              SizedBox.square(
                  dimension: 44,
                  child: HabitObjectSprite(next, g.habits.state(next, now)))
            else
              const Icon(Icons.check_circle_outline_rounded,
                  color: forest, size: 32),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      next == null
                          ? 'Daily progress'
                          : 'Up next   /   ${next.time}   /   ${g.roomName(next.room)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: forest,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                  Text(
                      next?.name ??
                          (g.habits.definitions.isEmpty
                              ? 'Choose your first task'
                              : companionMessage(g, now, null)),
                      style: const TextStyle(
                          fontSize: 16,
                          color: ink,
                          fontWeight: FontWeight.w900))
                ])),
            const Icon(Icons.chevron_right_rounded, color: forest)
          ])),
      CalendarPreview(c, now),
      Row(children: [
        Expanded(
            child: OutlinedButton.icon(
                onPressed: () => onTab(1),
                icon: const Icon(Icons.checklist),
                label:
                    Text(target == 0 ? 'My tasks' : 'Tasks  $count/$target'))),
        const SizedBox(width: 8),
        Expanded(
            child: OutlinedButton.icon(
                onPressed: () => addRoomDialog(context, c),
                icon: const Icon(Icons.add_home_outlined),
                label: const Text('Add room')))
      ])
    ], scenic: true);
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
                        icon: Icons.home_rounded, solid: true, color: forest)),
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
  bool moving = false;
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

  Future<void> arrange(String room) async {
    final game = c.game;
    final type = game.roomById(room)?['type'];
    final choices = const {
          'Bedroom': ['bed', 'nightstand', 'lamp', 'dresser', 'plant'],
          'Kitchen': ['dining', 'chair', 'herbs', 'stool', 'island'],
          'Living room': ['sofa', 'coffee', 'chair', 'plant', 'floorlamp'],
          'Garden': ['bench', 'flowers', 'hedge', 'lantern', 'plant'],
          'Study': ['desk', 'chair', 'reading', 'shelf', 'plant'],
          'Bathroom': ['vanity', 'towels', 'mirror', 'hamper', 'plant'],
          'Utility room': ['hamper', 'shelf', 'towels', 'stool']
        }[type] ??
        const ['chair', 'plant', 'coffee', 'reading'];
    final occupied = game.roomObstacles(room);
    final plan = <(String, double, double)>[];
    for (final item in choices) {
      if (game.available(item) == 0 || occupied.any((p) => p['item'] == item)) {
        continue;
      }
      final point = suggestedFloor(occupied);
      if (point == null) break;
      plan.add((item, point.$1, point.$2));
      occupied.add(
          {'id': 'preview:$item', 'item': item, 'x': point.$1, 'y': point.$2});
      if (plan.length == 3) break;
    }
    if (plan.isEmpty) {
      toast(context,
          'No matching pieces or open spots. Try Furniture to choose your own.');
      return;
    }
    final ok = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Furnish ${game.roomName(room)}',
                      style: Theme.of(context).textTheme.titleLarge),
                  const Text(
                      'Existing furniture stays in place. No coins needed.'),
                  for (final piece in plan)
                    ListTile(
                        leading: Image.asset('assets/art/${piece.$1}.png',
                            width: 46, cacheWidth: 120),
                        title: Text(itemById(piece.$1).name)),
                  GameButton('Place together',
                      onPressed: () => Navigator.pop(ctx, true))
                ]))));
    if (!mounted || ok != true || room != c.game.activeRoom) return;
    final changed = await editLayout(room, (g) {
      for (final (id, x, y) in plan) {
        if (!g.place(id, room, x, y)) {
          throw StateError('Furniture changed. Please try again.');
        }
      }
    });
    if (changed && mounted) {
      setState(() => selected = null);
      toast(context, 'Room updated. Undo removes the whole set.');
    }
  }

  Future<void> quickAdd(String room, String item) async {
    if (editing) return;
    final xy = suggestedFloor(c.game.roomObstacles(room));
    if (xy == null) {
      toast(context, 'Room full. Remove a piece or choose another room.');
      return;
    }
    setState(() {
      placing = item;
      moving = false;
      selected = null;
    });
    await placeAt(room, xy);
  }

  Future<void> browse(String room) async {
    final choice = await showModalBottomSheet<(String, bool)>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => _FurniturePicker(c.game));
    if (!mounted || choice == null || room != c.game.activeRoom) return;
    if (choice.$2) {
      await quickAdd(room, choice.$1);
    } else {
      setState(() {
        placing = choice.$1;
        selected = null;
        moving = false;
      });
    }
    if (mounted && _canvasKey.currentContext != null) {
      await Scrollable.ensureVisible(_canvasKey.currentContext!, alignment: .1);
    }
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
        final ready = <String>{
          ...g.recentRewards,
          for (final item in furniture) item.id
        }.where((id) => g.available(id) > 0).toList();
        final current = g.placements
            .where((p) => p['id'] == selected && p['room'] == room)
            .toList();
        return ScreenBody([
          SkyPanel(
              Row(children: [
                const Expanded(
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text('Build & Decorate',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w900)))),
                Tag('${g.health(room)}%',
                    icon: Icons.favorite_rounded, color: greenDeep, solid: true)
              ]),
              dark: true),
          GameCard(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 6),
              color: sunCard,
              child: Row(children: [
                Expanded(
                    child: DropdownButtonFormField<String>(
                        key: ValueKey(room),
                        isExpanded: true,
                        initialValue: room,
                        decoration:
                            const InputDecoration(labelText: 'Current room'),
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
                IconButton(
                    tooltip: 'Undo',
                    onPressed: !editing && lastEdit?.room == room && !undone
                        ? undoRedo
                        : null,
                    icon: const Icon(Icons.undo_rounded)),
                IconButton(
                    tooltip: 'Redo',
                    onPressed: !editing && lastEdit?.room == room && undone
                        ? undoRedo
                        : null,
                    icon: const Icon(Icons.redo_rounded)),
              ])),
          Center(
              child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: (MediaQuery.sizeOf(context).height * .39)
                          .clamp(260, 480)),
                  child: RoomCanvas(c, room,
                      key: _canvasKey,
                      selected: selected,
                      targeting: placing != null || moving,
                      movingId: moving ? selected : null,
                      onSelect: (id) => setState(() => selected = id),
                      onMove: (id, x, y) async {
                        await editLayout(room, (g) => g.move(id, x, y));
                      },
                      onPlace: (xy) {
                        if (moving || placing != null) {
                          placeAt(room, xy);
                        } else {
                          setState(() => selected = null);
                        }
                      }))),
          if (placing != null || moving)
            GameCard(
                color: sunCard,
                borderColor: gold,
                child: Row(children: [
                  Expanded(
                      child: Text(
                          moving
                              ? 'Tap a green dot to move'
                              : 'Tap a dot to place ${itemById(placing!).name}',
                          style: const TextStyle(fontWeight: FontWeight.bold))),
                  FilledButton(
                      onPressed: editing
                          ? null
                          : () {
                              final spot = suggestedFloor(g.roomObstacles(room),
                                  ignore: moving ? selected : null);
                              if (spot == null) {
                                toast(context,
                                    'No open space. Try another room.');
                              } else {
                                placeAt(room, spot);
                              }
                            },
                      child: const Text('Quick place')),
                  IconButton(
                      tooltip: 'Cancel placement',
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
                    Builder(
                        builder: (ctx) => TextButton.icon(
                            onPressed: () => choose(ctx, null),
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
                ])),
          if (placing == null && !moving) ...[
            Row(children: [
              Expanded(
                  child: FilledButton.icon(
                      onPressed: editing ? null : () => browse(room),
                      icon: const Icon(Icons.add),
                      label: const Text('Furniture'))),
              const SizedBox(width: 8),
              TextButton.icon(
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6)),
                  onPressed: editing ? null : () => arrange(room),
                  icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                  label: const Text('Auto')),
              TextButton(
                  onPressed: () => openPage(context, FurnitureShop(c)),
                  child: const Text('Shop'))
            ]),
            if (ready.isNotEmpty) ...[
              const Text(
                  'Tap to add. Drag to move. Changes save automatically.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: muted)),
              SizedBox(
                  height: 84,
                  child: GridView.builder(
                      scrollDirection: Axis.horizontal,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 1,
                              mainAxisExtent: 84,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6),
                      itemCount: ready.length,
                      itemBuilder: (_, i) {
                        final id = ready[i], item = itemById(id);
                        return SizedBox(
                            width: 106,
                            child: GameCard(
                                onTap:
                                    editing ? null : () => quickAdd(room, id),
                                color: cream,
                                padding: const EdgeInsets.all(6),
                                radius: 15,
                                child: Column(children: [
                                  Expanded(
                                      child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                        Image.asset(
                                            'assets/art/${item.art}.png',
                                            cacheWidth: 160),
                                        const Positioned(
                                            top: 0,
                                            right: 0,
                                            child: Icon(Icons.add_circle,
                                                color: green, size: 19))
                                      ])),
                                  FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(item.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: forest)))
                                ])));
                      }))
            ] else
              const Text(
                  'All pieces are in use. Tap a piece to edit it or visit the shop.'),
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
          ]
        ], scenic: true);
      });
}

class _FurniturePicker extends StatefulWidget {
  final GameState game;
  const _FurniturePicker(this.game);
  @override
  State<_FurniturePicker> createState() => _FurniturePickerState();
}

class _FurniturePickerState extends State<_FurniturePicker> {
  String query = '', category = 'All';
  bool availableOnly = true;
  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final items = furniture
        .where((i) =>
            (g.owned[i.id] ?? 0) > 0 &&
            (!availableOnly || g.available(i.id) > 0) &&
            (category == 'All' ||
                category == i.category ||
                category == 'Recently earned' &&
                    g.recentRewards.contains(i.id)) &&
            i.name.toLowerCase().contains(query.trim().toLowerCase()))
        .toList();
    return Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
            child: FractionallySizedBox(
                heightFactor: .85,
                child: Column(children: [
                  TextField(
                      onChanged: (v) => setState(() => query = v),
                      decoration: const InputDecoration(
                          hintText: 'Search furniture',
                          prefixIcon: Icon(Icons.search))),
                  SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(spacing: 6, children: [
                        FilterChip(
                            label: const Text('Available'),
                            selected: availableOnly,
                            onSelected: (v) =>
                                setState(() => availableOnly = v)),
                        for (final name in [
                          ...furnitureCategories,
                          'Recently earned'
                        ])
                          ChoiceChip(
                              label: Text(name),
                              selected: category == name,
                              onSelected: (_) =>
                                  setState(() => category = name))
                      ])),
                  const Text(
                      'Tap Add for an open spot or the pin to choose a spot.',
                      style: TextStyle(color: muted, fontSize: 12)),
                  Expanded(
                      child: items.isEmpty
                          ? const Center(
                              child: Text('No matches. Try another filter.'))
                          : ListView.builder(
                              itemCount: items.length,
                              itemBuilder: (_, i) {
                                final item = items[i], n = g.available(item.id);
                                return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Image.asset(
                                        'assets/art/${item.art}.png',
                                        width: 46,
                                        cacheWidth: 140),
                                    title: Text(item.name),
                                    subtitle: Text(
                                        n == 0 ? 'In use' : '$n available'),
                                    trailing: n == 0
                                        ? null
                                        : Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                                FilledButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context,
                                                            (item.id, true)),
                                                    child: const Text('Add')),
                                                IconButton(
                                                    tooltip:
                                                        'Choose spot for ${item.name}',
                                                    onPressed: () =>
                                                        Navigator.pop(context,
                                                            (item.id, false)),
                                                    icon: const Icon(Icons
                                                        .add_location_alt_outlined))
                                              ]));
                              }))
                ]))));
  }
}
