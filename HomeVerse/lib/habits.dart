import 'game.dart';

/// Local calendar arithmetic avoids daylight-saving duration drift.
int calendarDay(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2000)).inDays;

class Responsibility {
  final String id, name, description, room, object, category, routine;
  final String recurrence, start, time, priority;
  final List<int> weekdays;
  final int interval, xp, coins;
  bool active, reminder;
  final bool safety;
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

const routineNames = ['Morning', 'Leaving home', 'Evening', 'Anytime'];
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
  final List<Map<String, dynamic>> history, transactions;
  final Set<String> bonuses, collectibles;
  int quietStart, quietEnd;
  HabitProgress(
      {List<Responsibility>? definitions,
      Map<String, String>? states,
      List<Map<String, dynamic>>? history,
      List<Map<String, dynamic>>? transactions,
      Set<String>? bonuses,
      Set<String>? collectibles,
      this.quietStart = 22,
      this.quietEnd = 7})
      : definitions = definitions ?? [],
        states = states ?? {},
        history = history ?? [],
        transactions = transactions ?? [],
        bonuses = bonuses ?? {},
        collectibles = collectibles ?? {};
  factory HabitProgress.fromJson(Map<String, dynamic> j) => HabitProgress(
      definitions: maps(j['definitions']).map(Responsibility.fromJson).toList(),
      states: Map<String, String>.from(j['states'] ?? {}),
      history: maps(j['history']),
      transactions: maps(j['transactions']),
      bonuses: Set<String>.from(j['bonuses'] ?? []),
      collectibles: Set<String>.from(j['collectibles'] ?? []),
      quietStart: asInt(j['quietStart'], 22),
      quietEnd: asInt(j['quietEnd'], 7));
  Map<String, dynamic> toJson() => {
        'definitions': definitions.map((r) => r.toJson()).toList(),
        'states': states,
        'history': history,
        'transactions': transactions,
        'bonuses': bonuses.toList(),
        'collectibles': collectibles.toList(),
        'quietStart': quietStart,
        'quietEnd': quietEnd
      };
  String key(Responsibility r, DateTime now) => '${dayKey(now)}:${r.id}';
  List<Responsibility> scheduled(GameState g, DateTime now) => definitions
      .where((r) => r.due(now) && g.roomById(r.room) != null)
      .toList();
  String state(Responsibility r, DateTime now) =>
      states[key(r, now)] ?? 'unknown';
  bool done(Responsibility r, DateTime now) =>
      history.any((h) => h['key'] == key(r, now));

  void mark(Responsibility r, String value, DateTime now) {
    if (!['unknown', 'na'].contains(value))
      throw ArgumentError('Invalid state');
    states[key(r, now)] = value;
  }

  bool complete(GameState g, Responsibility r, DateTime now) {
    if (!definitions.contains(r) ||
        !r.active ||
        g.roomById(r.room) == null ||
        (!r.due(now) && r.recurrence != 'Optional')) return false;
    final occurrence = key(r, now);
    states[occurrence] = 'confirmed';
    if (done(r, now)) return false;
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
    for (final routine in routineNames.take(3)) {
      final tasks =
          scheduled(g, now).where((t) => t.routine == routine).toList();
      if (tasks.isNotEmpty && tasks.every((t) => done(t, now))) {
        _bonus(g, '${dayKey(now)}:routine:$routine', 50, 25, now);
      }
    }
    if (history.length >= 1) collectibles.add('First bloom');
    if (history.length >= 7) collectibles.add('Cozy fern');
    if (history.length >= 20) collectibles.add('Miniature cottage');
    if (g.level >= 5) collectibles.add('Homekeeper outfit');
    if (g.level >= 10) collectibles.add('Companion cat');
    if (g.level >= 15) collectibles.add('Garden expansion');
    return true;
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

  bool chest(GameState g, DateTime now) {
    final tasks = scheduled(g, now);
    if (tasks.isEmpty || !tasks.every((r) => done(r, now))) return false;
    if (!_bonus(g, '${dayKey(now)}:chest', 40, 30, now)) return false;
    g.gems++;
    return true;
  }

  bool weekly(GameState g, DateTime now) {
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    final count = history.where((h) {
      final date = DateTime.parse(h['date'] as String);
      return !date.isBefore(monday) && !date.isAfter(dateOnly(now));
    }).length;
    return count >= 7 && _bonus(g, '${dayKey(monday)}:weekly', 75, 50, now);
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

String levelTitle(int level) => level >= 50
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
