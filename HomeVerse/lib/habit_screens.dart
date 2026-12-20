import 'dart:async';
import 'package:flutter/material.dart';
import 'game.dart';
import 'habits.dart';
import 'services.dart';
import 'theme.dart';

Future<void> objectDetails(
    BuildContext context, GameController c, Responsibility r) async {
  final h = c.game.habits;
  final now = DateTime.now();
  final due = r.due(now) || r.recurrence == 'Optional';
  final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
              title: Text(r.name),
              content: SingleChildScrollView(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Icon(objectIcon(r.object), size: 52, color: forest),
                    Text('Current state · ${h.state(r, now)}'),
                    if (r.description.isNotEmpty) Text(r.description),
                    const SizedBox(height: 12),
                    Text(r.safety
                        ? 'Explicitly confirm only after checking the actual object. HomeVerse is a reminder tool, not a home safety monitoring system. Your confirmation records your observation.'
                        : 'Complete this activity in your real home, then confirm here.'),
                    const SizedBox(height: 8),
                    if (!due)
                      const Text(
                          'This activity is outside its scheduled day. Its next confirmation will be available when due.'),
                    Text(h.done(r, now)
                        ? 'Reward already collected for this occurrence.'
                        : '+${r.xp} XP · +${r.coins} coins'),
                  ])),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close')),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, 'unknown'),
                    child: const Text('Unknown')),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, 'na'),
                    child: const Text('Not applicable')),
                if (due)
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, 'confirmed'),
                      child: Text(r.safety
                          ? 'I checked and confirm'
                          : 'I completed this in real life')),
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
      'bed' || 'pillows' => Icons.bed,
      'lamp' => Icons.lightbulb,
      'plant' || 'garden' => Icons.local_florist,
      'bin' => Icons.delete,
      'sink' || 'utensils' => Icons.soup_kitchen,
      'tap' => Icons.water_drop,
      'door' => Icons.door_front_door,
      'window' || 'curtains' => Icons.window,
      'charger' => Icons.power,
      'iron' => Icons.iron,
      'washer' => Icons.local_laundry_service,
      'fridge' => Icons.kitchen,
      'cooker' => Icons.microwave,
      'tv' || 'computer' => Icons.desktop_windows,
      'books' || 'study' => Icons.menu_book,
      'clothes' => Icons.checkroom,
      'sofa' || 'cushions' => Icons.weekend,
      'bag' => Icons.backpack,
      _ => Icons.cleaning_services,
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
        return ScreenBody([
          const PageTitle('Your daily rhythm', 'Better Habits, Better Life.',
              icon: Icons.wb_sunny),
          GameCard(
              color: const Color(0xffd7efc6),
              child: Column(children: [
                Text('$done / ${tasks.length} responsibilities completed',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Progress(tasks.isEmpty ? 0 : done / tasks.length),
                Text(
                    '+${h.earned('xp', now)} XP · +${h.earned('coins', now)} coins today'),
                Text(levelTitle(g.level)),
              ])),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final routine in ['All', ...routineNames])
              ChoiceChip(
                  label: Text(routine),
                  selected: filter == routine,
                  onSelected: (_) => setState(() => filter = routine)),
          ]),
          for (final routine in routineNames.take(3))
            Builder(builder: (_) {
              final selected =
                  tasks.where((r) => r.routine == routine).toList();
              return Text(
                  '$routine · ${selected.where((r) => h.done(r, now)).length}/${selected.length}',
                  style: const TextStyle(
                      color: forest, fontWeight: FontWeight.w700));
            }),
          if (tasks.isEmpty)
            const GameCard(
                child: Text(
                    'Choose the responsibilities and objects that exist in your home to begin.')),
          if (filter == 'Leaving home')
            const GameCard(
                child: Text(
                    'Confirm each observation after checking your real home. HomeVerse is a reminder tool, not a home safety monitoring system.')),
          for (final r in [...tasks, ...optional]
              .where((r) => filter == 'All' || r.routine == filter))
            GameCard(
                onTap: () => objectDetails(context, c, r),
                child: Row(children: [
                  Icon(objectIcon(r.object),
                      color: h.state(r, now) == 'confirmed' ? green : coral),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(r.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        Text(
                            '${g.roomName(r.room)} · ${r.time} · ${h.state(r, now)}',
                            style: const TextStyle(color: muted, fontSize: 12)),
                      ])),
                  Icon(
                      h.state(r, now) == 'confirmed'
                          ? Icons.check_circle
                          : Icons.touch_app,
                      color: forest),
                ])),
          GameButton('Choose household responsibilities',
              icon: Icons.tune, onPressed: () => open(ResponsibilitySetup(c))),
          GameButton('Create custom responsibility',
              icon: Icons.add, onPressed: () => open(ResponsibilityForm(c))),
          GameButton('Album, rewards & weekly challenge',
              icon: Icons.auto_awesome,
              color: gold,
              onPressed: () => open(HabitRewards(c))),
          GameButton('Habit statistics',
              icon: Icons.bar_chart, onPressed: () => open(HabitStatistics(c))),
          GameButton('Routine reminders & quiet hours',
              icon: Icons.notifications_active,
              onPressed: () => open(HabitReminderSettings(c))),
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
                const Text(
                    'Select only activities relevant to your real home. Responsibility objects are free. Plant care starts every 7 days. Adjust it for your plant using a custom responsibility.'),
                for (final room in c.game.rooms) ...[
                  SectionTitle(room['name'].toString()),
                  for (final suggestion in roomSuggestions(room))
                    Builder(builder: (_) {
                      final existing = c.game.habits.definitions
                          .where((r) => r.id == suggestion.id)
                          .firstOrNull;
                      return SwitchListTile(
                          title: Text(suggestion.name),
                          subtitle: Text(
                              '${suggestion.routine} · ${suggestion.recurrence}'),
                          secondary: Icon(objectIcon(suggestion.object),
                              color: forest),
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
                              if (context.mounted) toast(context, errorText(e));
                            }
                          });
                    }),
                ],
                const SectionTitle('Selected & custom activities'),
                for (final r in c.game.habits.definitions)
                  SwitchListTile(
                      secondary: IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Edit schedule and object',
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) =>
                                      ResponsibilityForm(c, existing: r)))),
                      title: Text(r.name),
                      subtitle: Text('${r.recurrence} · ${r.time}'),
                      value: r.active,
                      onChanged: (value) async {
                        try {
                          await c.change((_) => r.active = value, sync: true);
                        } catch (e) {
                          if (context.mounted) toast(context, errorText(e));
                        }
                      }),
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
        TextField(
            controller: name,
            maxLength: 80,
            decoration: const InputDecoration(labelText: 'Name')),
        TextField(
            controller: description,
            maxLength: 500,
            decoration: const InputDecoration(labelText: 'Description')),
        TextField(
            controller: category,
            decoration: const InputDecoration(labelText: 'Category')),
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
        select('Object', object, objectKinds, (v) => object = v),
        SwitchListTile(
            title: const Text('Choose object position in room'),
            value: customPlacement,
            onChanged: (v) => setState(() => customPlacement = v)),
        if (customPlacement) ...[
          const Text('Position along the floor axes'),
          Slider(
              value: objectX,
              min: .08,
              max: .92,
              label: 'Across room',
              onChanged: (v) => setState(() => objectX = v)),
          Slider(
              value: objectY,
              min: .08,
              max: .92,
              label: 'Into room',
              onChanged: (v) => setState(() => objectY = v)),
        ],
        select('Routine', routine, routineNames, (v) => routine = v),
        select(
            'Recurrence',
            recurrence,
            ['Daily', 'Weekly', 'Weekdays', 'Interval', 'Once', 'Optional'],
            (v) => recurrence = v),
        TextButton(
            onPressed: () async {
              final picked = await showDatePicker(
                  context: context,
                  initialDate: start,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100));
              if (picked != null) setState(() => start = picked);
            },
            child: Text('Start date · ${dayKey(start)}')),
        if (recurrence == 'Weekdays')
          Wrap(spacing: 6, children: [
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
        if (recurrence == 'Interval')
          DropdownButtonFormField<int>(
              initialValue: interval,
              decoration:
                  const InputDecoration(labelText: 'Repeat every N days'),
              items: [
                for (var i = 1; i <= 90; i++)
                  DropdownMenuItem(value: i, child: Text('$i days'))
              ],
              onChanged: (v) => setState(() => interval = v!)),
        select('Priority', priority, ['Low', 'Normal', 'High'],
            (v) => priority = v),
        TextButton(
            onPressed: () async {
              final picked =
                  await showTimePicker(context: context, initialTime: time);
              if (picked != null) setState(() => time = picked);
            },
            child: Text('Preferred time · ${time.format(context)}')),
        SwitchListTile(
            title: const Text('Reminder'),
            value: reminder,
            onChanged: (v) => setState(() => reminder = v)),
        SwitchListTile(
            title: const Text('Requires explicit safety confirmation'),
            value: safety,
            onChanged: (v) => setState(() => safety = v)),
        GameButton('Save responsibility', onPressed: busy ? null : save),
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
          builder: (context, _) => ScreenBody([
                const Icon(Icons.redeem, size: 90, color: gold),
                const Text(
                    'Complete your selected daily responsibilities to open a chest. Earn 40 XP, 30 coins and 1 gem.'),
                GameButton('Open daily chest',
                    color: gold, onPressed: () => claim(context, false)),
                const SectionTitle('Weekly challenge'),
                const Text(
                    'Complete 7 scheduled activities this calendar week for 75 XP and 50 coins.'),
                GameButton('Collect weekly reward',
                    onPressed: () => claim(context, true)),
                const SectionTitle('Collectible album'),
                for (final (item, requirement) in [
                  ('First bloom', 'Complete 1 activity'),
                  ('Cozy fern', 'Complete 7 activities'),
                  ('Miniature cottage', 'Complete 20 activities'),
                  ('Homekeeper outfit', 'Reach level 5'),
                  ('Companion cat', 'Reach level 10'),
                  ('Garden expansion', 'Reach level 15'),
                ])
                  GameCard(
                      child: ListTile(
                          leading: Icon(
                              c.game.habits.collectibles.contains(item)
                                  ? Icons.auto_awesome
                                  : Icons.lock,
                              color: forest),
                          title: Text(item),
                          subtitle: Text(
                              c.game.habits.collectibles.contains(item)
                                  ? 'Collected'
                                  : requirement))),
                GameButton('Collect album completion reward',
                    onPressed: () async {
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
              ])));
}

class HabitStatistics extends StatelessWidget {
  final GameController c;
  const HabitStatistics(this.c, {super.key});
  @override
  Widget build(BuildContext context) {
    final h = c.game.habits, now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day - now.weekday + 1);
    final monthStart = DateTime(now.year, now.month);
    return Scaffold(
        appBar: AppBar(title: const Text('Every step counts')),
        body: ScreenBody([
          Text('Level ${c.game.level} · ${levelTitle(c.game.level)}'),
          Text('${h.history.length} real-life activities completed'),
          Text('Today · ${(h.completionRate(now, now) * 100).round()}%'),
          Text(
              'This week · ${(h.completionRate(weekStart, now) * 100).round()}%'),
          Text(
              'This month · ${(h.completionRate(monthStart, now) * 100).round()}%'),
          const Text(
              'Completion rates use the daily schedules saved on days you opened HomeVerse.'),
          const SectionTitle('Last 7 days'),
          for (var i = 6; i >= 0; i--)
            Builder(builder: (_) {
              final date = DateTime(now.year, now.month, now.day - i);
              final total =
                  h.history.where((e) => e['date'] == dayKey(date)).length;
              return Row(children: [
                SizedBox(width: 95, child: Text(dayKey(date))),
                Expanded(
                    child: LinearProgressIndicator(
                        value: (total / 10).clamp(0, 1),
                        minHeight: 14,
                        color: green)),
                SizedBox(width: 35, child: Text(' $total'))
              ]);
            }),
          const Text('Bars show completed activities, up to 10 per day.'),
          const SectionTitle('Routine milestones'),
          for (final routine in routineNames.take(3))
            Text(
                '$routine · ${h.bonuses.where((k) => k.endsWith(':routine:$routine')).length} routines completed'),
          const SectionTitle('This month'),
          Text(
              '${h.history.where((e) => e['date'].toString().startsWith(dayKey(now).substring(0, 7))).map((e) => e['date']).toSet().length} active days'),
          const SectionTitle('Activities to revisit'),
          for (final entry in h.missed(now).take(5))
            Text('${entry.$1} · ${entry.$2} previous occurrences'),
          for (final r
              in h.scheduled(c.game, now).where((r) => !h.done(r, now)))
            Text(r.name),
          const Text(
              'Resume whenever you are ready. Your earned rewards stay with you.'),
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
                const Text(
                    'Enable notifications in Settings. Browser reminders appear in the app while it is open.'),
                for (final start in [true, false])
                  DropdownButtonFormField<int>(
                      initialValue: start
                          ? c.game.habits.quietStart
                          : c.game.habits.quietEnd,
                      decoration: InputDecoration(
                          labelText:
                              start ? 'Quiet hours begin' : 'Quiet hours end'),
                      items: [
                        for (var i = 0; i < 24; i++)
                          DropdownMenuItem(
                              value: i,
                              child: Text('${i.toString().padLeft(2, '0')}:00'))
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
                          if (context.mounted) toast(context, errorText(e));
                        }
                      }),
                for (final r in c.game.habits.definitions)
                  SwitchListTile(
                      title: Text(r.name),
                      subtitle: Text(r.time),
                      value: r.reminder,
                      onChanged: (v) async {
                        try {
                          await c.change((_) => r.reminder = v, sync: true);
                        } catch (e) {
                          if (context.mounted) toast(context, errorText(e));
                        }
                      }),
              ])));
}
