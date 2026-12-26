import 'package:flutter/material.dart';
import 'game.dart';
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
  Future<void> save(void Function(GameState) change) async {
    try {
      await c.change(change, sync: true);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> edit(
      {CalendarOccurrence? occurrence, bool series = false}) async {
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
                c.game.notifications)));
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
    if (mounted) setState(() => date = dateOnly(item.when));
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
    return GameCard(
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(_time(context, o.when),
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: forest)),
            const SizedBox(width: 10),
            Expanded(
                child: Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w900))),
            if (item.reminder)
              const Icon(Icons.notifications_outlined, size: 18),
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
                            value: 'Delete series',
                            child: Text('Delete series'))
                    ])
          ]),
          Text(
              '${item.kind} · ${item.category} · ${item.priority} · ${item.repeat}',
              style: const TextStyle(color: muted, fontSize: 12)),
          if (item.description.isNotEmpty) Text(item.description),
          DropdownButton<String>(
              isExpanded: true,
              value: o.status,
              onChanged: (v) {
                if (v != null) action(o, v);
              },
              items: [
                for (final state in item.event ? eventStates : taskStates)
                  DropdownMenuItem(
                      value: state,
                      enabled: !(['Completed', 'Attended', 'Did not attend']
                              .contains(state) &&
                          (item.event
                              ? o.when.isAfter(now)
                              : date.isAfter(dateOnly(now)))),
                      child: Text(state))
              ])
        ]));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final now = DateTime.now(), cal = c.game.calendar;
        final entries = cal.agenda(date, now);
        final focus = entries.indexWhere((o) => o.key == widget.focusKey);
        final focused = focus < 0 ? null : entries.removeAt(focus);
        final routines = c.game.habits.scheduled(c.game, date);
        final first = DateTime(date.year, date.month);
        final days = DateTime(date.year, date.month + 1, 0).day;
        final locale = MaterialLocalizations.of(context);
        final offset = (first.weekday - locale.firstDayOfWeekIndex) % 7;
        return Scaffold(
            appBar: AppBar(title: const Text('Personal Calendar'), actions: [
              TextButton(
                  onPressed: () => setState(() => date = dateOnly(now)),
                  child: const Text('Today'))
            ]),
            body: ScreenBody([
              if (focused != null) ...[
                Text(locale.formatMediumDate(date)),
                entry(focused, now),
              ],
              GameCard(
                  padding: const EdgeInsets.all(8),
                  child: Column(children: [
                    Row(children: [
                      IconButton(
                          tooltip: 'Previous month',
                          onPressed: () => setState(
                              () => date = DateTime(date.year, date.month - 1)),
                          icon: const Icon(Icons.chevron_left)),
                      Expanded(
                          child: Text(locale.formatMonthYear(date),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium)),
                      IconButton(
                          tooltip: 'Next month',
                          onPressed: () => setState(
                              () => date = DateTime(date.year, date.month + 1)),
                          icon: const Icon(Icons.chevron_right))
                    ]),
                    Row(children: [
                      for (int i = 0; i < 7; i++)
                        Expanded(
                            child: Center(
                                child: Text(locale.narrowWeekdays[
                                    (locale.firstDayOfWeekIndex + i) % 7])))
                    ]),
                    GridView.count(
                        shrinkWrap: true,
                        primary: false,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 7,
                        children: [
                          for (int i = 0; i < offset; i++) const SizedBox(),
                          for (int i = 1; i <= days; i++)
                            Builder(builder: (context) {
                              final day = DateTime(date.year, date.month, i);
                              final selected = i == date.day;
                              final hasItems =
                                  cal.agenda(day, now).isNotEmpty ||
                                      c.game.habits
                                          .scheduled(c.game, day)
                                          .isNotEmpty;
                              return InkWell(
                                  onTap: () => setState(() => date = day),
                                  child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: selected
                                              ? forest
                                              : day == dateOnly(now)
                                                  ? sunCard
                                                  : null),
                                      child: Stack(
                                          alignment: Alignment.center,
                                          fit: StackFit.expand,
                                          children: [
                                            Center(
                                                child: Text('$i',
                                                    style: TextStyle(
                                                        color: selected
                                                            ? Colors.white
                                                            : ink,
                                                        fontWeight:
                                                            FontWeight.w700))),
                                            if (hasItems)
                                              Align(
                                                  alignment:
                                                      const Alignment(0, .82),
                                                  child: CircleAvatar(
                                                      radius: 2.5,
                                                      backgroundColor: selected
                                                          ? gold
                                                          : green))
                                          ])));
                            })
                        ])
                  ])),
              Row(children: [
                Expanded(
                    child: Text(locale.formatMediumDate(date),
                        style: Theme.of(context).textTheme.titleMedium)),
                FilledButton.icon(
                    onPressed: () => edit(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add entry'))
              ]),
              if (focused == null && entries.isEmpty && routines.isEmpty)
                const Text('No plans for this day.'),
              for (final o in entries) entry(o, now),
              if (routines.isNotEmpty) const SectionTitle('Home routines'),
              for (final r in routines)
                ListTile(
                    title: Text(r.name),
                    subtitle: Text('${r.time} · ${r.routine}'),
                    trailing: Text(c.game.habits.state(r, date) == 'unknown'
                        ? 'Pending'
                        : c.game.habits.state(r, date)),
                    onTap: date == dateOnly(now)
                        ? () => objectDetails(context, c, r)
                        : null)
            ]));
      });
}

class CalendarEditor extends StatefulWidget {
  final DateTime date;
  final CalendarItem? item;
  final DateTime? occurrence;
  final bool notifications;
  const CalendarEditor(
      this.date, this.item, this.occurrence, this.notifications,
      {super.key});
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
    kind = item?.kind ?? 'Task';
    name = item?.name ?? '';
    description = item?.description ?? '';
    category = item?.category ?? 'Personal';
    priority = item?.priority ?? 'Normal';
    repeat = item?.repeat ?? 'Once';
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
                  choice('Type', kind, ['Task', 'Habit', 'Event'], (v) {
                    kind = v;
                    repeat = v == 'Habit' ? 'Daily' : 'Once';
                  }),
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
                Wrap(children: [
                  TextButton.icon(
                      onPressed: pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(dayKey(when))),
                  TextButton.icon(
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
                ]
              ]))));
}
