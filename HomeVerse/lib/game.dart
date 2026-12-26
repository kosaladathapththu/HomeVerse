import 'dart:math';
import 'placement.dart';
import 'habits.dart';
part 'collection.dart';
part 'personal_calendar.dart';

String dayKey([DateTime? date]) {
  final d = date ?? DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}';
String textDate(String date) => date.isEmpty ? 'Not set' : date;
int asInt(dynamic x, [int fallback = 0]) => x is num ? x.toInt() : fallback;
double asDouble(dynamic x, [double fallback = 0]) =>
    x is num ? x.toDouble() : fallback;
List<Map<String, dynamic>> maps(dynamic x) =>
    (x as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();

class Item {
  final String id, name, category, art;
  final int price, level;
  const Item(this.id, this.name, this.category, this.art, this.price,
      {this.level = 1});
}

const starterFurniture = {
  'bed': 1,
  'plant': 1,
  'nightstand': 1,
  'coffee': 1,
  'chair': 2,
  'dining': 1,
  'towels': 1,
  'bench': 1,
  'hamper': 1,
  'reading': 1,
  'herbs': 1,
};

const furniture = [
  Item('bed', 'Modern bed', 'Furniture', 'bed', 150),
  Item('woodbed', 'Wooden bed', 'Furniture', 'woodbed', 120),
  Item('sofa', 'Cozy sofa', 'Furniture', 'sofa', 200),
  Item('wardrobe', 'Wardrobe', 'Furniture', 'wardrobe', 250, level: 2),
  Item('desk', 'Study desk', 'Furniture', 'desk', 180),
  Item('shelf', 'Bookshelf', 'Furniture', 'shelf', 120),
  Item('beanbag', 'Bean bag', 'Decor', 'beanbag', 80),
  Item('lamp', 'Bedside lamp', 'Lighting', 'lamp', 60),
  Item('plant', 'Indoor plant', 'Plants', 'plant', 50),
  Item('tv', 'TV unit', 'Furniture', 'tv', 280, level: 3),
  Item('dining', 'Dining table', 'Furniture', 'dining', 145),
  Item('coffee', 'Coffee table', 'Furniture', 'coffee', 85),
  Item('chair', 'Blue chair', 'Furniture', 'chair', 65),
  Item('stool', 'Sage stool', 'Furniture', 'stool', 35),
  Item('bench', 'Garden bench', 'Furniture', 'bench', 110),
  Item('nightstand', 'Nightstand', 'Furniture', 'nightstand', 70),
  Item('dresser', 'Blue dresser', 'Furniture', 'dresser', 165),
  Item('vanity', 'Sink vanity', 'Furniture', 'vanity', 155),
  Item('island', 'Kitchen island', 'Furniture', 'island', 195),
  Item('hamper', 'Laundry basket', 'Decor', 'hamper', 40),
  Item('towels', 'Towel stand', 'Decor', 'towels', 55),
  Item('mirror', 'Floor mirror', 'Decor', 'mirror', 75),
  Item('lantern', 'Patio lantern', 'Lighting', 'lantern', 45),
  Item('floorlamp', 'Floor lamp', 'Lighting', 'floorlamp', 90),
  Item('reading', 'Reading lamp', 'Lighting', 'reading', 50),
  Item('flowers', 'Flower box', 'Plants', 'flowers', 55),
  Item('hedge', 'Box hedge', 'Plants', 'hedge', 75),
  Item('herbs', 'Kitchen herbs', 'Plants', 'herbs', 30),
  Item('topiary', 'Topiary', 'Plants', 'topiary', 95),
  Item('washer', 'Washer', 'Appliances', 'washer', 190),
  Item('fridge', 'Refrigerator', 'Appliances', 'fridge', 210),
  Item('fan', 'Fan', 'Appliances', 'fan', 80),
  Item('ac', 'AC unit', 'Appliances', 'ac', 220),
  Item('heater', 'Water heater', 'Appliances', 'heater', 140),
];
final furnitureCategories = {
  'All',
  for (final item in furniture) item.category
};
Item itemById(String id) =>
    furniture.firstWhere((i) => i.id == id, orElse: () => furniture.first);
const applianceArt = {
  'Air conditioner': 'ac',
  'Refrigerator': 'fridge',
  'Washing machine': 'washer',
  'Water heater': 'heater',
  'Ceiling fan': 'fan',
  'Television': 'tv',
  'Other': 'login'
};
const roomTypes = [
  'Bedroom',
  'Living room',
  'Kitchen',
  'Bathroom',
  'Garden',
  'Utility room',
  'Study'
];
const roomIcons = {
  'Bedroom': 0,
  'Living room': 1,
  'Kitchen': 2,
  'Bathroom': 3,
  'Garden': 4,
  'Utility room': 5,
  'Study': 6
};

class Mission {
  final String id, name, detail;
  final int xp, coins, icon;
  const Mission(
      this.id, this.name, this.detail, this.xp, this.coins, this.icon);
}

const dailyMissions = [
  Mission('clean', 'Clean a room', 'Tidy your real home', 20, 10, 0),
  Mission('plants', 'Water your plants', 'Care for your greenery', 15, 5, 1),
  Mission('organize', 'Organize your belongings', 'Clear a surface or shelf',
      30, 15, 2),
  Mission('check', 'Check an appliance',
      'Inspect it safely; no electrical repair', 25, 10, 3),
  Mission('energy', 'Record energy usage', 'Add a real meter or usage reading',
      25, 10, 4),
];

class BadgeGoal {
  final String id, name, description;
  final int target, coins;
  const BadgeGoal(
      this.id, this.name, this.description, this.target, this.coins);
}

const goals = [
  BadgeGoal('home', 'First home', 'Create your first home', 1, 50),
  BadgeGoal('rooms', 'Room planner', 'Create 5 rooms', 5, 100),
  BadgeGoal('appliances', 'Appliance pro', 'Register 5 appliances', 5, 150),
  BadgeGoal('missions', 'Clean master', 'Complete 7 missions', 7, 100),
  BadgeGoal('service', 'Maintenance hero', 'Record 3 services', 3, 150),
  BadgeGoal('decor', 'Home decorator', 'Place 5 pieces of furniture', 5, 100),
  BadgeGoal('energy', 'Energy observer', 'Record 7 daily readings', 7, 150),
  BadgeGoal('streak', 'Daily player',
      'Complete all daily missions on 3 days in a row', 3, 150),
  BadgeGoal('level', 'Home manager', 'Reach level 5', 5, 200)
];

class GameState {
  String petName = 'Mochi';
  bool petBow = false;
  int dailyTarget = 0;
  static const dailyGroups = {
    'Morning': (minutes: 7 * 60, message: 'Did you finish your morning tasks?'),
    'Leaving home': (
      minutes: 8 * 60 + 30,
      message: 'Are you going outside today?'
    ),
    'Evening': (
      minutes: 19 * 60,
      message: 'Did you finish your evening tasks?'
    ),
  };
  final dailyTimes = <String, int>{};
  final dailyEnabled = <String>{};
  int dailyMinutes(String name) =>
      dailyTimes[name] ?? dailyGroups[name]!.minutes;

  final leavingTimes = <int>{};
  String leavingAnsweredDay = '';
  bool? goingOutside;
  void answerLeaving(bool answer, DateTime date) {
    leavingAnsweredDay = dayKey(date);
    goingOutside = answer;
  }

  Iterable<({DateTime when, String title, String body, String id})>
      routineAlerts(DateTime date) sync* {
    if (!notifications) return;
    final day = dayKey(date);
    final mode = habits.modeAt(date);
    // An advance alert or attendance prompt may fall on a different day.
    for (final offset in [-1, 0, 1]) {
      final source = DateTime(date.year, date.month, date.day + offset);
      for (final o in calendar.agenda(source, dateOnly(source))) {
        final item = o.item;
        if (!item.reminder) continue;
        if (!item.event &&
            (mode == 'Rest' ||
                mode == 'Away' ||
                (mode == 'Busy' && item.priority != 'High'))) {
          continue;
        }
        final before = o.when
            .subtract(Duration(minutes: item.event ? item.beforeMinutes : 0));
        final target = '${dayKey(source)}:${o.key}';
        if (o.active && dayKey(before) == day && !habits.quiet(before)) {
          yield (
            when: before,
            title: item.name,
            body: item.event
                ? 'Event · ${dayKey(source)} ${o.when.toString().substring(11, 16)}'
                : item.category,
            id: 'calendar-$target'
          );
        }
        if (item.event &&
            item.afterMinutes > 0 &&
            ['Planning to go', 'Unconfirmed'].contains(o.status)) {
          final after = o.when.add(Duration(minutes: item.afterMinutes));
          if (dayKey(after) == day && !habits.quiet(after)) {
            yield (
              when: after,
              title: item.name,
              body: 'Did you attend this event?',
              id: 'attendance-$target'
            );
          }
        }
      }
    }
    if (mode == 'Away') return;
    final tasks = habits
        .scheduled(this, date)
        .where((r) =>
            r.requiresCheck ||
            (mode != 'Rest' && (mode != 'Busy' || r.priority == 'High')))
        .toList();
    final individual = <(String, DateTime)>[];
    for (final r in tasks.where(reminds)) {
      final when = habits.reminderTime(r, date);
      if (when == null || habits.quiet(when)) continue;
      individual.add((r.routine, when));
      yield (
        when: when,
        title: adventure(r.routine),
        body: r.name,
        id: 'habit-${habits.key(r, date)}'
      );
    }
    for (final name in dailyGroups.keys) {
      final leaving = name == 'Leaving home';
      if (!dailyEnabled.contains(name) ||
          mutedRoutines.contains(name) ||
          (leaving && leavingAnsweredDay == day)) {
        continue;
      }
      if (!tasks.any((r) =>
          r.routine == name &&
          habits.reminderTime(r, date) != null &&
          !habits.deferred.containsKey(habits.key(r, date)))) {
        continue;
      }
      final times = <int>{dailyMinutes(name), if (leaving) ...leavingTimes};
      for (final minute in times.take(3)) {
        final when = DateTime(date.year, date.month, date.day, 0, minute);
        if (habits.quiet(when) ||
            individual.any((t) =>
                t.$1 == name && t.$2.difference(when).inMinutes.abs() < 30)) {
          continue;
        }
        yield (
          when: when,
          title: '$name reminder',
          body: dailyGroups[name]!.message,
          id: 'daily-$day-$name-$minute'
        );
      }
    }
  }

  final mutedRoutines = <String>{};
  bool reminds(Responsibility r) =>
      r.reminder && !mutedRoutines.contains(r.routine);
  static const maxLevel = 100;
  static const finalXp = (maxLevel - 1) * 100;
  bool get mansionUnlocked => xp >= finalXp;
  static const milestones = [
    (5, 'dresser'),
    (15, 'floorlamp'),
    (20, 'hedge'),
    (30, 'island'),
    (50, 'topiary'),
    (60, 'bench'),
    (70, 'vanity'),
    (80, 'sofa'),
    (90, 'tv'),
    (100, 'lantern')
  ];
  void grantMilestones() {
    for (final (gate, id) in milestones) {
      if (level >= gate && habits.bonuses.add('milestone:$gate')) {
        awardFurniture(id);
        addAlert(
            'Level $gate',
            gate == maxLevel
                ? 'Dream House unlocked! Explore your connected rooms from Home.'
                : '${itemById(id).name} unlocked in Build!');
      }
    }
  }

  final activities = <Treasure, CollectionGame>{};
  bool catFollows = false;
  final Map<String, int> matchStars = {};
  final Map<String, String> matchDays = {};
  PersonalCalendar calendar = PersonalCalendar();
  HabitProgress habits = HabitProgress();
  String name,
      homeName,
      homeType,
      selectedRoom,
      avatarHair,
      avatarOutfit,
      avatarTone;
  int xp, coins, gems, missionsDone, streak;
  bool sound, haptics, notifications;
  String lastFullDay;
  List<Map<String, dynamic>> rooms, appliances, placements, energy, alerts;
  final recentRewards = <String>[];
  void awardFurniture(String id) {
    owned[id] = (owned[id] ?? 0) + 1;
    recentRewards.remove(id);
    recentRewards.insert(0, id);
    if (recentRewards.length > 6) recentRewards.removeLast();
  }

  Map<String, int> owned;
  Set<String> completed, claimed;
  GameState(
      {this.name = 'Player',
      this.homeName = '',
      this.homeType = 'House',
      this.selectedRoom = '',
      this.avatarHair = 'Classic',
      this.avatarOutfit = 'Blue',
      this.avatarTone = 'Warm',
      this.xp = 0,
      this.coins = 250,
      this.gems = 0,
      this.missionsDone = 0,
      this.streak = 0,
      this.sound = true,
      this.haptics = true,
      this.notifications = false,
      this.lastFullDay = '',
      List<Map<String, dynamic>>? rooms,
      List<Map<String, dynamic>>? appliances,
      List<Map<String, dynamic>>? placements,
      List<Map<String, dynamic>>? energy,
      List<Map<String, dynamic>>? alerts,
      Map<String, int>? owned,
      Set<String>? completed,
      Set<String>? claimed})
      : rooms = rooms ?? [],
        appliances = appliances ?? [],
        placements = placements ?? [],
        energy = energy ?? [],
        alerts = alerts ?? [],
        owned = owned ?? Map.of(starterFurniture),
        completed = completed ?? {},
        claimed = claimed ?? {};
  factory GameState.fromJson(Map<String, dynamic> j) => GameState(
      name: j['name'] ?? 'Player',
      homeName: j['homeName'] ?? '',
      homeType: j['homeType'] ?? 'House',
      selectedRoom: j['selectedRoom'] ?? '',
      avatarHair: j['avatarHair'] ?? 'Classic',
      avatarOutfit: j['avatarOutfit'] ?? 'Blue',
      avatarTone: j['avatarTone'] ?? 'Warm',
      xp: asInt(j['xp']),
      coins: asInt(j['coins'], 250),
      gems: asInt(j['gems']),
      missionsDone: asInt(j['missionsDone']),
      streak: asInt(j['streak']),
      sound: j['sound'] ?? true,
      haptics: j['haptics'] ?? true,
      notifications: j['notifications'] ?? false,
      lastFullDay: j['lastFullDay'] ?? '',
      rooms: maps(j['rooms']),
      appliances: maps(j['appliances']),
      placements: maps(j['placements']),
      energy: maps(j['energy']),
      alerts: maps(j['alerts']),
      owned: {
        ...starterFurniture,
        for (final entry in (j['owned'] as Map? ?? {}).entries)
          entry.key.toString(): asInt(entry.value),
      },
      completed: Set<String>.from(j['completed'] ?? []),
      claimed: Set<String>.from(j['claimed'] ?? []))
    ..dailyTarget = asInt(j['dailyTarget']).clamp(0, 99)
    ..petName = j['petName'] ?? 'Mochi'
    ..petBow = j['petBow'] == true
    ..recentRewards.addAll(List<String>.from(j['recentRewards'] ?? []).take(6))
    ..leavingTimes.addAll(List<int>.from(j['leavingTimes'] ?? [])
        .where((v) => v >= 0 && v < 1440)
        .take(2))
    ..leavingAnsweredDay = j['leavingAnsweredDay'] ?? ''
    ..goingOutside = j['goingOutside']
    ..dailyEnabled.addAll(List<String>.from(j['dailyEnabled'] ?? []))
    ..dailyTimes.addAll(Map<String, int>.from(j['dailyTimes'] ?? {}))
    ..mutedRoutines.addAll(List<String>.from(j['mutedRoutines'] ?? []))
    ..catFollows = j['catFollows'] == true
    ..activities.addAll({
      for (final t in Treasure.values)
        if (j['activities']?[t.name] is Map)
          t: CollectionGame.load(t, j['activities'][t.name])
    })
    ..matchStars.addAll((j['matchStars'] as Map? ?? {})
        .map((k, v) => MapEntry(k.toString(), asInt(v))))
    ..matchDays.addAll(Map<String, String>.from(j['matchDays'] ?? {}))
    ..calendar = PersonalCalendar.fromJson(j['calendar'] ?? {})
    ..habits =
        HabitProgress.fromJson(Map<String, dynamic>.from(j['habits'] ?? {}))
    ..unlockAlbum();
  Map<String, dynamic> toJson() => {
        'calendar': calendar.toJson(),
        'habits': habits.toJson(),
        'activities': {
          for (final e in activities.entries) e.key.name: e.value.toJson()
        },
        'catFollows': catFollows,
        'dailyTarget': dailyTarget,
        'petName': petName,
        'petBow': petBow,
        'leavingTimes': leavingTimes.toList(),
        'leavingAnsweredDay': leavingAnsweredDay,
        'goingOutside': goingOutside,
        'dailyEnabled': dailyEnabled.toList(),
        'dailyTimes': dailyTimes,
        'mutedRoutines': mutedRoutines.toList(),
        'matchStars': matchStars,
        'matchDays': matchDays,
        'saveVersion': 2,
        'name': name,
        'homeName': homeName,
        'homeType': homeType,
        'selectedRoom': selectedRoom,
        'avatarHair': avatarHair,
        'avatarOutfit': avatarOutfit,
        'avatarTone': avatarTone,
        'xp': xp,
        'coins': coins,
        'gems': gems,
        'missionsDone': missionsDone,
        'streak': streak,
        'sound': sound,
        'haptics': haptics,
        'notifications': notifications,
        'lastFullDay': lastFullDay,
        'rooms': rooms,
        'appliances': appliances,
        'placements': placements,
        'energy': energy,
        'alerts': alerts,
        'owned': owned,
        'recentRewards': recentRewards,
        'completed': completed.toList(),
        'claimed': claimed.toList()
      };
  int get level => (1 + xp ~/ 100).clamp(1, maxLevel);
  int get levelXp => mansionUnlocked ? 100 : xp % 100;
  int get todayDone => dailyMissions.where((m) => isDone(m.id)).length;
  bool isDone(String id, [DateTime? d]) =>
      completed.contains('${dayKey(d)}:$id');
  int get unread => alerts.where((a) => a['read'] != true).length;
  Map<String, dynamic>? roomById(String id) {
    for (final r in rooms) {
      if (r['id'] == id) return r;
    }
    return null;
  }

  String roomName(String id) =>
      roomById(id)?['name']?.toString() ?? 'Unassigned';
  String get activeRoom => roomById(selectedRoom) != null
      ? selectedRoom
      : (rooms.isNotEmpty ? rooms.first['id'].toString() : '');
  int health(String id, [DateTime? now]) {
    final r = roomById(id);
    if (r == null) return 0;
    final when = DateTime.tryParse(r['lastCare']?.toString() ?? '') ??
        dateOnly(now ?? DateTime.now());
    final days = max(
        0, dateOnly(now ?? DateTime.now()).difference(dateOnly(when)).inDays);
    final overdue =
        appliances.where((a) => a['room'] == id && isDue(a, now)).length;
    return (100 - days * 3 - overdue * 8).clamp(0, 100).toInt();
  }

  int get homeHealth => rooms.isEmpty
      ? 0
      : (rooms.fold<int>(0, (s, r) => s + health(r['id'].toString())) /
              rooms.length)
          .round();
  bool isDue(Map<String, dynamic> a, [DateTime? now]) {
    final d = DateTime.tryParse(a['nextService']?.toString() ?? '');
    return d != null && !d.isAfter(dateOnly(now ?? DateTime.now()));
  }

  int get dueCount => appliances.where((a) => isDue(a)).length;
  int get applianceHealth => appliances.isEmpty
      ? 100
      : ((appliances.length - dueCount) / appliances.length * 100).round();
  void addAlert(String title, String message,
      {String kind = 'reward', String? unique}) {
    if (unique != null && alerts.any((a) => a['id'] == unique)) return;
    alerts.insert(0, {
      'id': unique ?? newId(),
      'title': title,
      'message': message,
      'kind': kind,
      'date': DateTime.now().toIso8601String(),
      'read': false
    });
    if (alerts.length > 200) alerts.removeLast();
  }

  void reward(int points, int money) {
    xp += points;
    coins += money;
  }

  void createHome(String title, String type, List<String> names) {
    if (homeName.isNotEmpty) throw StateError('Home already exists');
    if (title.trim().isEmpty || names.isEmpty) {
      throw ArgumentError('A home needs a name and at least one room');
    }
    homeName = title.trim();
    homeType = type;
    for (final n in names) {
      addRoom(n, n);
    }
    selectedRoom = rooms.first['id'].toString();
    addAlert('Welcome home!', 'Your starter home and 250 coins are ready.');
  }

  /// Only called during first setup. Existing layouts are never refurnished.
  void furnishNewHome() {
    const decor = <String, List<String>>{
      'Bedroom': ['nightstand', 'plant'],
      'Living room': ['coffee', 'chair'],
      'Kitchen': ['dining', 'herbs'],
      'Bathroom': ['towels'],
      'Utility room': ['hamper'],
      'Study': ['chair', 'reading'],
      'Garden': ['bench'],
    };
    for (final room in rooms) {
      final id = room['id'].toString();
      final pieces = decor[room['type']] ?? const <String>[];
      if (placements.any((p) => p['room'] == id)) continue;
      for (final (index, piece) in pieces.indexed) {
        final point = index == 0 ? (.22, .80) : (.85, .40);
        if (available(piece) > 0 &&
            clearFloor(point.$1, point.$2, roomObstacles(id))) {
          place(piece, id, point.$1, point.$2);
        }
      }
    }
  }

  String addRoom(String name, String type) {
    final id = newId();
    rooms.add({
      'id': id,
      'name': name,
      'type': type,
      'lastCare': dayKey(),
      'wall': 0,
      'floor': 0
    });
    if (selectedRoom.isEmpty) selectedRoom = id;
    return id;
  }

  bool completeMission(String id, {String? roomId, DateTime? now}) {
    final d = now ?? DateTime.now();
    final key = '${dayKey(d)}:$id';
    if (completed.contains(key)) return false;
    final m = dailyMissions.firstWhere((m) => m.id == id);
    if (id == 'energy' && !energy.any((e) => e['date'] == dayKey(d))) {
      return false;
    }
    completed.add(key);
    missionsDone++;
    reward(m.xp, m.coins);
    final room = roomById(roomId ?? activeRoom);
    if (room != null && ['clean', 'organize', 'plants'].contains(id)) {
      room['lastCare'] = dayKey(d);
    }
    addAlert('Mission completed', '${m.name} • +${m.xp} XP, +${m.coins} coins');
    if (dailyMissions.every((m) => isDone(m.id, d)) &&
        lastFullDay != dayKey(d)) {
      final previous = dayKey(DateTime(d.year, d.month, d.day - 1));
      streak = lastFullDay == previous ? streak + 1 : 1;
      lastFullDay = dayKey(d);
      reward(40, 30);
      gems += 1;
      addAlert(
          'Daily bonus!', 'All missions completed. +40 XP, +30 coins, +1 gem');
    }
    return true;
  }

  int available(String id) => max(
      0, (owned[id] ?? 0) - placements.where((p) => p['item'] == id).length);
  List<Map<String, dynamic>> roomObstacles(String room) {
    final tasks =
        habits.definitions.where((r) => r.active && r.room == room).toList();
    final devices = appliances.where((a) => a['room'] == room).toList();
    return [
      ...placements.where((p) => p['room'] == room),
      for (var i = 0; i < tasks.length; i++)
        {
          'id': tasks[i].id,
          'x': responsibilityPosition(tasks[i], i, tasks.length).x,
          'y': responsibilityPosition(tasks[i], i, tasks.length).y,
        },
      for (var i = 0; i < devices.length; i++)
        {
          'id': devices[i]['id'],
          'x': .12 + (i % 4) * .22,
          'y': .12 + (i ~/ 4) * .18,
        },
    ];
  }

  bool buy(Item item) {
    if (coins < item.price || level < item.level) return false;
    coins -= item.price;
    owned[item.id] = (owned[item.id] ?? 0) + 1;
    addAlert('New furniture', '${item.name} added to your inventory.');
    return true;
  }

  bool place(String item, String room, double x, double y) {
    x = snapFloor(x);
    y = snapFloor(y);
    if (roomById(room) == null || available(item) < 1) return false;
    if (!clearFloor(x, y, roomObstacles(room))) {
      throw StateError('Choose a clear floor tile.');
    }
    placements.add({
      'id': newId(),
      'item': item,
      'room': room,
      'x': x.clamp(0.05, .95),
      'y': y.clamp(.05, .95),
      'rotation': 0
    });
    return true;
  }

  void move(String id, double x, double y) {
    for (final p in placements) {
      if (p['id'] == id) {
        x = snapFloor(x);
        y = snapFloor(y);
        if (!clearFloor(x, y, roomObstacles(p['room'].toString()),
            ignore: id)) {
          throw StateError('Furniture overlaps another object or wall.');
        }
        p['x'] = x;
        p['y'] = y;
      }
    }
  }

  void rotate(String id) {
    for (final p in placements) {
      if (p['id'] == id) p['rotation'] = (asInt(p['rotation']) + 1) % 4;
    }
  }

  void removePlacement(String id) =>
      placements.removeWhere((p) => p['id'] == id);
  void addAppliance(Map<String, dynamic> a) {
    final copy = Map<String, dynamic>.from(a);
    copy['id'] = newId();
    copy['history'] = <Map<String, dynamic>>[];
    appliances.add(copy);
    addAlert('Appliance registered', copy['name'].toString(),
        kind: 'maintenance');
  }

  void editAppliance(String id, Map<String, dynamic> a) {
    final n = appliances.indexWhere((e) => e['id'] == id);
    if (n >= 0) appliances[n].addAll(a);
  }

  void service(String id, String notes, {DateTime? now}) {
    final a = appliances.firstWhere((e) => e['id'] == id);
    final d = now ?? DateTime.now();
    final history = maps(a['history']);
    final today = dayKey(d);
    if (history.any((h) => h['date'] == today)) {
      throw StateError('A service is already recorded today.');
    }
    history.insert(0, {'date': today, 'notes': notes});
    a['history'] = history;
    a['lastService'] = today;
    a['nextService'] =
        dayKey(dateOnly(d).add(Duration(days: asInt(a['interval'], 180))));
    reward(60, 30);
    addAlert('Service recorded', '${a['name']} • +60 XP', kind: 'maintenance');
  }

  void recordEnergy(String date, double kwh, double tariff) {
    if (!kwh.isFinite || kwh < 0 || !tariff.isFinite || tariff < 0) {
      throw ArgumentError('Invalid usage');
    }
    energy.removeWhere((e) => e['date'] == date);
    energy.add({'date': date, 'kwh': kwh, 'tariff': tariff});
    energy.sort((a, b) => a['date'].toString().compareTo(b['date'].toString()));
  }

  int badgeProgress(String id) => switch (id) {
        'home' => homeName.isNotEmpty ? 1 : 0,
        'rooms' => rooms.length,
        'appliances' => appliances.length,
        'missions' => missionsDone,
        'service' =>
          appliances.fold<int>(0, (s, a) => s + maps(a['history']).length),
        'decor' => placements.length,
        'energy' => energy.length,
        'streak' => streak,
        'level' => level,
        _ => 0
      };
  bool claim(BadgeGoal b) {
    if (claimed.contains(b.id) || badgeProgress(b.id) < b.target) return false;
    claimed.add(b.id);
    coins += b.coins;
    gems += 1;
    addAlert('Achievement unlocked', '${b.name} • +${b.coins} coins, +1 gem');
    return true;
  }

  void refreshAlerts() {
    unlockAlbum();
    grantMilestones();
    final now = DateTime.now();
    habits.recordPlan(this, now);
    if (notifications && !habits.quiet(now)) {
      for (final alert in routineAlerts(now)) {
        final elapsed = now.difference(alert.when);
        if (!elapsed.isNegative &&
            (!alert.id.startsWith('daily-') || elapsed.inMinutes < 15)) {
          addAlert(alert.title, alert.body, kind: 'routine', unique: alert.id);
        }
      }
    }
    for (final a in appliances) {
      if (isDue(a)) {
        addAlert('Maintenance due', '${a['name']} needs attention.',
            kind: 'maintenance', unique: 'due-${a['id']}-${a['nextService']}');
      }
    }
  }
}
