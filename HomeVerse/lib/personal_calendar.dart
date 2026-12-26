part of 'game.dart';

const calendarRepeats = [
  'Once',
  'Daily',
  'Weekdays',
  'Weekends',
  'Weekly',
  'Every two weeks',
  'Monthly',
  'Yearly'
];
const taskStates = ['Pending', 'Completed', 'Skipped', 'Postponed'];
const eventStates = [
  'Planning to go',
  'Not going',
  'Attended',
  'Did not attend',
  'Unconfirmed'
];

class CalendarItem {
  final String id, kind, name, description, category, priority, repeat;
  final DateTime when;
  final bool reminder;
  final int beforeMinutes, afterMinutes;
  CalendarItem(
      {required this.id,
      required this.name,
      required this.when,
      this.kind = 'Task',
      this.description = '',
      this.category = 'Personal',
      this.priority = 'Normal',
      this.repeat = 'Once',
      this.beforeMinutes = 0,
      this.afterMinutes = 0,
      this.reminder = false});
  bool get event => kind == 'Event';
  factory CalendarItem.fromJson(Map j) => CalendarItem(
      id: j['id'],
      kind: j['kind'],
      name: j['name'],
      description: j['description'],
      category: j['category'],
      priority: j['priority'],
      repeat: j['repeat'],
      when: DateTime.parse(j['when']),
      // Older task editors stored an unused event default of 15 minutes.
      beforeMinutes:
          asInt(j[j['kind'] == 'Event' ? 'beforeMinutes' : 'taskLead'])
              .clamp(0, 1440),
      afterMinutes: asInt(j['afterMinutes']).clamp(0, 1440),
      reminder: j['reminder']);
  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'name': name,
        'description': description,
        'category': category,
        'priority': priority,
        'repeat': repeat,
        'when': when.toIso8601String(),
        'beforeMinutes': beforeMinutes,
        if (!event) 'taskLead': beforeMinutes,
        'afterMinutes': afterMinutes,
        'reminder': reminder
      };
  bool due(DateTime date) {
    if (dateOnly(date).isBefore(dateOnly(when))) return false;
    return switch (repeat) {
      'Daily' => true,
      'Weekdays' => date.weekday <= 5,
      'Weekends' => date.weekday >= 6,
      'Every two weeks' => DateTime.utc(date.year, date.month, date.day)
                  .difference(DateTime.utc(when.year, when.month, when.day))
                  .inDays %
              14 ==
          0,
      'Weekly' => date.weekday == when.weekday,
      'Monthly' => date.day == when.day,
      'Yearly' => date.month == when.month && date.day == when.day,
      _ => dayKey(date) == dayKey(when)
    };
  }
}

class CalendarOccurrence {
  final CalendarItem item;
  final String key, status;
  final DateTime when;
  CalendarOccurrence(this.item, this.key, this.when, this.status);
  bool get confirmed => status == 'Completed' || status == 'Attended';
  bool get active =>
      ['Pending', 'Planning to go', 'Postponed'].contains(status);
}

class PersonalCalendar {
  final Map<String, CalendarItem> series = {};
  // Original dates identify occurrences even when their actual dates change.
  final Map<String, CalendarItem> exceptions = {};
  final Map<String, String> states = {};
  final Set<String> deleted = {};
  PersonalCalendar();
  PersonalCalendar.fromJson(Map j) {
    for (final row in maps(j['series'])) {
      final item = CalendarItem.fromJson(row);
      series[item.id] = item;
    }
    (j['exceptions'] as Map? ?? {}).forEach(
        (key, value) => exceptions[key] = CalendarItem.fromJson(value));
    states.addAll(Map<String, String>.from(j['states'] ?? {}));
    deleted.addAll(List<String>.from(j['deleted'] ?? []));
  }
  Map<String, dynamic> toJson() => {
        'series': series.values.map((i) => i.toJson()).toList(),
        'exceptions': exceptions.map((k, v) => MapEntry(k, v.toJson())),
        'states': states,
        'deleted': deleted.toList()
      };

  List<CalendarOccurrence> agenda(DateTime date, DateTime now) {
    final result = <CalendarOccurrence>[];
    void add(CalendarItem item, String key) {
      final time = DateTime(
          date.year, date.month, date.day, item.when.hour, item.when.minute);
      var status = states[key] ?? (item.event ? 'Planning to go' : 'Pending');
      if (item.event && status == 'Planning to go' && time.isBefore(now)) {
        status = 'Unconfirmed';
      }
      result.add(CalendarOccurrence(item, key, time, status));
    }

    for (final item in series.values) {
      final key = '${item.id}:${dayKey(date)}';
      if (item.due(date) &&
          !exceptions.containsKey(key) &&
          !deleted.contains(key)) {
        add(item, key);
      }
    }
    for (final e in exceptions.entries) {
      if (dayKey(e.value.when) == dayKey(date)) add(e.value, e.key);
    }
    result.sort((a, b) => a.when.compareTo(b.when));
    return result;
  }

  void remove(CalendarOccurrence o, {bool entire = false}) {
    if (entire || series[o.item.id]?.repeat == 'Once') {
      series.remove(o.item.id);
      exceptions.removeWhere((_, v) => v.id == o.item.id);
      states.removeWhere((k, _) => k.startsWith('${o.item.id}:'));
      deleted.removeWhere((k) => k.startsWith('${o.item.id}:'));
    } else {
      deleted.add(o.key);
      exceptions.remove(o.key);
      states.remove(o.key);
    }
  }

  void reschedule(CalendarOccurrence o, CalendarItem edited) {
    if (!series.containsKey(o.item.id) ||
        edited.id != o.item.id ||
        deleted.contains(o.key)) {
      throw StateError('Entry changed');
    }
    exceptions[o.key] = edited;
    if (edited.when != o.when && !o.confirmed) {
      states[o.key] = edited.event ? 'Planning to go' : 'Postponed';
    }
  }

  void mark(GameState g, CalendarOccurrence o, String status, DateTime now) {
    final current =
        agenda(o.when, now).where((v) => v.key == o.key).firstOrNull;
    if (current == null ||
        !(current.item.event ? eventStates : taskStates).contains(status)) {
      throw StateError('Invalid calendar update');
    }
    final confirmed = status == 'Completed' || status == 'Attended';
    if ((confirmed || status == 'Did not attend') &&
        (current.item.event
            ? current.when.isAfter(now)
            : dateOnly(current.when).isAfter(dateOnly(now)))) {
      throw StateError('This occurrence is still in the future.');
    }
    if (series[o.item.id]!.repeat != 'Once') {
      exceptions[o.key] = CalendarItem.fromJson(
          {...current.item.toJson(), 'when': current.when.toIso8601String()});
    }
    states[o.key] = status;
    if (confirmed) g.habits.awardCalendar(g, o.key, now);
  }
}
