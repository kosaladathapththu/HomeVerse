import 'package:flutter/material.dart';
import 'game.dart';
import 'calendar_view.dart';
import 'calendar_widgets.dart';
import 'life_progress.dart' show observationLabel;
import 'theme.dart';
import 'services.dart';
import 'habit_screens.dart' show objectDetails;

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
  bool weekView = false, showHome = false, showResolved = false;
  String filter = 'All';
  void selectDay(DateTime value) => setState(() {
    date = dateOnly(value);
    showHome = false;
    showResolved = false;
  });
  Future<void> save(void Function(GameState) change) async {
    try {
      await c.change(change, sync: true);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> edit(
      {CalendarOccurrence? occurrence, bool series = false,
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
                c.game.notifications, initialKind: kind)));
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
    if (mounted) setState(() {
      date = dateOnly(item.when);
      filter = 'All';
      showResolved = true;
    });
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

  Widget entry(CalendarOccurrence o, DateTime now) {
    final item = o.item;
    final recurring = c.game.calendar.series[item.id]!.repeat != 'Once';
    final tint = item.event ? calendarEventColor : calendarTaskColor;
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
          Container(width: 40, height: 40,
            decoration: BoxDecoration(color: tint.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(item.event ? Icons.event_rounded
                : item.kind == 'Habit' ? Icons.repeat_rounded
                : Icons.task_alt_rounded, color: tint)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_time(context, o.when), style: TextStyle(
                  color: tint, fontSize: 12, fontWeight: FontWeight.w800)),
              Text(item.name, style: const TextStyle(
                  fontWeight: FontWeight.w900, fontSize: 16, color: ink)),
            ])),
          if (item.reminder)
            const Icon(Icons.notifications_outlined, size: 18, color: muted),
          PopupMenuButton<String>(
            tooltip: 'Manage ${item.name}',
            onSelected: (v) => action(o, v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'Edit', child: Text('Edit or reschedule')),
              if (recurring)
                const PopupMenuItem(value: 'Edit series', child: Text('Edit series')),
              const PopupMenuItem(value: 'Delete', child: Text('Delete occurrence')),
              if (recurring)
                const PopupMenuItem(value: 'Delete series', child: Text('Delete series')),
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
          Expanded(child: Text(o.status,
              style: TextStyle(color: statusTint, fontWeight: FontWeight.w800))),
          if (!o.confirmed && (o.active || o.status == 'Unconfirmed') &&
              primary != o.status && calendarStatusAllowed(o, primary, now))
            TextButton(onPressed: () => action(o, primary),
                child: Text(primary)),
          PopupMenuButton<String>(
            tooltip: 'Change status of ${item.name}',
            onSelected: (v) => action(o, v),
            itemBuilder: (_) => [
              for (final state in item.event ? eventStates : taskStates)
                CheckedPopupMenuItem(
                  value: state, checked: state == o.status,
                  enabled: calendarStatusAllowed(o, state, now),
                  child: Text(state)),
            ],
            child: const Padding(padding: EdgeInsets.all(8),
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
        final focused = summary.entries.where((o) => o.key == widget.focusKey)
            .firstOrNull;
        bool matches(CalendarOccurrence o) => filter == 'All' ||
            (filter == 'Events' && o.item.event) ||
            (filter == 'Tasks' && !o.item.event);
        final visible = summary.entries.where((o) =>
            o.key != focused?.key && matches(o)).toList();
        final pending = visible.where((o) =>
            o.active || o.status == 'Unconfirmed').toList();
        final resolved = visible.where((o) =>
            !o.active && o.status != 'Unconfirmed').toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Personal Calendar'), actions: [
            TextButton(onPressed: () => selectDay(now),
                child: const Text('Today')),
          ]),
          body: SafeArea(child: ScreenBody([
            if (focused != null) entry(focused, now),
            GameCard(
              gradient: const LinearGradient(
                colors: [Color(0xffe1f6d5), Color(0xfffff3ce)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              child: Row(children: [
                const IconMedallion(Icons.calendar_month_rounded,
                    color: gold, iconColor: forestDeep, size: 48),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Make time for your life', style: TextStyle(
                        color: forest, fontSize: 19, fontWeight: FontWeight.w900)),
                    Text(locale.formatFullDate(date),
                        style: const TextStyle(color: muted, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text('${summary.count} plans · ${summary.confirmed} confirmed',
                        style: const TextStyle(color: forest,
                            fontWeight: FontWeight.w800)),
                  ])),
              ])),
            Align(alignment: Alignment.center, child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Month'),
                    icon: Icon(Icons.calendar_month_rounded)),
                ButtonSegment(value: true, label: Text('Week'),
                    icon: Icon(Icons.view_week_rounded)),
              ],
              selected: {weekView},
              onSelectionChanged: (v) => setState(() => weekView = v.first))),
            PlannerGrid(game: c.game, selected: date, now: now,
                week: weekView, onSelect: selectDay),
            Row(children: [
              Expanded(child: Text(locale.formatMediumDate(date),
                  style: Theme.of(context).textTheme.titleLarge)),
              FilledButton.icon(onPressed: () => edit(),
                  icon: const Icon(Icons.add), label: const Text('Add entry')),
            ]),
            Wrap(spacing: 6, runSpacing: 4, children: [
              ActionChip(avatar: const Icon(Icons.event_rounded, size: 18),
                  label: const Text('New event'),
                  onPressed: () => edit(kind: 'Event')),
              ActionChip(avatar: const Icon(Icons.repeat_rounded, size: 18),
                  label: const Text('New habit'),
                  onPressed: () => edit(kind: 'Habit')),
            ]),
            if (summary.awaitingAttendance > 0)
              Text('${summary.awaitingAttendance} event(s) need your attendance confirmation.',
                  style: const TextStyle(color: coral, fontWeight: FontWeight.w700)),
            Wrap(spacing: 6, children: [
              for (final f in ['All', 'Tasks', 'Events', 'Home'])
                ChoiceChip(label: Text(f), selected: filter == f,
                    onSelected: (_) => setState(() {
                      filter = f;
                      showHome = f == 'Home';
                      showResolved = false;
                    })),
            ]),
            if (summary.count == 0)
              const GameCard(color: mintCard, child: Text(
                  'A little space in your day. Add a plan when you need one.')),
            if (filter != 'Home') ...[
              if (pending.isEmpty && resolved.isEmpty && summary.count > 0)
                const Text('No matching personal plans.', style: TextStyle(color: muted)),
              for (final o in pending) entry(o, now),
              if (resolved.isNotEmpty) ...[
                TextButton.icon(
                  onPressed: () => setState(() => showResolved = !showResolved),
                  icon: Icon(showResolved ? Icons.expand_less : Icons.expand_more),
                  label: Text('Finished or decided (${resolved.length})')),
                if (showResolved)
                  for (final o in resolved) entry(o, now),
              ],
            ],
            if (summary.routines.isNotEmpty && (filter == 'All' || filter == 'Home')) ...[
              GameCard(color: mintCard, child: Column(children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.home_rounded, color: green),
                  title: const Text('Home routines'),
                  subtitle: Text('${summary.homeConfirmed} confirmed · '
                      '${summary.homeExcluded} skipped or not applicable · '
                      '${summary.routines.length} scheduled'),
                  trailing: Icon(showHome ? Icons.expand_less : Icons.expand_more),
                  onTap: () => setState(() => showHome = !showHome)),
                if (showHome)
                  for (final r in summary.routines)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(r.name),
                      subtitle: Text('${r.time} · ${r.routine}'),
                      trailing: FlexibleStatus(
                          c.game.habits.states[c.game.habits.key(r, date)] ?? 'unknown'),
                      onTap: date == dateOnly(now)
                          ? () => objectDetails(context, c, r) : null),
              ])),
            ],
          ])));
      });
}

class FlexibleStatus extends StatelessWidget {
  final String value;
  const FlexibleStatus(this.value, {super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 82, child: Text(observationLabel(value),
      textAlign: TextAlign.end, style: const TextStyle(fontSize: 11, color: muted)));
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
    before = item?.beforeMinutes ?? 15;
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
          decoration: InputDecoration(labelText: label),
          items: [
            for (final v in options) DropdownMenuItem(value: v, child: Text(v))
          ],
          onChanged: (v) => setState(() => change(v!)));
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: Text(
              widget.item == null ? 'New entry' : 'Edit ${kind.toLowerCase()}'),
          actions: [TextButton(onPressed: submit, child: const Text('Save'))]),
      body: Form(
          key: form,
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                if (widget.item == null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Wrap(spacing: 8, children: [
                      for (final type in ['Task', 'Habit', 'Event'])
                        ChoiceChip(label: Text(type), selected: kind == type,
                          onSelected: (_) => setState(() {
                            kind = type;
                            repeat = type == 'Habit' ? 'Daily' : 'Once';
                          })),
                    ])),
                TextFormField(
                    initialValue: name,
                    decoration: const InputDecoration(labelText: 'Name'),
                    maxLength: 80,
                    validator: (v) => v!.trim().isEmpty ? 'Enter a name' : null,
                    onChanged: (v) => name = v),
                TextFormField(
                    initialValue: description,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 2,
                    onChanged: (v) => description = v),
                TextFormField(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    validator: (v) =>
                        v!.trim().isEmpty ? 'Enter a category' : null,
                    onChanged: (v) => category = v),
                const SizedBox(height: 10),
                Wrap(spacing: 8, children: [
                  OutlinedButton.icon(
                      onPressed: pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(dayKey(when))),
                  OutlinedButton.icon(
                      onPressed: pickTime,
                      icon: const Icon(Icons.schedule),
                      label: Text(_time(context, when)))
                ]),
                choice('Priority', priority, ['Low', 'Normal', 'High'],
                    (v) => priority = v),
                if (widget.occurrence == null)
                  choice(
                      'Recurrence',
                      repeat,
                      widget.item != null && widget.item!.repeat != 'Once'
                          ? calendarRepeats.skip(1).toList()
                          : calendarRepeats,
                      (v) => repeat = v)
                else
                  const Text('Changes apply only to this occurrence.'),
                SwitchListTile(
                    title: Text(kind == 'Event'
                        ? 'Event reminders'
                        : 'Remind at scheduled time'),
                    subtitle: Text(widget.notifications
                        ? 'Quiet hours apply'
                        : 'Enable notifications in routine settings for alerts.'),
                    value: reminder,
                    onChanged: (v) => setState(() => reminder = v)),
                if (kind == 'Event' && reminder) ...[
                  for (final lead in [true, false])
                    DropdownButtonFormField<int>(
                        decoration: InputDecoration(
                            labelText: lead
                                ? 'Before event'
                                : 'Ask about attendance after start'),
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
                                    : m >= 60 && m % 60 == 0
                                        ? '${m ~/ 60} h'
                                        : '$m min'))
                        ],
                        onChanged: (v) => setState(() {
                              if (lead) {
                                before = v!;
                              } else {
                                after = v!;
                              }
                            }))
                ],
                const SizedBox(height: 18),
                SizedBox(width: double.infinity,
                  child: GameButton(widget.item == null ? 'Create entry' : 'Save changes',
                      icon: Icons.check_rounded, onPressed: submit)),
                const SizedBox(height: 12),
              ]))));
}
