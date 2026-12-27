import 'album_art.dart';
import 'studio.dart';
import 'calendar_screen.dart' show CalendarPreview;
import 'adventure.dart' show dayGreeting;
import 'life_progress.dart' show objectPrompt;
import 'play.dart';
import 'life_gifts_screen.dart';
import 'arcade_screen.dart';
import 'world.dart' show HabitObjectSprite;
import 'package:flutter/material.dart';
import 'game.dart';
import 'collection_screen.dart';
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
  final safety = r.requiresCheck;
  final record = h.history.where((e) => e['key'] == h.key(r, now)).firstOrNull;
  final observed =
      DateTime.tryParse(record?['confirmedAt']?.toString() ?? '')?.toLocal();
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
                    Center(
                        child: SizedBox(
                            height: 90,
                            width: 120,
                            child: HabitObjectSprite(r, state))),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      Tag('Status · ${_stateLabel(state)}',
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
                    if (observed != null && confirmed)
                      Text(
                          'You confirmed at ${TimeOfDay.fromDateTime(observed).format(context)}'),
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
                            color: safety ? sunCard : mintCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: (safety ? gold : green)
                                    .withValues(alpha: .45))),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                  safety
                                      ? Icons.shield_rounded
                                      : Icons.info_rounded,
                                  color: safety ? goldDeep : forest,
                                  size: 19),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(
                                      safety
                                          ? 'Explicitly confirm only after checking the actual object. HomeVerse is a reminder tool, not a home safety monitoring system. Your confirmation records your observation.'
                                          : objectPrompt(r),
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
                              safety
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
  if (choice == null || !context.mounted) return;
  if (dayKey() != dayKey(now)) {
    toast(context, 'A new day has started. Check again for today.');
    return;
  }
  await _saveAction(context, c, r, choice, now);
}

Future<void> _saveAction(BuildContext context, GameController c,
    Responsibility r, String choice, DateTime now) async {
  final later = now.add(const Duration(minutes: 15));
  if (choice == 'later' && dayKey(later) != dayKey(now)) {
    toast(context, 'Less than 15 minutes left today.');
    return;
  }
  var earned = false;
  try {
    await c.change((g) {
      if (dayKey() != dayKey(now)) {
        throw StateError('Today changed. Please try again.');
      }
      if (choice == 'later') {
        g.habits.mark(r, 'unknown', now);
        g.habits.deferred[g.habits.key(r, now)] = later.toIso8601String();
      } else if (choice == 'confirmed') {
        earned = g.habits.complete(g, r, DateTime.now());
      } else {
        g.habits.mark(r, choice, DateTime.now());
      }
    }, sync: true);
    if (earned) await c.celebrate();
    if (context.mounted) {
      if (earned) {
        burst(context, 'Nice work!  +${r.xp} XP   +${r.coins} coins',
            cat: c.game.catFollows);
      } else {
        toast(
            context,
            switch (choice) {
              'later' => 'Back on Today in 15 minutes.',
              'skipped' => 'Skipped for today.',
              'na' => 'Marked not applicable today.',
              _ => 'Your observation was saved.'
            });
      }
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
  final String? initialRoutine;
  const HabitDashboard(this.c, {this.initialRoutine, super.key});
  @override
  State<HabitDashboard> createState() => _HabitDashboardState();
}

class _HabitDashboardState extends State<HabitDashboard>
    with WidgetsBindingObserver {
  bool expanded = false, completed = false, paused = false, safetyOnly = false;
  late String? manual = widget.initialRoutine;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  Future<void> update(void Function(GameState) edit) async {
    try {
      await widget.c.change(edit, sync: true);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  void open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.c,
      builder: (context, _) {
        final c = widget.c, g = c.game, h = g.habits, now = DateTime.now();
        final routine = manual ?? routineAt(now);
        final mode = h.modeAt(now);
        final (count, target) = h.goal(g, now);
        final all = [
          ...h.scheduled(g, now),
          ...h.definitions.where((r) =>
              r.active &&
              r.recurrence == 'Optional' &&
              g.roomById(r.room) != null)
        ];
        bool waiting(Responsibility r) =>
            h.deferred.containsKey(h.key(r, now)) &&
            (h.reminderTime(r, now)?.isAfter(now) ?? false);
        final pending = <Responsibility>[],
            later = <Responsibility>[],
            done = <Responsibility>[];
        for (final r in all) {
          if (safetyOnly && !r.requiresCheck) continue;
          if (h.state(r, now) == 'confirmed') {
            done.add(r);
          } else if (waiting(r) ||
              ['skipped', 'na'].contains(h.state(r, now))) {
            later.add(r);
          } else {
            pending.add(r);
          }
        }
        int rank(Responsibility r) {
          if (h.deferred.containsKey(h.key(r, now))) return -1;
          final first = switch (mode) {
            'Busy' => r.requiresCheck || r.priority == 'High',
            'Rest' => r.priority == 'Low',
            'Away' => r.requiresCheck,
            _ => true
          };
          return (first ? 0 : 50) +
              (r.recurrence == 'Optional' ? 20 : 0) +
              (r.routine == routine
                  ? 0
                  : r.routine == 'Anytime'
                      ? 5
                      : 10) +
              (r.requiresCheck
                  ? 0
                  : r.priority == 'High'
                      ? 1
                      : r.priority == 'Low'
                          ? 3
                          : 2);
        }

        pending.sort((a, b) {
          final order = rank(a).compareTo(rank(b));
          return order != 0 ? order : a.time.compareTo(b.time);
        });
        Widget task(Responsibility r) {
          final st = h.state(r, now);
          final checked = st == 'confirmed';
          return GameCard(
              color: checked ? mintCard : cream,
              borderColor: checked ? lime : gold,
              radius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              onTap: () => objectDetails(context, c, r),
              child: Row(children: [
                SizedBox.square(dimension: 42, child: HabitObjectSprite(r, st)),
                const SizedBox(width: 8),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(r.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: ink)),
                      Text(
                          '${g.roomName(r.room)} · ${waiting(r) ? TimeOfDay.fromDateTime(h.reminderTime(r, now)!).format(context) : r.time}',
                          style: const TextStyle(color: muted, fontSize: 12)),
                      if (st != 'unknown' || waiting(r))
                        Text(waiting(r) ? 'LATER' : _stateLabel(st),
                            style:
                                TextStyle(fontSize: 11, color: _stateColor(st)))
                    ])),
                if (checked)
                  const Icon(Icons.verified_rounded, color: green)
                else ...[
                  FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xffb95300),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10)),
                      onPressed: () => r.requiresCheck || st != 'unknown'
                          ? objectDetails(context, c, r)
                          : _saveAction(context, c, r, 'confirmed', now),
                      child: Text(r.requiresCheck
                          ? 'Check'
                          : st != 'unknown'
                              ? 'View'
                              : 'Done')),
                  PopupMenuButton<String>(
                      tooltip: 'More task actions',
                      onSelected: (value) =>
                          _saveAction(context, c, r, value, now),
                      itemBuilder: (_) => const [
                            PopupMenuItem(
                                value: 'later', child: Text('Remind Later')),
                            PopupMenuItem(
                                value: 'skipped', child: Text('Skip Today')),
                            PopupMenuItem(
                                value: 'na', child: Text('Not applicable'))
                          ])
                ]
              ]));
        }

        Widget toggle(String label, bool shown, VoidCallback tap) =>
            TextButton.icon(
                onPressed: tap,
                icon: Icon(shown ? Icons.expand_less : Icons.expand_more),
                label: Text(label));
        return ScreenBody([
          GameHeading(
              'Daily Missions',
              'Level ${g.level}   /   ${g.streak} day streak',
              'habit_avatar_green'),
          Row(children: [
            Expanded(
                child: GameButton('Manage Routines',
                    compact: true,
                    color: green,
                    onPressed: () => open(ResponsibilitySetup(c)))),
            const SizedBox(width: 8),
            Expanded(
                child: GameButton('Daily Rewards',
                    compact: true,
                    color: gold,
                    onPressed: () => open(HabitRewards(c))))
          ]),
          GameCard(
              color: sunCard,
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          Text(dayGreeting(now),
                              style: Theme.of(context).textTheme.titleMedium),
                          PopupMenuButton<String>(
                              tooltip: 'Select routine',
                              onSelected: (v) => setState(() {
                                    manual = v == 'Automatic' ? null : v;
                                    expanded = false;
                                  }),
                              itemBuilder: (_) => [
                                    for (final v in [
                                      'Automatic',
                                      ...routineNames
                                    ])
                                      CheckedPopupMenuItem(
                                          value: v,
                                          checked: v == (manual ?? 'Automatic'),
                                          child: Text(v))
                                  ],
                              child: Chip(
                                  label: Text(
                                      '${manual == null ? "Auto · " : ""}$routine'),
                                  avatar: const Icon(Icons.schedule, size: 18)))
                        ]),
                    Wrap(spacing: 5, children: [
                      for (final m in dayModes)
                        ChoiceChip(
                            label: Text(m),
                            showCheckmark: false,
                            selected: mode == m,
                            onSelected: (_) =>
                                update((g) => g.habits.setMode(m, now)))
                    ]),
                    Text(
                        switch (mode) {
                          'Busy' => 'High priority and safety checks first',
                          'Rest' => 'Low priority activities first',
                          'Away' =>
                            'Safety checks first · Confirm only in person',
                          _ => 'Current routine first'
                        },
                        style: const TextStyle(color: muted, fontSize: 12)),
                    Row(children: [
                      Expanded(
                          child: Text('Goal $count / $target',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800))),
                      PopupMenuButton<int>(
                          tooltip: 'Daily goal',
                          onSelected: (n) => update((g) => g.dailyTarget = n),
                          itemBuilder: (_) => [
                                for (int n = 0;
                                    n <=
                                        h.scheduled(g, now).length.clamp(1, 99);
                                    n++)
                                  CheckedPopupMenuItem(
                                      value: n,
                                      checked: n == g.dailyTarget,
                                      child: Text(n == 0
                                          ? 'All scheduled'
                                          : n == 1
                                              ? '1 activity'
                                              : '$n activities'))
                              ],
                          child: Chip(
                              label: Text(g.dailyTarget == 0
                                  ? 'All scheduled'
                                  : 'Target: ${g.dailyTarget}'),
                              avatar: const Icon(Icons.edit, size: 16)))
                    ]),
                    Progress(target == 0 ? 0 : (count / target).clamp(0, 1),
                        height: 8)
                  ])),
          if (g.dailyEnabled.contains('Leaving home') &&
              mode != 'Away' &&
              g.leavingAnsweredDay != dayKey(now) &&
              h.scheduled(g, now).any((r) =>
                  r.routine == 'Leaving home' &&
                  h.reminderTime(r, now) != null))
            GameCard(
                color: sunCard,
                child: Column(children: [
                  Text(GameState.dailyGroups['Leaving home']!.message),
                  Wrap(children: [
                    for (final yes in [true, false])
                      TextButton(
                          onPressed: () async {
                            await update((g) => g.answerLeaving(yes, now));
                            if (mounted && yes) {
                              setState(() {
                                manual = 'Leaving home';
                                safetyOnly = false;
                              });
                            }
                          },
                          child: Text(yes ? 'Yes' : 'No'))
                  ])
                ])),
          Wrap(spacing: 8, children: [
            FilterChip(
                selected: safetyOnly,
                label: const Text('Safety checks'),
                avatar: const Icon(Icons.shield_outlined, size: 17),
                onSelected: (v) => setState(() {
                      safetyOnly = v;
                      expanded = false;
                    })),
            TextButton.icon(
                onPressed: () => open(ResponsibilityForm(c)),
                icon: const Icon(Icons.add),
                label: const Text('Custom task'))
          ]),
          if (all.isEmpty)
            const Text('Choose activities in Manage Routines to get started.')
          else if (pending.isEmpty)
            Text(safetyOnly
                ? 'No pending safety checks'
                : 'No pending activities'),
          for (final r in pending.take(expanded ? pending.length : 3)) task(r),
          if (pending.length > 3)
            toggle(expanded ? 'Show fewer' : 'Show ${pending.length - 3} more',
                expanded, () => setState(() => expanded = !expanded)),
          if (later.isNotEmpty)
            toggle('Later & skipped (${later.length})', paused,
                () => setState(() => paused = !paused)),
          if (paused)
            for (final r in later) task(r),
          if (done.isNotEmpty)
            toggle('Completed (${done.length})', completed,
                () => setState(() => completed = !completed)),
          if (completed)
            for (final r in done) task(r),
          CalendarPreview(c, now),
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
        ], scenic: true);
      });
}

class ResponsibilitySetup extends StatelessWidget {
  final GameController c;
  const ResponsibilitySetup(this.c, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Choose activities'), actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('Done'))
      ]),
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
                                  secondary: SizedBox.square(
                                      dimension: 46,
                                      child: HabitObjectSprite(
                                          existing ?? suggestion,
                                          existing == null || !existing.active
                                              ? 'na'
                                              : c.game.habits.state(
                                                  existing, DateTime.now()))),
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
  final bool embedded;
  const HabitRewards(this.c, {super.key, this.embedded = false});
  Future<void> claim(BuildContext context) async {
    var earned = false;
    try {
      await c.change((g) {
        earned = g.habits.weekly(g, DateTime.now());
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
      appBar: embedded
          ? null
          : AppBar(title: const Text('Your growing collection')),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final h = c.game.habits;
            const entries = Treasure.values;
            final (weeklyCount, weekKey, gift) =
                h.weeklyProgress(DateTime.now());
            final weeklyClaimed = h.bonuses.contains(weekKey);
            return ScreenBody([
              SectionTitle('Collectible albums',
                  action: 'Top 3',
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => Studio(c)))),
              AlbumShelf(
                  c.game,
                  (i) => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => Studio(c, initialBook: i)))),
              FilledButton.icon(
                  onPressed: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => Studio(c))),
                  icon: const Icon(Icons.redeem),
                  label: const Text('Gift inbox & rankings')),
              DailyTreasure(c),
              LifeGiftPreview(c),
              ArcadeBanner(c),
              if (c.game.earned(Treasure.cat)) PetPlay(c),
              if (c.game.level >= 50)
                const ListTile(
                    leading: Icon(Icons.emoji_events, color: goldDeep),
                    title: Text('Golden home trophy')),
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
                                Text(
                                    '$weeklyCount/7 activities this week - ${itemById(gift).name}',
                                    style: TextStyle(
                                        color: muted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600))
                              ]))
                        ]),
                        const SizedBox(height: 10),
                        Progress(weeklyCount / 7, color: purple),
                        const SizedBox(height: 10),
                        const Wrap(spacing: 6, children: [
                          Tag('+75 XP', color: purple, solid: true),
                          Tag('+50 coins', color: gold, solid: true)
                        ]),
                        const SizedBox(height: 12),
                        SizedBox(
                            width: double.infinity,
                            child: GameButton(
                                weeklyClaimed
                                    ? 'Collected this week'
                                    : 'Collect weekly reward',
                                icon: Icons.card_giftcard_rounded,
                                color: purple,
                                compact: true,
                                onPressed: weeklyClaimed || weeklyCount < 7
                                    ? null
                                    : () => claim(context))),
                      ])),
              SectionTitle(
                  'Classic collection (${entries.where((t) => h.collectibles.contains(t.title)).length}/${entries.length})'),
              GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 185 *
                      MediaQuery.textScalerOf(context).scale(14).clamp(14, 28) /
                      14,
                  children: [
                    for (final item in entries) CollectionTile(c, item)
                  ]),
              GameButton(
                  h.bonuses.contains('album')
                      ? 'Original six reward collected'
                      : 'Claim original six reward',
                  icon: Icons.auto_awesome_rounded,
                  color: gold,
                  onPressed: h.bonuses.contains('album') ||
                          !entries
                              .take(6)
                              .every((t) => h.collectibles.contains(t.title))
                      ? null
                      : () async {
                          try {
                            bool won = false;
                            await c.change((g) {
                              if (entries.take(6).every((t) => g
                                      .habits.collectibles
                                      .contains(t.title)) &&
                                  g.habits.bonuses.add('album')) {
                                g.reward(100, 100);
                                g.gems += 5;
                                won = true;
                              }
                            });
                            if (won && context.mounted) {
                              burst(context, '+100 XP   +100 coins   +5 gems');
                              await c.celebrate();
                            }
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
            for (final (i, routine) in timedRoutines.indexed) ...[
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
  Future<void> changeTime(BuildContext ctx, int? old,
      {bool primary = false, bool remove = false}) async {
    final initial = old ?? (c.game.dailyMinutes('Leaving home') + 60) % 1440;
    final picked = remove
        ? null
        : await showTimePicker(
            context: ctx,
            initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60));
    if (!ctx.mounted || (!remove && picked == null)) return;
    try {
      await c.change((g) {
        if (!primary) g.leavingTimes.remove(old);
        if (picked == null) return;
        final value = picked.hour * 60 + picked.minute;
        if (g.leavingTimes.contains(value) ||
            (!primary && value == g.dailyMinutes('Leaving home'))) {
          throw StateError('Choose a different time.');
        }
        if (primary) {
          g.dailyTimes['Leaving home'] = value;
        } else if (g.leavingTimes.length < 2) {
          g.leavingTimes.add(value);
        }
      }, sync: true);
    } catch (e) {
      if (ctx.mounted) toast(ctx, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Routine reminders')),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) => ScreenBody([
                const PageTitle(
                    'Routine reminders', 'Gentle nudges & quiet hours',
                    icon: Icons.notifications_active_rounded, color: purple),
                GameCard(
                    color: skyCard,
                    child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Notifications'),
                        subtitle: const Text(
                            'Controls calendar, routines and maintenance. Tap Review to open a reminder, or delay an individual home activity by 15 minutes. Browser alerts appear in the app while open.'),
                        value: c.game.notifications,
                        onChanged: (on) async {
                          try {
                            if (on && !await c.reminders.permission()) {
                              if (context.mounted) {
                                toast(context,
                                    'Allow notifications in device settings.');
                              }
                              return;
                            }
                            await c.change((g) => g.notifications = on,
                                sync: true);
                          } catch (e) {
                            if (context.mounted) toast(context, errorText(e));
                          }
                        })),
                const SectionTitle('Daily reminders'),
                const Text(
                    'Busy prioritizes high priority and safety checks. Rest keeps safety checks. Away pauses home prompts. Event reminders stay on. Only for unfinished tasks. Quiet hours and muted categories take priority. A task alert within 30 minutes replaces the group reminder.'),
                for (final name in GameState.dailyGroups.keys)
                  Builder(builder: (ctx) {
                    final g = c.game;
                    final minutes = g.dailyMinutes(name);
                    final time =
                        TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
                    final muted = g.mutedRoutines.contains(name);
                    final quiet = g.habits
                        .quiet(DateTime(2026, 1, 1, time.hour, time.minute));
                    return GameCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('$name reminder',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              subtitle:
                                  Text(GameState.dailyGroups[name]!.message),
                              value: g.dailyEnabled.contains(name),
                              onChanged: (on) async {
                                try {
                                  await c.change((game) {
                                    if (on) {
                                      game.dailyEnabled.add(name);
                                    } else {
                                      game.dailyEnabled.remove(name);
                                    }
                                  }, sync: true);
                                } catch (e) {
                                  if (ctx.mounted) toast(ctx, errorText(e));
                                }
                              }),
                          Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                TextButton.icon(
                                    icon: const Icon(Icons.schedule_rounded),
                                    label: Text(time.format(ctx)),
                                    onPressed: () async {
                                      if (name == 'Leaving home') {
                                        await changeTime(ctx, minutes,
                                            primary: true);
                                        return;
                                      }
                                      final picked = await showTimePicker(
                                          context: ctx, initialTime: time);
                                      if (picked == null || !ctx.mounted) {
                                        return;
                                      }
                                      try {
                                        await c.change(
                                            (game) => game.dailyTimes[name] =
                                                picked.hour * 60 +
                                                    picked.minute,
                                            sync: true);
                                      } catch (e) {
                                        if (ctx.mounted) {
                                          toast(ctx, errorText(e));
                                        }
                                      }
                                    }),
                                if (g.dailyEnabled.contains(name) &&
                                    (!g.notifications || muted || quiet))
                                  Text(
                                      !g.notifications
                                          ? 'Notifications off'
                                          : muted
                                              ? 'Category muted below'
                                              : 'During quiet hours',
                                      style: const TextStyle(color: forest))
                              ]),
                          if (name == 'Leaving home') ...[
                            for (final m in g.leavingTimes)
                              Row(children: [
                                TextButton.icon(
                                    onPressed: () => changeTime(ctx, m),
                                    icon: const Icon(Icons.schedule),
                                    label: Text(
                                        TimeOfDay(hour: m ~/ 60, minute: m % 60)
                                            .format(ctx))),
                                if (g.habits.quiet(DateTime(2026, 1, 1, 0, m)))
                                  const Expanded(
                                      child: Text('During quiet hours')),
                                IconButton(
                                    tooltip: 'Remove reminder',
                                    onPressed: () =>
                                        changeTime(ctx, m, remove: true),
                                    icon:
                                        const Icon(Icons.remove_circle_outline))
                              ]),
                            if (g.leavingTimes.length < 2)
                              TextButton.icon(
                                  onPressed: () => changeTime(ctx, null),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add leaving time')),
                            const Text(
                                'Up to three prompts. Answer Yes or No in Today to stop them for the day.')
                          ]
                        ]));
                  }),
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
                const SectionTitle('Reminder categories'),
                for (final name in routineNames)
                  SwitchListTile(
                      title: Text(adventure(name)),
                      value: !c.game.mutedRoutines.contains(name),
                      onChanged: (v) async {
                        try {
                          await c.change((g) {
                            if (v) {
                              g.mutedRoutines.remove(name);
                            } else {
                              g.mutedRoutines.add(name);
                            }
                          }, sync: true);
                        } catch (e) {
                          if (context.mounted) toast(context, errorText(e));
                        }
                      }),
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
