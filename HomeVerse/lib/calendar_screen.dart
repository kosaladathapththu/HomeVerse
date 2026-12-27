import 'package:flutter/material.dart';
import 'game.dart';
import 'calendar_view.dart';
import 'calendar_widgets.dart';
import 'life_progress.dart' show observationLabel;
import 'theme.dart';
import 'services.dart';
import 'habit_screens.dart' show objectDetails, objectIcon;
import 'habits.dart' show routineNames, routineAt;

String _time(BuildContext context, DateTime date) =>
    TimeOfDay.fromDateTime(date).format(context);

class CalendarPreview extends StatelessWidget {
  final GameController c;
  final DateTime now;
  const CalendarPreview(this.c, this.now, {super.key});
  @override
  Widget build(BuildContext context) {
    final items = c.game.calendar.agenda(now, now);
    final next =
        items.where((o) => o.active || o.status == 'Unconfirmed').firstOrNull;
    return GameCard(
        color: skyCard,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => CalendarScreen(c))),
        child: Row(children: [
          const Icon(Icons.calendar_month_rounded, color: forest),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Personal Calendar',
                    style:
                        TextStyle(fontWeight: FontWeight.w900, color: forest)),
                Text(
                    next == null
                        ? (items.isEmpty
                            ? 'Add a task, habit or event'
                            : 'No more plans today')
                        : '${_time(context, next.when)} · ${next.item.name} · ${next.status}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis)
              ])),
          const Icon(Icons.chevron_right_rounded)
        ]));
  }
}

class CalendarScreen extends StatefulWidget {
  final GameController c;
  final DateTime? initialDate;
  final String? focusKey;
  const CalendarScreen(this.c, {this.initialDate, this.focusKey, super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime date = dateOnly(widget.initialDate ?? DateTime.now());
  GameController get c => widget.c;
  String view = "Day";
  bool showHome = false, showResolved = false;
  int pendingPage = 0, resolvedPage = 0, homePage = 0;
  String? homeRoutine;
  String filter = 'All';
  void selectDay(DateTime value) => setState(() {
        date = dateOnly(value);
        showHome = filter == 'Home';
        showResolved = false;
        pendingPage = resolvedPage = homePage = 0;
        homeRoutine = null;
      });
  Future<void> save(void Function(GameState) change) async {
    try {
      await c.change(change, sync: true);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> edit(
      {CalendarOccurrence? occurrence,
      bool series = false,
      String kind = 'Task'}) async {
    final original =
        occurrence == null ? null : c.game.calendar.series[occurrence.item.id];
    if (original?.repeat == 'Once') series = true;
    final item = await Navigator.push<CalendarItem>(
        context,
        MaterialPageRoute(
            builder: (_) => CalendarEditor(
                date,
                occurrence != null && original?.repeat == 'Once'
                    ? occurrence.item
                    : series
                        ? original
                        : occurrence?.item,
                series ? null : occurrence?.when,
                c.game.notifications,
                initialKind: kind)));
    if (item == null || !mounted) return;
    await save((g) {
      final cal = g.calendar;
      if (occurrence != null &&
          original?.repeat == 'Once' &&
          item.repeat == 'Once') {
        cal.reschedule(occurrence, item);
      } else if (occurrence == null || series) {
        if (occurrence != null && original?.repeat == 'Once') {
          cal.exceptions.remove(occurrence.key);
        }
        cal.series[item.id] = item;
      } else {
        cal.reschedule(occurrence, item);
      }
    });
    if (mounted) {
      setState(() {
        date = dateOnly(item.when);
        filter = 'All';
        showResolved = true;
        pendingPage = resolvedPage = homePage = 0;
      });
    }
  }

  Future<void> action(CalendarOccurrence o, String value) async {
    if (value == 'Edit' || value == 'Edit series') {
      await edit(occurrence: o, series: value == 'Edit series');
    } else if (value.startsWith('Delete')) {
      final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
                  title: Text('$value?'),
                  content: Text(value == 'Delete series'
                      ? 'Remove all occurrences of ${o.item.name}?'
                      : o.item.name),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete'))
                  ]));
      if (ok == true && mounted) {
        await save(
            (g) => g.calendar.remove(o, entire: value == 'Delete series'));
      }
    } else {
      await save((g) => g.calendar.mark(g, o, value, DateTime.now()));
    }
  }

  Future<void> move(CalendarOccurrence o, DateTime day) async {
    final time =
        DateTime(day.year, day.month, day.day, o.when.hour, o.when.minute);
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: Text('Move ${o.item.name}?'),
                content: Text(
                    'Move only this occurrence to ${MaterialLocalizations.of(ctx).formatFullDate(day)} at ${_time(ctx, time)}?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Move'))
                ]));
    if (ok != true || !mounted) return;
    try {
      await c.change(
          (g) => g.calendar.reschedule(
              o,
              CalendarItem.fromJson(
                  {...o.item.toJson(), 'when': time.toIso8601String()})),
          sync: true);
      if (mounted) selectDay(day);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Widget timeline(CalendarOccurrence o, DateTime now) {
    final card = entry(o, now);
    if (view != 'Day') {
      return LongPressDraggable<CalendarOccurrence>(
          data: o,
          feedback: Material(
              color: Colors.transparent, child: Chip(label: Text(o.item.name))),
          childWhenDragging: Opacity(opacity: .3, child: card),
          child: card);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
          padding: const EdgeInsets.only(top: 20, right: 8),
          child: Icon(
              o.when.hour < 12
                  ? Icons.wb_twilight
                  : o.when.hour < 18
                      ? Icons.light_mode
                      : Icons.nightlight_round,
              color: goldDeep,
              size: 19)),
      Expanded(child: card)
    ]);
  }

  Widget entry(CalendarOccurrence o, DateTime now) {
    final item = o.item;
    final recurring = c.game.calendar.series[item.id]!.repeat != 'Once';
    final (symbol, tint) = switch (item.category.toLowerCase()) {
      'birthday' => (Icons.cake_rounded, const Color(0xffb03465)),
      'study' || 'university' => (Icons.school_rounded, calendarTaskColor),
      'work' => (Icons.work_rounded, const Color(0xff2363a2)),
      'meeting' => (Icons.groups_rounded, const Color(0xff82501e)),
      'shopping' => (Icons.shopping_bag_rounded, const Color(0xffaa4626)),
      'exercise' || 'health' => (Icons.fitness_center, calendarHomeColor),
      'home' => (Icons.cottage, forest),
      _ => (
          item.event
              ? Icons.event_rounded
              : item.kind == 'Habit'
                  ? Icons.repeat_rounded
                  : Icons.person_rounded,
          item.event ? calendarEventColor : calendarTaskColor
        )
    };
    final statusTint = calendarStatusColor(o.status);
    final primary = item.event
        ? (o.when.isAfter(now) ? 'Planning to go' : 'Attended')
        : 'Completed';
    return GameCard(
      padding: const EdgeInsets.all(12),
      color: Color.lerp(Colors.white, tint, .05)!,
      borderColor: tint.withValues(alpha: .22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: tint.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(symbol, color: tint)),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(_time(context, o.when),
                    style: TextStyle(
                        color: tint,
                        fontSize: 12,
                        fontWeight: FontWeight.w800)),
                Text(item.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 16, color: ink)),
              ])),
          if (item.reminder)
            const Icon(Icons.notifications_outlined, size: 18, color: muted),
          PopupMenuButton<String>(
              tooltip: 'Manage ${item.name}',
              onSelected: (v) => action(o, v),
              itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'Edit', child: Text('Edit or reschedule')),
                    if (recurring)
                      const PopupMenuItem(
                          value: 'Edit series', child: Text('Edit series')),
                    const PopupMenuItem(
                        value: 'Delete', child: Text('Delete occurrence')),
                    if (recurring)
                      const PopupMenuItem(
                          value: 'Delete series', child: Text('Delete series')),
                  ]),
        ]),
        const SizedBox(height: 5),
        Wrap(spacing: 6, runSpacing: 4, children: [
          Tag(item.category, color: tint),
          if (item.priority == 'High') Tag('High priority', color: coral),
          if (recurring) Tag(item.repeat, color: muted),
        ]),
        if (item.description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(item.description, style: const TextStyle(color: muted)),
        ],
        const SizedBox(height: 7),
        Row(children: [
          Expanded(
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: PlannerStatus(o.status, statusTint))),
          if (!o.confirmed &&
              (o.active || o.status == 'Unconfirmed') &&
              primary != o.status &&
              calendarStatusAllowed(o, primary, now))
            TextButton(
                onPressed: () => action(o, primary), child: Text(primary)),
          PopupMenuButton<String>(
              tooltip: 'Change status of ${item.name}',
              onSelected: (v) => action(o, v),
              itemBuilder: (_) => [
                    for (final state in item.event ? eventStates : taskStates)
                      CheckedPopupMenuItem(
                          value: state,
                          checked: state == o.status,
                          enabled: calendarStatusAllowed(o, state, now),
                          child: Text(state)),
                  ],
              child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.expand_more_rounded, color: forest))),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final now = DateTime.now();
        final summary = CalendarDaySummary(c.game, date, now);
        final locale = MaterialLocalizations.of(context);
        final groups = routineNames
            .where((name) => summary.routines.any((r) => r.routine == name))
            .toList();
        final activeGroup = groups.contains(homeRoutine)
            ? homeRoutine
            : groups.contains(routineAt(now))
                ? routineAt(now)
                : groups.firstOrNull;
        final homeItems =
            summary.routines.where((r) => r.routine == activeGroup).toList();
        final focused =
            summary.entries.where((o) => o.key == widget.focusKey).firstOrNull;
        bool matches(CalendarOccurrence o) =>
            filter == 'All' ||
            (filter == 'Events' && o.item.event) ||
            (filter == 'Tasks' && !o.item.event);
        final visible = summary.entries
            .where((o) => o.key != focused?.key && matches(o))
            .toList();
        final pending = visible
            .where((o) => o.active || o.status == 'Unconfirmed')
            .toList();
        final resolved = visible
            .where((o) => !o.active && o.status != 'Unconfirmed')
            .toList();
        return Scaffold(
            appBar: AppBar(title: const Text('Personal Calendar'), actions: [
              TextButton(
                  onPressed: () => selectDay(now), child: const Text('Today')),
            ]),
            body: SafeArea(
                child: ScreenBody([
              if (focused != null) entry(focused, now),
              SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    for (final v in ['Day', 'Week', 'Month'])
                      ButtonSegment(value: v, label: Text(v))
                  ],
                  selected: {view},
                  onSelectionChanged: (v) => setState(() => view = v.first)),
              if (view == 'Day')
                GameCard(
                    gradient: const LinearGradient(
                        colors: [forest, Color(0xff317c69)]),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                    child: Row(children: [
                      for (final delta in [-1, 0, 1])
                        if (delta == 0)
                          Expanded(
                              child: Column(children: [
                            Text(locale.formatFullDate(date),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900)),
                            const SizedBox(height: 6),
                            Text(
                                '${summary.entries.length} plans  /  ${summary.confirmed} confirmed',
                                style: const TextStyle(color: Colors.white)),
                            const SizedBox(height: 10),
                            Progress(
                                summary.count == 0
                                    ? 0
                                    : summary.confirmed / summary.count,
                                color: gold)
                          ]))
                        else
                          IconButton(
                              tooltip: delta < 0 ? 'Previous day' : 'Next day',
                              onPressed: () => selectDay(DateTime(
                                  date.year, date.month, date.day + delta)),
                              icon: Icon(
                                  delta < 0
                                      ? Icons.chevron_left
                                      : Icons.chevron_right,
                                  color: Colors.white))
                    ]))
              else
                PlannerGrid(
                    game: c.game,
                    selected: date,
                    now: now,
                    week: view == 'Week',
                    onSelect: selectDay,
                    onDrop: move),
              if (view != 'Day' && pending.isNotEmpty)
                const Text('Hold a plan and drag it to another date.'),
              Row(children: [
                Expanded(
                    child: Text(
                        view == "Day"
                            ? "Timeline"
                            : locale.formatMediumDate(date),
                        style: Theme.of(context).textTheme.titleLarge)),
                FilledButton.icon(
                    onPressed: () => edit(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add entry')),
              ]),
              Wrap(spacing: 6, runSpacing: 4, children: [
                ActionChip(
                    avatar: const Icon(Icons.event_rounded, size: 18),
                    label: const Text('New event'),
                    onPressed: () => edit(kind: 'Event')),
                ActionChip(
                    avatar: const Icon(Icons.repeat_rounded, size: 18),
                    label: const Text('New habit'),
                    onPressed: () => edit(kind: 'Habit')),
              ]),
              if (summary.awaitingAttendance > 0)
                Text(
                    '${summary.awaitingAttendance} event(s) need your attendance confirmation.',
                    style: const TextStyle(
                        color: coral, fontWeight: FontWeight.w700)),
              Wrap(spacing: 6, children: [
                for (final f in ['All', 'Tasks', 'Events', 'Home'])
                  ChoiceChip(
                      label: Text(f),
                      selected: filter == f,
                      onSelected: (_) => setState(() {
                            filter = f;
                            showHome = f == 'Home';
                            showResolved = false;
                            pendingPage = resolvedPage = homePage = 0;
                          })),
              ]),
              if (summary.count == 0)
                const GameCard(
                    color: mintCard,
                    child: Text(
                        'A little space in your day. Add a plan when you need one.')),
              if (filter != 'Home') ...[
                if (pending.isEmpty && resolved.isEmpty && summary.count > 0)
                  const Text('No matching personal plans.',
                      style: TextStyle(color: muted)),
                ...pageEntries(
                    pending,
                    pendingPage,
                    (v) => setState(() => pendingPage = v),
                    (o) => timeline(o, now)),
                if (resolved.isNotEmpty) ...[
                  TextButton.icon(
                      onPressed: () =>
                          setState(() => showResolved = !showResolved),
                      icon: Icon(
                          showResolved ? Icons.expand_less : Icons.expand_more),
                      label: Text('Finished or decided (${resolved.length})')),
                  if (showResolved)
                    ...pageEntries(
                        resolved,
                        resolvedPage,
                        (v) => setState(() => resolvedPage = v),
                        (o) => entry(o, now)),
                ],
              ],
              if (summary.routines.isNotEmpty &&
                  (filter == 'All' || filter == 'Home')) ...[
                GameCard(
                    color: mintCard,
                    child: Column(children: [
                      ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.home_rounded, color: green),
                          title: const Text('Home routines'),
                          subtitle: Text('${summary.homeConfirmed} confirmed · '
                              '${summary.homeExcluded} skipped or not applicable · '
                              '${summary.routines.length} scheduled'),
                          trailing: Icon(
                              showHome ? Icons.expand_less : Icons.expand_more),
                          onTap: () => setState(() => showHome = !showHome)),
                      if (showHome) ...[
                        Wrap(spacing: 6, runSpacing: 4, children: [
                          for (final group in groups)
                            ChoiceChip(
                                avatar: Icon(routineIcon(group), size: 17),
                                label: Text(group),
                                selected: group == activeGroup,
                                onSelected: (_) => setState(() {
                                      homeRoutine = group;
                                      homePage = 0;
                                    })),
                        ]),
                        const SizedBox(height: 8),
                        ...pageEntries(homeItems, homePage,
                            (v) => setState(() => homePage = v), (r) {
                          final raw = c.game.habits
                                  .states[c.game.habits.key(r, date)] ??
                              'unknown';
                          final label = raw == 'unknown'
                              ? 'Pending'
                              : observationLabel(raw);
                          final tint = raw == 'confirmed'
                              ? green
                              : raw == 'unknown'
                                  ? calendarEventColor
                                  : muted;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              child: ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                leading: IconMedallion(objectIcon(r.object),
                                    color: sunCard,
                                    iconColor: forest,
                                    size: 34),
                                title: Text(r.name,
                                    style: const TextStyle(
                                        color: ink,
                                        fontWeight: FontWeight.w800)),
                                subtitle: Text(r.time,
                                    style: const TextStyle(fontSize: 11)),
                                trailing: SizedBox(
                                    width: 88,
                                    child: PlannerStatus(label, tint)),
                                onTap: date == dateOnly(now)
                                    ? () => objectDetails(context, c, r)
                                    : null,
                              ),
                            ),
                          );
                        }),
                      ],
                    ])),
              ],
            ])));
      });
}

IconData routineIcon(String routine) => switch (routine) {
      'Morning' => Icons.wb_sunny_rounded,
      'Leaving home' => Icons.door_front_door_rounded,
      'Afternoon' => Icons.wb_cloudy_rounded,
      'Evening' => Icons.nightlight_round,
      _ => Icons.schedule_rounded,
    };

List<Widget> pageEntries<T>(List<T> items, int page, ValueChanged<int> onPage,
    Widget Function(T) buildItem) {
  const size = 3;
  final pages = (items.length / size).ceil();
  final index = page.clamp(0, pages > 0 ? pages - 1 : 0);
  return [
    for (final item in items.skip(index * size).take(size)) buildItem(item),
    if (pages > 1)
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(
            tooltip: 'Previous activities',
            onPressed: index > 0 ? () => onPage(index - 1) : null,
            icon: const Icon(Icons.chevron_left_rounded)),
        Text('${index + 1} / $pages · ${items.length} activities',
            style: const TextStyle(color: muted, fontSize: 12)),
        IconButton(
            tooltip: 'Next activities',
            onPressed: index + 1 < pages ? () => onPage(index + 1) : null,
            icon: const Icon(Icons.chevron_right_rounded)),
      ]),
  ];
}

class PlannerStatus extends StatelessWidget {
  final String value;
  final Color color;
  const PlannerStatus(this.value, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(10)),
        child: Text(value,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w800)),
      );
}

class CalendarEditor extends StatefulWidget {
  final DateTime date;
  final CalendarItem? item;
  final DateTime? occurrence;
  final bool notifications;
  final String initialKind;
  const CalendarEditor(
      this.date, this.item, this.occurrence, this.notifications,
      {super.key, this.initialKind = 'Task'});
  @override
  State<CalendarEditor> createState() => _CalendarEditorState();
}

class _CalendarEditorState extends State<CalendarEditor> {
  final form = GlobalKey<FormState>();
  late DateTime when;
  late String kind, name, description, category, priority, repeat;
  late bool reminder;
  late int before, after;
  bool advanced = false;
  @override
  void initState() {
    super.initState();
    final item = widget.item;
    final d = widget.date;
    when =
        widget.occurrence ?? item?.when ?? DateTime(d.year, d.month, d.day, 9);
    kind = item?.kind ?? widget.initialKind;
    name = item?.name ?? '';
    description = item?.description ?? '';
    category = item?.category ?? 'Personal';
    priority = item?.priority ?? 'Normal';
    repeat = item?.repeat ?? (kind == 'Habit' ? 'Daily' : 'Once');
    reminder = item?.reminder ?? false;
    before = item?.beforeMinutes ?? (kind == 'Event' ? 15 : 0);
    after = item?.afterMinutes ?? 60;
  }

  Future<void> pickDate() async {
    final d = await showDatePicker(
        context: context,
        initialDate: when,
        firstDate: DateTime(1900),
        lastDate: DateTime(2200, 12, 31));
    if (mounted && d != null) {
      setState(() =>
          when = DateTime(d.year, d.month, d.day, when.hour, when.minute));
    }
  }

  Future<void> pickTime() async {
    final t = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(when));
    if (mounted && t != null) {
      setState(() =>
          when = DateTime(when.year, when.month, when.day, t.hour, t.minute));
    }
  }

  void submit() {
    if (!form.currentState!.validate()) return;
    if (category.trim().isEmpty) {
      setState(() => advanced = true);
      toast(context, 'Enter a category.');
      return;
    }
    if (widget.occurrence == null && repeat == 'Weekends' && when.weekday < 6) {
      toast(context, 'Choose a Saturday or Sunday to start.');
      return;
    }
    if (widget.occurrence == null && repeat == 'Weekdays' && when.weekday > 5) {
      toast(context, 'Choose a weekday to start.');
      return;
    }
    Navigator.pop(
        context,
        CalendarItem(
            id: widget.item?.id ?? newId(),
            kind: kind,
            name: name.trim(),
            category: category.trim(),
            description: description.trim(),
            priority: priority,
            when: when,
            repeat: repeat,
            beforeMinutes: before,
            afterMinutes: after,
            reminder: reminder));
  }

  Widget choice(String label, String value, List<String> options,
          ValueChanged<String> change) =>
      DropdownButtonFormField<String>(
          key: ValueKey((label, value)),
          initialValue: value,
          isExpanded: true,
          decoration: field(label, Icons.repeat_rounded),
          items: [
            for (final v in options) DropdownMenuItem(value: v, child: Text(v))
          ],
          onChanged: (v) => setState(() => change(v!)));
  InputDecoration field(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: forest, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13));

  Widget section(
          String label, IconData icon, Color tint, List<Widget> children) =>
      GameCard(
          color: tint,
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(icon, color: forest, size: 20),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(
                      color: forest,
                      fontWeight: FontWeight.w900,
                      fontSize: 15)),
            ]),
            const SizedBox(height: 12),
            ...children,
          ]));

  Widget scheduleTile(
          String label, String value, IconData icon, VoidCallback onTap) =>
      Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, color: forest, size: 21),
                        const SizedBox(height: 4),
                        Text(label,
                            style: const TextStyle(color: muted, fontSize: 11)),
                        Text(value,
                            style: const TextStyle(
                                color: forest,
                                fontWeight: FontWeight.w900,
                                fontSize: 13)),
                      ]))));

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: Text(
              widget.item == null ? 'New entry' : 'Edit ${kind.toLowerCase()}'),
          actions: [TextButton(onPressed: submit, child: const Text('Save'))]),
      // GameButton has a minimum height, but can expand under loose
      // Scaffold footer constraints. Give the sticky action a bounded height.
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: (MediaQuery.textScalerOf(context).scale(16) - 16)
                    .clamp(0.0, 32.0)
                    .toDouble() +
                64,
            child: GameButton(
              widget.item == null ? 'Create entry' : 'Save changes',
              icon: Icons.check_rounded,
              onPressed: submit,
            ),
          ),
        ),
      ),
      body: Form(
          key: form,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  section(
                      'Your activity', Icons.edit_note_rounded, lavenderCard, [
                    if (widget.item == null) ...[
                      Wrap(spacing: 6, runSpacing: 4, children: [
                        for (final (type, icon) in [
                          ('Task', Icons.task_alt_rounded),
                          ('Habit', Icons.repeat_rounded),
                          ('Event', Icons.event_rounded),
                        ])
                          ChoiceChip(
                              avatar: Icon(icon, size: 17),
                              label: Text(type),
                              selected: kind == type,
                              onSelected: (_) => setState(() {
                                    kind = type;
                                    before = kind == 'Event' ? 15 : 0;
                                    repeat = type == 'Habit' ? 'Daily' : 'Once';
                                  })),
                      ]),
                      const SizedBox(height: 10),
                    ],
                    TextFormField(
                        initialValue: name,
                        maxLength: 80,
                        decoration: field('Name', Icons.edit_rounded).copyWith(
                            hintText: 'e.g. Finish assignment',
                            counterText: ''),
                        validator: (v) =>
                            v!.trim().isEmpty ? 'Enter a name' : null,
                        onChanged: (v) => name = v),
                    const SizedBox(height: 10),
                    TextFormField(
                        initialValue: description,
                        decoration: field(
                            'Description (optional)', Icons.notes_rounded),
                        maxLines: 1,
                        onChanged: (v) => description = v),
                  ]),
                  const SizedBox(height: 10),
                  section('When?', Icons.calendar_month_rounded, mintCard, [
                    Row(children: [
                      Expanded(
                          child: scheduleTile('Date', dayKey(when),
                              Icons.calendar_today_rounded, pickDate)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: scheduleTile('Time', _time(context, when),
                              Icons.schedule_rounded, pickTime)),
                    ]),
                    const SizedBox(height: 10),
                    if (widget.occurrence == null)
                      choice(
                          'Repeat',
                          repeat,
                          widget.item != null && widget.item!.repeat != 'Once'
                              ? calendarRepeats.skip(1).toList()
                              : calendarRepeats,
                          (v) => repeat = v)
                    else
                      const Text('Changes apply only to this occurrence.'),
                  ]),
                  const SizedBox(height: 10),
                  GameCard(
                      color: sunCard,
                      padding: const EdgeInsets.all(8),
                      child: Column(children: [
                        SwitchListTile(
                            dense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            secondary: const Icon(
                                Icons.notifications_active_rounded,
                                color: forest),
                            title: Text(
                                kind == 'Event'
                                    ? 'Event reminders'
                                    : 'Remind me',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            subtitle: Text(widget.notifications
                                ? 'Quiet hours apply'
                                : 'Enable notifications in Settings.'),
                            value: reminder,
                            onChanged: (v) => setState(() => reminder = v)),
                        if (reminder)
                          for (final lead in [true, if (kind == 'Event') false])
                            Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: DropdownButtonFormField<int>(
                                    key: ValueKey((kind, lead)),
                                    isExpanded: true,
                                    decoration: field(
                                        lead
                                            ? 'Advance reminder'
                                            : 'Attendance check',
                                        Icons.schedule_rounded),
                                    initialValue: lead ? before : after,
                                    items: [
                                      for (final m in {
                                        0,
                                        5,
                                        10,
                                        15,
                                        30,
                                        60,
                                        120,
                                        180,
                                        360,
                                        720,
                                        1440,
                                        lead ? before : after
                                      })
                                        DropdownMenuItem(
                                            value: m,
                                            child: Text(m == 0
                                                ? (lead ? 'At start' : 'Off')
                                                : '$m min')),
                                    ],
                                    onChanged: (v) => setState(() {
                                          if (lead) {
                                            before = v!;
                                          } else {
                                            after = v!;
                                          }
                                        }))),
                      ])),
                  const SizedBox(height: 10),
                  GameCard(
                      color: skyCard,
                      padding: const EdgeInsets.all(10),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.tune_rounded,
                                    color: forest),
                                title: const Text('Category & priority',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w900)),
                                subtitle: Text('$category · $priority'),
                                trailing: Icon(advanced
                                    ? Icons.expand_less
                                    : Icons.expand_more),
                                onTap: () =>
                                    setState(() => advanced = !advanced)),
                            if (advanced) ...[
                              Wrap(spacing: 6, runSpacing: 4, children: [
                                for (final cat in [
                                  'Personal',
                                  'Home',
                                  'Study',
                                  'University',
                                  'Work',
                                  'Meeting',
                                  'Birthday',
                                  'Shopping',
                                  'Exercise',
                                  'Health',
                                  'Other'
                                ])
                                  ChoiceChip(
                                      label: Text(cat),
                                      selected: category == cat,
                                      onSelected: (_) =>
                                          setState(() => category = cat)),
                              ]),
                              const SizedBox(height: 8),
                              TextFormField(
                                  key: ValueKey(category),
                                  initialValue: category,
                                  decoration: field('Custom category',
                                      Icons.category_rounded),
                                  onChanged: (v) => category = v),
                              const SizedBox(height: 10),
                              const Text('Priority',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w800)),
                              Wrap(spacing: 6, children: [
                                for (final level in ['Low', 'Normal', 'High'])
                                  ChoiceChip(
                                      label: Text(level),
                                      selected: priority == level,
                                      onSelected: (_) =>
                                          setState(() => priority = level)),
                              ]),
                            ],
                          ])),
                ]),
          )));
}
