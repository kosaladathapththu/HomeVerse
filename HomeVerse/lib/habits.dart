import 'game.dart';

/// Local calendar arithmetic avoids daylight-saving duration drift.
int calendarDay(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2000)).inDays;

String adventure(String routine) => switch (routine) {
      'Morning' => 'Morning Adventure',
      'Leaving home' => 'Ready to Leave',
      'Evening' => 'Evening Adventure',
      _ => routine
    };

class Responsibility {
  final String id, name, description, room, object, category, routine;
  final String recurrence, start, time, priority;
  final List<int> weekdays;
  final int interval, xp, coins;
  final double? x, y;
  bool active, reminder;
  final bool safety;
  bool get requiresCheck =>
      safety ||
      const {
        'iron',
        'door',
        'lamp',
        'window',
        'tap',
        'cooker',
        'charger',
        'fridge'
      }.contains(object);
  Responsibility(
      {required this.id,
      required this.name,
      required this.room,
      this.description = '',
      this.object = 'desk',
      this.category = 'Home care',
      this.routine = 'Anytime',
      this.recurrence = 'Daily',
      this.start = '',
      this.time = '09:00',
      this.priority = 'Normal',
      this.weekdays = const [],
      this.interval = 1,
      this.xp = 20,
      this.coins = 10,
      this.x,
      this.y,
      this.active = true,
      this.reminder = false,
      this.safety = false});

  factory Responsibility.fromJson(Map<String, dynamic> j) => Responsibility(
      id: j['id'] as String,
      name: j['name'] as String,
      room: j['room'] as String,
      description: j['description'] ?? '',
      object: j['object'] ?? 'desk',
      category: j['category'] ?? 'Home care',
      routine: j['routine'] ?? 'Anytime',
      recurrence: j['recurrence'] ?? 'Daily',
      start: j['start'] ?? '',
      time: j['time'] ?? '09:00',
      priority: j['priority'] ?? 'Normal',
      weekdays: List<int>.from(j['weekdays'] ?? []),
      interval: asInt(j['interval'], 1),
      xp: asInt(j['xp'], 20),
      coins: asInt(j['coins'], 10),
      x: j['x'] == null ? null : asDouble(j['x']),
      y: j['y'] == null ? null : asDouble(j['y']),
      active: j['active'] ?? true,
      reminder: j['reminder'] ?? false,
      safety: j['safety'] ?? false);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'room': room,
        'object': object,
        'category': category,
        'routine': routine,
        'recurrence': recurrence,
        'start': start,
        'time': time,
        'priority': priority,
        'weekdays': weekdays,
        'interval': interval,
        'xp': xp,
        'coins': coins,
        'x': x,
        'y': y,
        'active': active,
        'reminder': reminder,
        'safety': safety
      };

  bool due(DateTime now) {
    if (!active) return false;
    final anchor = DateTime.tryParse(start) ?? dateOnly(now);
    final days = calendarDay(now) - calendarDay(anchor);
    if (days < 0) return false;
    return switch (recurrence) {
      'Weekly' => now.weekday == anchor.weekday,
      'Weekdays' => weekdays.contains(now.weekday),
      'Interval' => days % (interval < 1 ? 1 : interval) == 0,
      'Once' => days == 0,
      'Optional' => false,
      _ => true,
    };
  }
}

const timedRoutines = ['Morning', 'Leaving home', 'Afternoon', 'Evening'];
const routineNames = [...timedRoutines, 'Anytime'];
const dayModes = ['Normal', 'Busy', 'Rest', 'Away'];

String routineAt(DateTime local) => switch (local.hour) {
      < 5 => 'Evening',
      < 9 => 'Morning',
      < 12 => 'Leaving home',
      < 18 => 'Afternoon',
      _ => 'Evening'
    };

({double x, double y}) responsibilityPosition(
    Responsibility r, int index, int total) {
  final rows = (total / 4).ceil().clamp(1, 1000);
  return (
    x: (r.x ?? .16 + (index % 4) * .21).clamp(.08, .92),
    y: (r.y ?? .28 + (index ~/ 4) * (.54 / rows)).clamp(.08, .92)
  );
}

const objectKinds = [
  'bed',
  'pillows',
  'lamp',
  'clothes',
  'curtains',
  'charger',
  'sofa',
  'tv',
  'surface',
  'cushions',
  'bin',
  'sink',
  'utensils',
  'cooker',
  'fridge',
  'tap',
  'bathroom',
  'toiletries',
  'desk',
  'computer',
  'books',
  'study',
  'washer',
  'iron',
  'equipment',
  'plant',
  'garden',
  'door',
  'window',
  'bag'
];

/// Starter definitions are offered for selection, never silently activated.
List<Responsibility> roomSuggestions(Map<String, dynamic> room) {
  final roomId = room['id'].toString();
  final definitions = <(String, String, String, bool)>[
    ...switch (room['type']) {
      'Bedroom' => [
          ('Make the bed', 'bed', 'Morning', false),
          ('Organize pillows', 'pillows', 'Morning', false),
          ('Organize clothes', 'clothes', 'Morning', false),
          ('Open curtains', 'curtains', 'Morning', false),
          ('Check electrical devices', 'charger', 'Leaving home', true),
          ('Prepare for sleep', 'bed', 'Evening', false)
        ],
      'Living room' => [
          ('Organize furniture', 'sofa', 'Evening', false),
          ('Switch off television', 'tv', 'Evening', true),
          ('Clean the room', 'surface', 'Evening', false),
          ('Organize cushions', 'cushions', 'Evening', false),
          ('Dispose of rubbish', 'bin', 'Evening', false)
        ],
      'Kitchen' => [
          ('Wash dishes', 'sink', 'Evening', false),
          ('Clean kitchen surfaces', 'surface', 'Evening', false),
          ('Dispose of food waste', 'bin', 'Evening', false),
          ('Organize utensils', 'utensils', 'Evening', false),
          (
            'Confirm cooking appliances switched off',
            'cooker',
            'Leaving home',
            true
          ),
          ('Confirm refrigerator door closed', 'fridge', 'Leaving home', true)
        ],
      'Bathroom' => [
          ('Confirm taps turned off', 'tap', 'Leaving home', true),
          ('Clean the bathroom', 'bathroom', 'Anytime', false),
          ('Organize personal items', 'toiletries', 'Morning', false)
        ],
      'Study' || 'Study room' => [
          ('Organize the desk', 'desk', 'Evening', false),
          (
            'Switch off computer when appropriate',
            'computer',
            'Leaving home',
            true
          ),
          ('Disconnect unused chargers', 'charger', 'Leaving home', true),
          ('Organize books', 'books', 'Evening', false),
          ('Complete study routine', 'study', 'Anytime', false)
        ],
      'Utility room' => [
          ('Check laundry', 'washer', 'Anytime', false),
          ('Put away clothes', 'clothes', 'Evening', false),
          ('Confirm iron switched off', 'iron', 'Leaving home', true),
          ('Organize cleaning equipment', 'equipment', 'Anytime', false)
        ],
      'Garden' => [
          ('Water plants when needed', 'plant', 'Anytime', false),
          ('Remove rubbish', 'bin', 'Anytime', false),
          ('Maintain garden furniture', 'garden', 'Anytime', false)
        ],
      _ => <(String, String, String, bool)>[],
    },
    if (room['type'] != 'Garden') ...[
      ('Switch off unnecessary lights', 'lamp', 'Leaving home', true),
      ('Check windows', 'window', 'Leaving home', true),
      ('Confirm door locked', 'door', 'Leaving home', true),
      ('Prepare personal items for tomorrow', 'bag', 'Evening', false)
    ],
  ];
  return [
    for (var i = 0; i < definitions.length; i++)
      Responsibility(
          id: '$roomId-default-$i',
          name: definitions[i].$1,
          room: roomId,
          object: definitions[i].$2,
          routine: definitions[i].$3,
          safety: definitions[i].$4,
          start: dayKey(),
          recurrence: definitions[i].$2 == 'plant' ? 'Interval' : 'Daily',
          interval: definitions[i].$2 == 'plant' ? 7 : 1,
          xp: definitions[i].$2 == 'bin' ? 15 : 20,
          coins: definitions[i].$2 == 'bin' ? 5 : 10)
  ];
}

class HabitProgress {
  final List<Responsibility> definitions;
  final Map<String, String> states;
  final Map<String, String> deferred;
  DateTime? reminderTime(Responsibility r, DateTime date) {
    if (done(r, date) || ['na', 'skipped'].contains(state(r, date))) {
      return null;
    }
    final later = deferred[key(r, date)];
    if (later != null) return DateTime.tryParse(later);
    final parts = r.time.split(':');
    return DateTime(date.year, date.month, date.day,
        int.tryParse(parts.first) ?? 9, int.tryParse(parts.last) ?? 0);
  }

  final List<Map<String, dynamic>> history, transactions;
  final Set<String> bonuses, collectibles;
  final Map<String, List<Map<String, dynamic>>> plans;
  String modeDate, dayMode;
  String modeAt(DateTime now) =>
      modeDate == dayKey(now) && dayModes.contains(dayMode)
          ? dayMode
          : 'Normal';
  void setMode(String mode, DateTime now) {
    modeDate = dayKey(now);
    dayMode = mode;
  }

  int quietStart, quietEnd;
  HabitProgress(
      {List<Responsibility>? definitions,
      Map<String, String>? states,
      Map<String, String>? deferred,
      List<Map<String, dynamic>>? history,
      List<Map<String, dynamic>>? transactions,
      Set<String>? bonuses,
      Set<String>? collectibles,
      Map<String, List<Map<String, dynamic>>>? plans,
      this.modeDate = '',
      this.dayMode = 'Normal',
      this.quietStart = 22,
      this.quietEnd = 7})
      : definitions = definitions ?? [],
        deferred = deferred ?? {},
        states = states ?? {},
        history = history ?? [],
        transactions = transactions ?? [],
        bonuses = bonuses ?? {},
        collectibles = collectibles ?? {},
        plans = plans ?? {};
  factory HabitProgress.fromJson(Map<String, dynamic> j) => HabitProgress(
      definitions: maps(j['definitions']).map(Responsibility.fromJson).toList(),
      deferred: Map<String, String>.from(j["deferred"] ?? {}),
      states: Map<String, String>.from(j['states'] ?? {}),
      history: maps(j['history']),
      transactions: maps(j['transactions']),
      bonuses: Set<String>.from(j['bonuses'] ?? []),
      collectibles: Set<String>.from(j['collectibles'] ?? []),
      plans: (j['plans'] as Map? ?? {})
          .map((key, value) => MapEntry(key.toString(), maps(value))),
      modeDate: j['modeDate'] ?? '',
      dayMode: j['dayMode'] ?? 'Normal',
      quietStart: asInt(j['quietStart'], 22),
      quietEnd: asInt(j['quietEnd'], 7));
  Map<String, dynamic> toJson() => {
        'definitions': definitions.map((r) => r.toJson()).toList(),
        'states': states,
        'deferred': deferred,
        'history': history,
        'transactions': transactions,
        'bonuses': bonuses.toList(),
        'collectibles': collectibles.toList(),
        'plans': plans,
        'modeDate': modeDate,
        'dayMode': dayMode,
        'quietStart': quietStart,
        'quietEnd': quietEnd
      };
  String key(Responsibility r, DateTime now) => '${dayKey(now)}:${r.id}';
  List<Responsibility> scheduled(GameState g, DateTime now) => definitions
      .where((r) => r.due(now) && g.roomById(r.room) != null)
      .toList();

  void recordPlan(GameState g, DateTime now) {
    plans[dayKey(now)] = [
      for (final r in scheduled(g, now))
        {'id': r.id, 'name': r.name, 'routine': r.routine}
    ];
  }

  double completionRate(DateTime from, DateTime through) {
    var total = 0, completed = 0;
    for (final entry in plans.entries) {
      final date = DateTime.parse(entry.key);
      if (date.isBefore(dateOnly(from)) || date.isAfter(dateOnly(through))) {
        continue;
      }
      total += entry.value.length;
      completed += entry.value
          .where(
              (r) => history.any((h) => h['key'] == '${entry.key}:${r['id']}'))
          .length;
    }
    return total == 0 ? 0 : completed / total;
  }

  List<(String, int)> missed(DateTime before) {
    final counts = <String, int>{};
    for (final entry in plans.entries) {
      if (!DateTime.parse(entry.key).isBefore(dateOnly(before))) continue;
      for (final r in entry.value) {
        if (!history.any((h) => h['key'] == '${entry.key}:${r['id']}')) {
          final name = r['name'].toString();
          counts[name] = (counts[name] ?? 0) + 1;
        }
      }
    }
    return counts.entries.map((e) => (e.key, e.value)).toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  String state(Responsibility r, DateTime now) {
    final current = states[key(r, now)];
    if (current != null) return current;
    if (r.requiresCheck || r.due(now) || r.recurrence == 'Optional') {
      return 'unknown';
    }
    final previous = states.keys
        .where((k) =>
            k.endsWith(':${r.id}') &&
            k.substring(0, 10).compareTo(dayKey(now)) <= 0)
        .toList()
      ..sort();
    return previous.isEmpty ? 'unknown' : states[previous.last]!;
  }

  bool done(Responsibility r, DateTime now) =>
      history.any((h) => h['key'] == key(r, now));

  void mark(Responsibility r, String value, DateTime now) {
    if (!['unknown', 'na', 'skipped'].contains(value)) {
      throw ArgumentError('Invalid state');
    }
    deferred.remove(key(r, now));
    states[key(r, now)] = value;
  }

  bool complete(GameState g, Responsibility r, DateTime now) {
    if (!definitions.contains(r) ||
        !r.active ||
        g.roomById(r.room) == null ||
        (!r.due(now) && r.recurrence != 'Optional')) {
      return false;
    }
    final occurrence = key(r, now);
    deferred.remove(occurrence);
    states[occurrence] = 'confirmed';
    if (done(r, now)) {
      history.firstWhere((e) => e['key'] == occurrence)['confirmedAt'] =
          now.toIso8601String();
      return false;
    }
    history.add({
      'key': occurrence,
      'date': dayKey(now),
      'responsibility': r.id,
      'name': r.name,
      'room': r.room,
      'routine': r.routine,
      'confirmedAt': now.toIso8601String(),
      'xp': r.xp,
      'coins': r.coins
    });
    _award(g, occurrence, r.xp, r.coins, now);
    g.missionsDone++;
    g.roomById(r.room)!['lastCare'] = dayKey(now);
    for (final routine in timedRoutines) {
      final tasks =
          scheduled(g, now).where((t) => t.routine == routine).toList();
      if (tasks.isNotEmpty && tasks.every((t) => done(t, now))) {
        _bonus(g, '${dayKey(now)}:routine:$routine', 50, 25, now);
      }
    }
    g.unlockAlbum();
    return true;
  }

  void awardCalendar(GameState g, String key, DateTime now) {
    _bonus(g, 'calendar:$key', 20, 0, now);
  }

  void _award(GameState g, String id, int xp, int coins, DateTime now) {
    transactions.add({'id': id, 'date': dayKey(now), 'xp': xp, 'coins': coins});
    g.reward(xp, coins);
  }

  bool _bonus(GameState g, String id, int xp, int coins, DateTime now) {
    if (!bonuses.add(id)) return false;
    _award(g, id, xp, coins, now);
    return true;
  }

  (int, int) goal(GameState g, DateTime now) {
    // Skipped and non-applicable activities are not required for today's goal.
    // Neither status counts as completion or awards activity XP.
    final tasks = scheduled(g, now)
        .where((r) => !['na', 'skipped'].contains(state(r, now)))
        .toList();
    final target = g.dailyTarget == 0
        ? tasks.length
        : g.dailyTarget.clamp(0, tasks.length);
    return (tasks.where((r) => done(r, now)).length, target);
  }

  bool chest(GameState g, DateTime now) {
    final (progress, target) = goal(g, now);
    if (target == 0 || progress < target) return false;
    if (!_bonus(g, '${dayKey(now)}:chest', 40, 30, now)) return false;
    g.gems++;
    return true;
  }

  (int, String, String) weeklyProgress(DateTime now) {
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    final count = history.where((h) {
      final date = DateTime.parse(h['date'] as String);
      return !date.isBefore(monday) && !date.isAfter(dateOnly(now));
    }).length;
    return (
      count,
      '${dayKey(monday)}:weekly',
      ['flowers', 'lantern', 'herbs', 'bench'][monday.month % 4]
    );
  }

  bool weekly(GameState g, DateTime now) {
    final (count, key, prize) = weeklyProgress(now);
    if (count < 7 || !_bonus(g, key, 75, 50, now)) {
      return false;
    }

    g.awardFurniture(prize);
    g.addAlert('Weekly garden gift', itemById(prize).name);
    return true;
  }

  bool quiet(DateTime now) => quietStart == quietEnd
      ? false
      : quietStart < quietEnd
          ? now.hour >= quietStart && now.hour < quietEnd
          : now.hour >= quietStart || now.hour < quietEnd;
  int earned(String field, DateTime now) => transactions
      .where((t) => t['date'] == dayKey(now))
      .fold(0, (total, t) => total + asInt(t[field]));
}

String levelTitle(int level) => level >= GameState.maxLevel
    ? 'Dream House Architect'
    : level >= 90
        ? 'Estate Designer'
        : level >= 80
            ? 'Master Builder'
            : level >= 70
                ? 'Interior Designer'
                : level >= 60
                    ? 'Garden Designer'
                    : level >= 50
                        ? 'HomeVerse Master'
                        : level >= 30
                            ? 'Lifestyle Champion'
                            : level >= 20
                                ? 'Responsible Citizen'
                                : level >= 15
                                    ? 'Home Guardian'
                                    : level >= 10
                                        ? 'Habit Builder'
                                        : level >= 5
                                            ? 'Responsible Resident'
                                            : 'New Homekeeper';
