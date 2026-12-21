import 'dart:async';
import 'package:flutter/material.dart';
import 'game.dart';
import 'habits.dart';
import 'services.dart';
import 'theme.dart';

String _stateLabel(String state) => switch (state) {
      'confirmed' => 'DONE',
      'na' => 'N/A',
      'unknown' => 'TO CHECK',
      _ => state.toUpperCase(),
    };

Color _stateColor(String state) => switch (state) {
      'confirmed' => green,
      'na' => muted,
      _ => coral,
    };

Future<void> objectDetails(
    BuildContext context, GameController c, Responsibility r) async {
  final h = c.game.habits;
  final now = DateTime.now();
  final due = r.due(now) || r.recurrence == 'Optional';
  final state = h.state(r, now);
  final confirmed = state == 'confirmed';
  final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
              titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              actionsPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              title: Row(children: [
                IconMedallion(objectIcon(r.object),
                    color: confirmed ? green : gold,
                    iconColor: confirmed ? Colors.white : forestDeep,
                    size: 46),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(r.name,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: ink)),
                      const SizedBox(height: 3),
                      Text('${c.game.roomName(r.room)} • ${r.routine}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: muted,
                              fontWeight: FontWeight.w700))
                    ]))
              ]),
              content: SingleChildScrollView(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      Tag('Current state · $state',
                          color: _stateColor(state),
                          icon: confirmed
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded),
                      if (!h.done(r, now))
                        Tag('+${r.xp} XP · +${r.coins} coins',
                            color: gold,
                            icon: Icons.auto_awesome_rounded,
                            solid: true)
                    ]),
                    if (r.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(r.description,
                          style: const TextStyle(
                              color: ink, fontWeight: FontWeight.w600))
                    ],
                    const SizedBox(height: 12),
                    Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                            color: r.safety ? sunCard : mintCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: (r.safety ? gold : green)
                                    .withValues(alpha: .45))),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                  r.safety
                                      ? Icons.shield_rounded
                                      : Icons.info_rounded,
                                  color: r.safety ? goldDeep : forest,
                                  size: 19),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(
                                      r.safety
                                          ? 'Explicitly confirm only after checking the actual object. HomeVerse is a reminder tool, not a home safety monitoring system. Your confirmation records your observation.'
                                          : 'Complete this activity in your real home, then confirm here.',
                                      style: const TextStyle(
                                          color: ink,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)))
                            ])),
                    if (!due) ...[
                      const SizedBox(height: 8),
                      const Text(
                          'This activity is outside its scheduled day. Its next confirmation will be available when due.',
                          style: TextStyle(color: muted, fontSize: 12))
                    ],
                    if (h.done(r, now)) ...[
                      const SizedBox(height: 8),
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                              color: green.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: green.withValues(alpha: .35))),
                          child: const Row(children: [
                            Icon(Icons.verified_rounded,
                                color: green, size: 18),
                            SizedBox(width: 8),
                            Expanded(
                                child: Text(
                                    'Reward already collected for this occurrence.',
                                    style: TextStyle(
                                        color: forest,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800)))
                          ]))
                    ]
                  ])),
              actions: [
                if (due)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: SizedBox(
                          width: double.infinity,
                          child: GameButton(
                              r.safety
                                  ? 'I checked and confirm'
                                  : 'I completed this in real life',
                              icon: Icons.check_circle_rounded,
                              color: gold,
                              compact: true,
                              onPressed: () =>
                                  Navigator.pop(ctx, 'confirmed')))),
                Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 4,
                    children: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, 'unknown'),
                          child: const Text('Unknown')),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, 'na'),
                          child: const Text('Not applicable')),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close')),
                    ])
              ]));
  if (choice == null) return;
  var earned = false;
  try {
    await c.change((g) {
      if (choice == 'confirmed') {
        earned = g.habits.complete(g, r, DateTime.now());
      } else {
        g.habits.mark(r, choice, DateTime.now());
      }
    });
    if (earned) await c.celebrate();
    if (context.mounted) {
      toast(
          context,
          earned
              ? '★ +${r.xp} XP · +${r.coins} coins'
              : 'Your observation was saved.');
    }
  } catch (e) {
    if (context.mounted) toast(context, errorText(e));
  }
}

IconData objectIcon(String kind) => switch (kind) {
      'bed' || 'pillows' => Icons.bed_rounded,
      'lamp' => Icons.lightbulb_rounded,
      'plant' || 'garden' => Icons.local_florist_rounded,
      'bin' => Icons.delete_rounded,
      'sink' || 'utensils' => Icons.soup_kitchen_rounded,
      'tap' => Icons.water_drop_rounded,
      'door' => Icons.door_front_door_rounded,
      'window' || 'curtains' => Icons.window_rounded,
      'charger' => Icons.power_rounded,
      'iron' => Icons.iron_rounded,
      'washer' => Icons.local_laundry_service_rounded,
      'fridge' => Icons.kitchen_rounded,
      'cooker' => Icons.microwave_rounded,
      'tv' || 'computer' => Icons.desktop_windows_rounded,
      'books' || 'study' => Icons.menu_book_rounded,
      'clothes' => Icons.checkroom_rounded,
      'sofa' || 'cushions' => Icons.weekend_rounded,
      'bag' => Icons.backpack_rounded,
      _ => Icons.cleaning_services_rounded,
    };

class HabitDashboard extends StatefulWidget {
  final GameController c;
  const HabitDashboard(this.c, {super.key});
  @override
  State<HabitDashboard> createState() => _HabitDashboardState();
}

class _HabitDashboardState extends State<HabitDashboard> {
  String filter = 'All';
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.c,
      builder: (context, _) {
        final c = widget.c, g = c.game, h = g.habits, now = DateTime.now();
        final tasks = h.scheduled(g, now);
        final optional = h.definitions.where((r) =>
            r.active &&
            r.recurrence == 'Optional' &&
            g.roomById(r.room) != null);
        final done = tasks.where((r) => h.done(r, now)).length;
        final visible = [...tasks, ...optional]
            .where((r) => filter == 'All' || r.routine == filter)
            .toList();
        return ScreenBody([
          const PageTitle('Your daily rhythm', 'Better Habits, Better Life.',
              icon: Icons.wb_sunny_rounded, color: gold),
          GameCard(
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xffe1f7cb), Color(0xffc3eab0)]),
              borderColor: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const IconMedallion(Icons.emoji_events_rounded,
                          color: gold, iconColor: forestDeep, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                                '$done / ${tasks.length} responsibilities completed',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 3),
                            Text(levelTitle(g.level),
                                style: const TextStyle(
                                    color: forest,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12))
                          ]))
                    ]),
                    const SizedBox(height: 12),
                    Progress(tasks.isEmpty ? 0 : done / tasks.length,
                        height: 15),
                    const SizedBox(height: 11),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      Tag('+${h.earned('xp', now)} XP today',
                          icon: Icons.auto_awesome_rounded,
                          color: purple,
                          solid: true),
                      Tag('+${h.earned('coins', now)} coins today',
                          icon: Icons.monetization_on_rounded,
                          color: gold,
                          solid: true)
                    ]),
                  ])),
          Row(children: [
            for (final (i, routine) in routineNames.take(3).indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: Builder(builder: (_) {
                final selected =
                    tasks.where((r) => r.routine == routine).toList();
                final rDone = selected.where((r) => h.done(r, now)).length;
                final active = filter == routine;
                final color = i == 0
                    ? gold
                    : i == 1
                        ? purple
                        : green;
                return GameCard(
                    onTap: () =>
                        setState(() => filter = active ? 'All' : routine),
                    color: active
                        ? Color.lerp(Colors.white, color, .22)!
                        : Colors.white,
                    borderColor: active ? color : cardBorder,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
                    radius: 18,
                    lip: 3,
                    child: Column(children: [
                      Icon(
                          i == 0
                              ? Icons.wb_twilight_rounded
                              : i == 1
                                  ? Icons.door_front_door_rounded
                                  : Icons.nightlight_round,
                          color: color == gold ? goldDeep : color,
                          size: 20),
                      const SizedBox(height: 4),
                      Text(routine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: ink)),
                      const SizedBox(height: 4),
                      Text('$rDone/${selected.length}',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: forest)),
                      const SizedBox(height: 5),
                      Progress(selected.isEmpty ? 0 : rDone / selected.length,
                          color: color, height: 7),
                    ]));
              }))
            ]
          ]),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final routine in ['All', ...routineNames])
                  Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                          label: Text(routine),
                          selected: filter == routine,
                          onSelected: (_) => setState(() => filter = routine))),
              ])),
          if (filter == 'Leaving home')
            const GameCard(
                color: sunCard,
                borderColor: gold,
                child: Row(children: [
                  IconMedallion(Icons.shield_rounded,
                      color: gold, iconColor: forestDeep, size: 38),
                  SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          'Confirm each observation after checking your real home. HomeVerse is a reminder tool, not a home safety monitoring system.',
                          style: TextStyle(
                              color: ink,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)))
                ])),
          if (tasks.isEmpty)
            EmptyState('Ready to build your rhythm?',
                'Choose the responsibilities and objects that exist in your home to begin.',
                icon: Icons.tune_rounded,
                action: GameButton('Choose responsibilities',
                    icon: Icons.tune_rounded,
                    color: gold,
                    compact: true,
                    onPressed: () => open(ResponsibilitySetup(c))))
          else if (visible.isEmpty)
            const EmptyState('Nothing in this routine',
                'Try another routine filter or add a custom activity.',
                icon: Icons.filter_alt_off_rounded),
          for (final r in visible)
            Builder(builder: (_) {
              final st = h.state(r, now);
              final isDone = st == 'confirmed';
              return GameCard(
                  onTap: () => objectDetails(context, c, r),
                  color: isDone ? const Color(0xffe7f7e3) : Colors.white,
                  borderColor:
                      isDone ? green.withValues(alpha: .5) : cardBorder,
                  padding: const EdgeInsets.all(12),
                  lip: 3.5,
                  child: Row(children: [
                    IconMedallion(objectIcon(r.object),
                        color: isDone
                            ? green
                            : _stateColor(st).withValues(alpha: .16),
                        iconColor: isDone ? Colors.white : _stateColor(st),
                        size: 46),
                    const SizedBox(width: 11),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(r.name,
                              style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: ink,
                                  decoration: isDone
                                      ? TextDecoration.lineThrough
                                      : null)),
                          const SizedBox(height: 3),
                          Text('${g.roomName(r.room)} · ${r.time}',
                              style: const TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 5),
                          Wrap(spacing: 6, runSpacing: 4, children: [
                            Tag(_stateLabel(st),
                                color: _stateColor(st),
                                icon: isDone
                                    ? Icons.check_circle_rounded
                                    : Icons.touch_app_rounded),
                            if (!isDone) Tag('+${r.xp} XP', color: purple)
                          ])
                        ])),
                    const SizedBox(width: 6),
                    Icon(
                        isDone
                            ? Icons.verified_rounded
                            : Icons.chevron_right_rounded,
                        color: isDone ? green : forest,
                        size: 26),
                  ]));
            }),
          const SectionTitle('Manage routines & rewards'),
          Row(children: [
            Expanded(
                child: GameButton('Setup list',
                    icon: Icons.tune_rounded,
                    compact: true,
                    color: green,
                    onPressed: () => open(ResponsibilitySetup(c)))),
            const SizedBox(width: 10),
            Expanded(
                child: GameButton('Custom task',
                    icon: Icons.add_circle_rounded,
                    compact: true,
                    color: purple,
                    onPressed: () => open(ResponsibilityForm(c)))),
          ]),
          MenuTile(
              title: 'Album, rewards & weekly challenge',
              subtitle: 'Open your daily chest & view collectibles',
              icon: Icons.redeem_rounded,
              badgeColor: gold,
              iconColor: forestDeep,
              badge: tasks.isNotEmpty && done == tasks.length ? 'READY' : null,
              onTap: () => open(HabitRewards(c))),
          MenuTile(
              title: 'Habit statistics',
              subtitle: '7-day chart, rates & routine milestones',
              icon: Icons.bar_chart_rounded,
              badgeColor: lavenderCard,
              iconColor: purple,
              onTap: () => open(HabitStatistics(c))),
          MenuTile(
              title: 'Routine reminders & quiet hours',
              subtitle: 'Control gentle nudges and silent times',
              icon: Icons.notifications_active_rounded,
              badgeColor: skyCard,
              iconColor: forest,
              onTap: () => open(HabitReminderSettings(c))),
        ]);
      });
}

class ResponsibilitySetup extends StatelessWidget {
  final GameController c;
  const ResponsibilitySetup(this.c, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Your home, your routines')),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) => ScreenBody([
                const GameCard(
                    color: mintCard,
                    child: Row(children: [
                      IconMedallion(Icons.eco_rounded,
                          color: green, iconColor: Colors.white, size: 42),
                      SizedBox(width: 11),
                      Expanded(
                          child: Text(
                              'Select only activities relevant to your real home. Responsibility objects are free. Plant care starts every 7 days.',
                              style: TextStyle(
                                  color: forest,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700)))
                    ])),
                for (final room in c.game.rooms) ...[
                  SectionTitle(room['name'].toString()),
                  GameCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: Column(children: [
                        for (final (idx, suggestion)
                            in roomSuggestions(room).indexed)
                          Builder(builder: (_) {
                            final existing = c.game.habits.definitions
                                .where((r) => r.id == suggestion.id)
                                .firstOrNull;
                            return Column(children: [
                              if (idx > 0)
                                const Divider(height: 1, color: cardBorder),
                              SwitchListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  title: Text(suggestion.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14.5)),
                                  subtitle: Text(
                                      '${suggestion.routine} · ${suggestion.recurrence}',
                                      style: const TextStyle(
                                          color: muted,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                  secondary: IconMedallion(
                                      objectIcon(suggestion.object),
                                      color: (existing?.active ?? false)
                                          ? mintCard
                                          : cream,
                                      iconColor: forest,
                                      size: 40),
                                  value: existing?.active ?? false,
                                  onChanged: (value) async {
                                    try {
                                      await c.change((g) {
                                        if (existing == null) {
                                          g.habits.definitions
                                              .add(suggestion..active = value);
                                        } else {
                                          existing.active = value;
                                        }
                                      }, sync: true);
                                    } catch (e) {
                                      if (context.mounted) {
                                        toast(context, errorText(e));
                                      }
                                    }
                                  })
                            ]);
                          }),
                      ])),
                ],
                const SectionTitle('Selected & custom activities'),
                if (c.game.habits.definitions.isEmpty)
                  const EmptyState('No activities selected yet',
                      'Toggle any suggestion above to add it to your rooms.',
                      icon: Icons.checklist_rounded)
                else
                  GameCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: Column(children: [
                        for (final (idx, r)
                            in c.game.habits.definitions.indexed) ...[
                          if (idx > 0)
                            const Divider(height: 1, color: cardBorder),
                          SwitchListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              secondary: IconButton(
                                  icon: const Icon(Icons.edit_rounded,
                                      color: purple),
                                  tooltip: 'Edit schedule and object',
                                  onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                          builder: (_) => ResponsibilityForm(c,
                                              existing: r)))),
                              title: Text(r.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5)),
                              subtitle: Text('${r.recurrence} · ${r.time}',
                                  style: const TextStyle(
                                      color: muted, fontSize: 12)),
                              value: r.active,
                              onChanged: (value) async {
                                try {
                                  await c.change((_) => r.active = value,
                                      sync: true);
                                } catch (e) {
                                  if (context.mounted) {
                                    toast(context, errorText(e));
                                  }
                                }
                              })
                        ]
                      ])),
              ])));
}

class ResponsibilityForm extends StatefulWidget {
  final GameController c;
  final Responsibility? existing;
  const ResponsibilityForm(this.c, {this.existing, super.key});
  @override
  State<ResponsibilityForm> createState() => _ResponsibilityFormState();
}

class _ResponsibilityFormState extends State<ResponsibilityForm> {
  final name = TextEditingController(), description = TextEditingController();
  final category = TextEditingController(text: 'Home care');
  String? room;
  String object = 'desk',
      recurrence = 'Daily',
      routine = 'Anytime',
      priority = 'Normal';
  DateTime start = dateOnly(DateTime.now());
  TimeOfDay time = const TimeOfDay(hour: 9, minute: 0);
  int interval = 7;
  double objectX = .5, objectY = .5;
  bool customPlacement = false;
  final weekdays = <int>{};
  bool reminder = false, safety = false, busy = false;
  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    if (r == null) return;
    name.text = r.name;
    description.text = r.description;
    category.text = r.category;
    room = r.room;
    object = r.object;
    recurrence = r.recurrence;
    routine = r.routine;
    priority = r.priority;
    start = DateTime.tryParse(r.start) ?? start;
    interval = r.interval.clamp(1, 90);
    weekdays.addAll(r.weekdays);
    reminder = r.reminder;
    safety = r.safety;
    customPlacement = r.x != null && r.y != null;
    objectX = r.x ?? .5;
    objectY = r.y ?? .5;
    final parts = r.time.split(':');
    time =
        TimeOfDay(hour: int.parse(parts.first), minute: int.parse(parts.last));
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    category.dispose();
    super.dispose();
  }

  Widget select(String label, String value, List<String> values,
          ValueChanged<String> update) =>
      DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(labelText: label),
          isExpanded: true,
          items: values
              .map((v) => DropdownMenuItem(value: v, child: Text(v)))
              .toList(),
          onChanged: (v) => setState(() => update(v!)));

  Future<void> save() async {
    if (busy) return;
    if (name.text.trim().isEmpty ||
        room == null ||
        (recurrence == 'Weekdays' && weekdays.isEmpty)) {
      toast(context,
          'Enter a name, select a room and choose scheduled weekdays.');
      return;
    }
    setState(() => busy = true);
    try {
      await widget.c.change((g) {
        final updated = Responsibility(
            id: widget.existing?.id ?? newId(),
            name: name.text.trim(),
            description: description.text.trim(),
            category: category.text.trim(),
            room: room!,
            object: object,
            routine: routine,
            recurrence: recurrence,
            start: dayKey(start),
            weekdays: weekdays.toList(),
            interval: interval,
            time:
                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
            priority: priority,
            reminder: reminder,
            safety: safety,
            x: customPlacement ? objectX : null,
            y: customPlacement ? objectY : null,
            active: widget.existing?.active ?? true);
        final index =
            g.habits.definitions.indexWhere((r) => r.id == updated.id);
        if (index < 0) {
          g.habits.definitions.add(updated);
        } else {
          g.habits.definitions[index] = updated;
        }
      }, sync: true);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        toast(context, errorText(e));
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Create responsibility')),
      body: ScreenBody([
        PageTitle(
            widget.existing == null
                ? 'New responsibility'
                : 'Edit responsibility',
            'Customize your object, room & schedule',
            icon: Icons.edit_calendar_rounded,
            color: purple),
        GameCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              const SectionTitle('Activity details'),
              const SizedBox(height: 6),
              TextField(
                  controller: name,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 8),
              TextField(
                  controller: description,
                  maxLength: 500,
                  decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 8),
              TextField(
                  controller: category,
                  decoration: const InputDecoration(labelText: 'Category')),
            ])),
        GameCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              const SectionTitle('Room & object'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                  initialValue: room,
                  decoration: const InputDecoration(labelText: 'Room'),
                  items: [
                    for (final r in widget.c.game.rooms)
                      DropdownMenuItem(
                          value: r['id'].toString(),
                          child: Text(r['name'].toString()))
                  ],
                  onChanged: (v) => setState(() => room = v)),
              const SizedBox(height: 12),
              select('Object', object, objectKinds, (v) => object = v),
              const SizedBox(height: 6),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Choose object position in room',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  value: customPlacement,
                  onChanged: (v) => setState(() => customPlacement = v)),
              if (customPlacement) ...[
                const Text('Position along the floor axes',
                    style:
                        TextStyle(color: muted, fontWeight: FontWeight.w700)),
                Slider(
                    value: objectX,
                    min: .08,
                    max: .92,
                    activeColor: green,
                    label: 'Across room',
                    onChanged: (v) => setState(() => objectX = v)),
                Slider(
                    value: objectY,
                    min: .08,
                    max: .92,
                    activeColor: purple,
                    label: 'Into room',
                    onChanged: (v) => setState(() => objectY = v)),
              ],
            ])),
        GameCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              const SectionTitle('Schedule'),
              const SizedBox(height: 6),
              select('Routine', routine, routineNames, (v) => routine = v),
              const SizedBox(height: 12),
              select(
                  'Recurrence',
                  recurrence,
                  [
                    'Daily',
                    'Weekly',
                    'Weekdays',
                    'Interval',
                    'Once',
                    'Optional'
                  ],
                  (v) => recurrence = v),
              const SizedBox(height: 12),
              if (recurrence == 'Weekdays') ...[
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (var day = 1; day <= 7; day++)
                    FilterChip(
                        label: Text([
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun'
                        ][day - 1]),
                        selected: weekdays.contains(day),
                        onSelected: (v) => setState(() {
                              if (v) {
                                weekdays.add(day);
                              } else {
                                weekdays.remove(day);
                              }
                            })),
                ]),
                const SizedBox(height: 12)
              ],
              if (recurrence == 'Interval') ...[
                DropdownButtonFormField<int>(
                    initialValue: interval,
                    decoration:
                        const InputDecoration(labelText: 'Repeat every N days'),
                    items: [
                      for (var i = 1; i <= 90; i++)
                        DropdownMenuItem(value: i, child: Text('$i days'))
                    ],
                    onChanged: (v) => setState(() => interval = v!)),
                const SizedBox(height: 12)
              ],
              select('Priority', priority, ['Low', 'Normal', 'High'],
                  (v) => priority = v),
              const SizedBox(height: 8),
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const IconMedallion(Icons.calendar_today_rounded,
                      color: mintCard, iconColor: forest, size: 38),
                  title: const Text('Start date',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(dayKey(start)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await showDatePicker(
                        context: context,
                        initialDate: start,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100));
                    if (picked != null) setState(() => start = picked);
                  }),
              const Divider(height: 1, color: cardBorder),
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const IconMedallion(Icons.schedule_rounded,
                      color: sunCard, iconColor: forestDeep, size: 38),
                  title: const Text('Preferred time',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(time.format(context)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await showTimePicker(
                        context: context, initialTime: time);
                    if (picked != null) setState(() => time = picked);
                  }),
            ])),
        GameCard(
            child: Column(children: [
          SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const IconMedallion(Icons.notifications_active_rounded,
                  color: skyCard, iconColor: forest, size: 38),
              title: const Text('Reminder',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              value: reminder,
              onChanged: (v) => setState(() => reminder = v)),
          const Divider(height: 1, color: cardBorder),
          SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const IconMedallion(Icons.shield_rounded,
                  color: sunCard, iconColor: forestDeep, size: 38),
              title: const Text('Requires explicit safety confirmation',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              value: safety,
              onChanged: (v) => setState(() => safety = v)),
        ])),
        GameButton('Save responsibility',
            icon: Icons.save_rounded,
            color: gold,
            onPressed: busy ? null : save),
      ]));
}

class HabitRewards extends StatelessWidget {
  final GameController c;
  const HabitRewards(this.c, {super.key});
  Future<void> claim(BuildContext context, bool weekly) async {
    var earned = false;
    try {
      await c.change((g) {
        earned = weekly
            ? g.habits.weekly(g, DateTime.now())
            : g.habits.chest(g, DateTime.now());
      });
      if (earned) await c.celebrate();
      if (context.mounted) {
        toast(
            context,
            earned
                ? 'Reward collected!'
                : 'Keep making progress. Each reward can be collected once.');
      }
    } catch (e) {
      if (context.mounted) toast(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Your growing collection')),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final h = c.game.habits;
            const entries = [
              (
                'First bloom',
                'Complete 1 activity',
                Icons.local_florist_rounded
              ),
              ('Cozy fern', 'Complete 7 activities', Icons.eco_rounded),
              (
                'Miniature cottage',
                'Complete 20 activities',
                Icons.cottage_rounded
              ),
              ('Homekeeper outfit', 'Reach level 5', Icons.checkroom_rounded),
              ('Companion cat', 'Reach level 10', Icons.pets_rounded),
              ('Garden expansion', 'Reach level 15', Icons.park_rounded),
            ];
            return ScreenBody([
              const PageTitle('Rewards & album', 'Celebrate every milestone',
                  icon: Icons.redeem_rounded, color: gold),
              GameCard(
                  gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xfffff2c9), Color(0xffffdc85)]),
                  borderColor: Colors.white,
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    const GentleFloat(
                        distance: 6,
                        child: IconMedallion(Icons.redeem_rounded,
                            color: gold, iconColor: forestDeep, size: 72)),
                    const SizedBox(height: 12),
                    Text('Daily reward chest',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    const Text(
                        'Complete your selected daily responsibilities to open a chest.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: forest, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    const Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          Tag('+40 XP', color: purple, solid: true),
                          Tag('+30 coins', color: gold, solid: true),
                          Tag('+1 gem', color: green, solid: true)
                        ]),
                    const SizedBox(height: 14),
                    SizedBox(
                        width: double.infinity,
                        child: GameButton('Open daily chest',
                            icon: Icons.lock_open_rounded,
                            color: gold,
                            onPressed: () => claim(context, false))),
                  ])),
              GameCard(
                  color: lavenderCard,
                  borderColor: Colors.white,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const IconMedallion(Icons.emoji_events_rounded,
                              color: purple, iconColor: Colors.white, size: 44),
                          const SizedBox(width: 11),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text('Weekly challenge',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                const Text(
                                    'Complete 7 scheduled activities this week.',
                                    style: TextStyle(
                                        color: muted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600))
                              ]))
                        ]),
                        const SizedBox(height: 10),
                        const Wrap(spacing: 6, children: [
                          Tag('+75 XP', color: purple, solid: true),
                          Tag('+50 coins', color: gold, solid: true)
                        ]),
                        const SizedBox(height: 12),
                        SizedBox(
                            width: double.infinity,
                            child: GameButton('Collect weekly reward',
                                icon: Icons.card_giftcard_rounded,
                                color: purple,
                                compact: true,
                                onPressed: () => claim(context, true))),
                      ])),
              SectionTitle(
                  'Collectible album (${h.collectibles.length}/${entries.length})'),
              GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.05,
                  children: [
                    for (final (item, requirement, icon) in entries)
                      Builder(builder: (_) {
                        final owned = h.collectibles.contains(item);
                        return GameCard(
                            color: owned ? mintCard : Colors.white,
                            borderColor: owned ? green : cardBorder,
                            padding: const EdgeInsets.all(11),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconMedallion(
                                      owned ? icon : Icons.lock_rounded,
                                      color: owned
                                          ? gold
                                          : const Color(0xffe4e8e1),
                                      iconColor: owned ? forestDeep : muted,
                                      size: 48),
                                  const SizedBox(height: 8),
                                  Text(item,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13.5,
                                          color: ink)),
                                  const SizedBox(height: 3),
                                  Text(owned ? 'Collected!' : requirement,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: owned ? green : muted))
                                ]));
                      })
                  ]),
              GameButton('Collect album completion reward',
                  icon: Icons.auto_awesome_rounded,
                  color: gold, onPressed: () async {
                try {
                  await c.change((g) {
                    if (g.habits.collectibles.length >= 6 &&
                        g.habits.bonuses.add('album')) {
                      g.reward(100, 100);
                      g.gems += 5;
                    }
                  });
                } catch (e) {
                  if (context.mounted) toast(context, errorText(e));
                }
              }),
            ]);
          }));
}

class HabitStatistics extends StatelessWidget {
  final GameController c;
  const HabitStatistics(this.c, {super.key});
  @override
  Widget build(BuildContext context) {
    final h = c.game.habits, now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day - now.weekday + 1);
    final monthStart = DateTime(now.year, now.month);
    final activeDays = h.history
        .where(
            (e) => e['date'].toString().startsWith(dayKey(now).substring(0, 7)))
        .map((e) => e['date'])
        .toSet()
        .length;
    final missed = h.missed(now).take(5).toList();
    final pending =
        h.scheduled(c.game, now).where((r) => !h.done(r, now)).toList();
    return Scaffold(
        appBar: AppBar(title: const Text('Every step counts')),
        body: ScreenBody([
          PageTitle('Habit statistics', 'Track your steady home progress',
              icon: Icons.bar_chart_rounded, color: purple),
          GameCard(
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xffe1f7cb), Color(0xffc9ecb6)]),
              borderColor: Colors.white,
              child: Row(children: [
                const IconMedallion(Icons.stars_rounded,
                    color: gold, iconColor: forestDeep, size: 50),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(
                          'Level ${c.game.level} · ${levelTitle(c.game.level)}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text('${h.history.length} real-life activities completed',
                          style: const TextStyle(
                              color: forest,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5))
                    ]))
              ])),
          Stats([
            (
              '${(h.completionRate(now, now) * 100).round()}%',
              'Today',
              Icons.today_rounded,
              green
            ),
            (
              '${(h.completionRate(weekStart, now) * 100).round()}%',
              'This week',
              Icons.date_range_rounded,
              purple
            ),
            (
              '${(h.completionRate(monthStart, now) * 100).round()}%',
              'This month',
              Icons.calendar_month_rounded,
              coral
            )
          ]),
          GameCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SectionTitle('Last 7 days'),
                const Text('Bars show completed activities, up to 10 per day.',
                    style: TextStyle(color: muted, fontSize: 11.5)),
                const SizedBox(height: 12),
                for (var i = 6; i >= 0; i--)
                  Builder(builder: (_) {
                    final date = DateTime(now.year, now.month, now.day - i);
                    final total = h.history
                        .where((e) => e['date'] == dayKey(date))
                        .length;
                    return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(children: [
                          SizedBox(
                              width: 88,
                              child: Text(dayKey(date).substring(5),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: forest))),
                          Expanded(
                              child: Progress((total / 10).clamp(0, 1),
                                  color: total > 0 ? green : muted,
                                  height: 13)),
                          const SizedBox(width: 8),
                          SizedBox(
                              width: 24,
                              child: Text('$total',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900, color: ink)))
                        ]));
                  }),
                const SizedBox(height: 4),
                const Text(
                    'Completion rates use the daily schedules saved on days you opened HomeVerse.',
                    style: TextStyle(color: muted, fontSize: 11))
              ])),
          const SectionTitle('Routine milestones'),
          Row(children: [
            for (final (i, routine) in routineNames.take(3).indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                  child: GameCard(
                      padding: const EdgeInsets.all(10),
                      color: i == 0
                          ? sunCard
                          : i == 1
                              ? lavenderCard
                              : mintCard,
                      child: Column(children: [
                        Text(
                            '${h.bonuses.where((k) => k.endsWith(':routine:$routine')).length}',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: forest)),
                        const SizedBox(height: 2),
                        Text(routine,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: ink))
                      ])))
            ]
          ]),
          GameCard(
              color: skyCard,
              child: Row(children: [
                const IconMedallion(Icons.local_fire_department_rounded,
                    color: coral, iconColor: Colors.white, size: 42),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('This month',
                          style: TextStyle(
                              fontWeight: FontWeight.w900, color: ink)),
                      Text('$activeDays active days logged',
                          style: const TextStyle(
                              color: forest, fontWeight: FontWeight.w700))
                    ]))
              ])),
          const SectionTitle('Activities to revisit'),
          if (missed.isEmpty && pending.isEmpty)
            const EmptyState(
                'All caught up!', 'No missed or pending activities right now.',
                icon: Icons.check_circle_rounded)
          else
            GameCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  for (final entry in missed)
                    Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [
                          const Icon(Icons.replay_rounded,
                              color: coral, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(entry.$1,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800))),
                          Tag('${entry.$2}x', color: coral)
                        ])),
                  for (final r in pending)
                    Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [
                          const Icon(Icons.radio_button_unchecked_rounded,
                              color: purple, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(r.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)))
                        ])),
                  const SizedBox(height: 8),
                  const Text(
                      'Resume whenever you are ready. Your earned rewards stay with you.',
                      style: TextStyle(
                          color: muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600))
                ])),
        ]));
  }
}

class HabitReminderSettings extends StatelessWidget {
  final GameController c;
  const HabitReminderSettings(this.c, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Routine reminders')),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) => ScreenBody([
                const PageTitle(
                    'Routine reminders', 'Gentle nudges & quiet hours',
                    icon: Icons.notifications_active_rounded, color: purple),
                const GameCard(
                    color: skyCard,
                    child: Row(children: [
                      IconMedallion(Icons.bedtime_rounded,
                          color: purple, iconColor: Colors.white, size: 42),
                      SizedBox(width: 11),
                      Expanded(
                          child: Text(
                              'Enable notifications in Settings. Browser reminders appear in the app while it is open.',
                              style: TextStyle(
                                  color: forest,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600)))
                    ])),
                GameCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      const SectionTitle('Quiet hours'),
                      const SizedBox(height: 6),
                      Row(children: [
                        for (final start in [true, false]) ...[
                          if (!start) const SizedBox(width: 10),
                          Expanded(
                              child: DropdownButtonFormField<int>(
                                  initialValue: start
                                      ? c.game.habits.quietStart
                                      : c.game.habits.quietEnd,
                                  decoration: InputDecoration(
                                      labelText: start ? 'Begin' : 'End'),
                                  items: [
                                    for (var i = 0; i < 24; i++)
                                      DropdownMenuItem(
                                          value: i,
                                          child: Text(
                                              '${i.toString().padLeft(2, '0')}:00'))
                                  ],
                                  onChanged: (v) async {
                                    try {
                                      await c.change((g) {
                                        if (start) {
                                          g.habits.quietStart = v!;
                                        } else {
                                          g.habits.quietEnd = v!;
                                        }
                                      }, sync: true);
                                    } catch (e) {
                                      if (context.mounted) {
                                        toast(context, errorText(e));
                                      }
                                    }
                                  }))
                        ]
                      ]),
                    ])),
                const SectionTitle('Activity reminders'),
                if (c.game.habits.definitions.isEmpty)
                  const EmptyState('No activities yet',
                      'Add responsibilities to toggle reminders here.',
                      icon: Icons.notifications_off_rounded)
                else
                  GameCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: Column(children: [
                        for (final (idx, r)
                            in c.game.habits.definitions.indexed) ...[
                          if (idx > 0)
                            const Divider(height: 1, color: cardBorder),
                          SwitchListTile(
                              secondary: IconMedallion(objectIcon(r.object),
                                  color: r.reminder ? mintCard : cream,
                                  iconColor: forest,
                                  size: 38),
                              title: Text(r.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              subtitle: Text(r.time,
                                  style: const TextStyle(
                                      color: muted, fontSize: 12)),
                              value: r.reminder,
                              onChanged: (v) async {
                                try {
                                  await c.change((_) => r.reminder = v,
                                      sync: true);
                                } catch (e) {
                                  if (context.mounted) {
                                    toast(context, errorText(e));
                                  }
                                }
                              })
                        ]
                      ])),
              ])));
}
