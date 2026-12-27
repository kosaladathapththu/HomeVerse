import 'package:homeverse/profile_albums.dart';
import 'package:homeverse/player_screens.dart'
    show ProfileScreen, SettingsScreen;
import 'package:homeverse/home_screens.dart'
    show BuilderScreen, RoomCanvas, HomeScreen;
import 'package:homeverse/dream_house.dart';
import 'dart:convert';
import 'package:homeverse/main.dart' show HomeVerseApp;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/backup.dart';
import 'package:homeverse/collection_screen.dart';
import 'package:homeverse/habits.dart';
import 'package:homeverse/habit_screens.dart';
import 'package:homeverse/services.dart';
import 'package:homeverse/storage.dart';
import 'package:homeverse/theme.dart';
import 'package:homeverse/world.dart';
import 'package:sqflite/sqflite.dart';

class RecordingDatabase implements DatabaseExecutor {
  final commands = <String>[];
  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) async {
    commands.add(sql);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MemoryStore extends LocalStore {
  String? saved;
  @override
  Future<String> guest() async => 'test';
  @override
  Future<void> setSession(String? id) async {}
  @override
  Future<GameState?> load(String id) async => saved == null
      ? (GameState()
        ..sound = false
        ..haptics = false)
      : GameState.fromJson(jsonDecode(saved!));
  bool fail = false;
  @override
  Future<void> save(String id, String json) async {
    if (fail) throw StateError('Simulated storage failure');
    saved = json;
  }
}

void main() {
  testWidgets('Home, Build and the entered room share the decorated floor',
      (tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GameController(MemoryStore(), ReminderService());
    c.game.createHome('Home', 'House', ['Bedroom', 'Kitchen']);
    final room = c.game.activeRoom;
    c.game.habits.definitions.add(Responsibility(
        id: 'bed-task',
        name: 'Make bed',
        room: room,
        object: 'bed',
        start: dayKey()));
    c.game.appliances
        .add({'id': 'fan', 'room': room, 'type': 'Ceiling fan', 'name': 'Fan'});
    expect(c.game.place('bed', room, .3, .5), isTrue);
    c.game.placements.single['rotation'] = 1;
    for (final view in <Widget>[
      HouseWorld(c, overview: true),
      RoomCanvas(c, room),
      WorldRoomScreen(c, room)
    ]) {
      await tester.pumpWidget(MaterialApp(
          theme: homeTheme(),
          home: Scaffold(
              body: Align(alignment: Alignment.topCenter, child: view))));
      await tester.pumpAndSettle();
      final bed = tester.widget<FloorFurniture>(find.byType(FloorFurniture));
      expect(bed.art, 'bed');
      expect(bed.flipped, isTrue);
      expect(
          find.descendant(
              of: find.byType(RoomStage),
              matching: find.byType(HabitObjectSprite)),
          findsNothing);
    }
    await tester.tap(find.byType(FloorFurniture));
    await tester.pumpAndSettle();
    expect(find.text('I completed this in real life'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    for (final channel in [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global'
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channel), (_) async => 1);
    }
  });
  for (final label in ['Display name', 'Home name', 'Rename room']) {
    testWidgets('rename dialog $label', (tester) async {
      final store = MemoryStore();
      final c = GameController(store, ReminderService())..accountId = 'test';
      c.game
        ..sound = false
        ..haptics = false
        ..createHome('Home', 'House', ['Bedroom']);
      final id = c.game.rooms.first['id'] as String;
      String read(GameState g) => label == 'Display name'
          ? g.name
          : label == 'Home name'
              ? g.homeName
              : g.roomById(id)!['name'] as String;
      var expected = read(c.game);
      await tester.pumpWidget(MaterialApp(
          theme: homeTheme(),
          home: label == 'Rename room'
              ? WorldRoomScreen(c, id)
              : SettingsScreen(c)));
      for (final action in ['Cancel', 'Save', 'Cancel']) {
        final button = find.text(label);
        if (label == 'Rename room') {
          await tester.scrollUntilVisible(button, 300,
              scrollable: find.byType(Scrollable).first);
          await tester.pumpAndSettle();
        }
        await tester.tap(button);
        await tester.pumpAndSettle();
        final field = find.byType(TextField);
        expect(tester.widget<TextField>(field).controller!.text, expected);
        await tester.enterText(
            field, action == 'Save' ? '  Maple  ' : 'Discard');
        await tester.tap(find.widgetWithText(
            action == 'Save' ? FilledButton : TextButton, action));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (action == 'Save') expected = 'Maple';
        expect(read(c.game), expected);
      }
      final restarted = GameController(store, ReminderService());
      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
      await restarted.open('test');
      expect(read(restarted.game), 'Maple');
      restarted.dispose();
    });
  }
  test('profile albums reflect saved unlocks without changing rewards', () {
    final game = GameState()..createHome('Home', 'House', ['Bedroom']);
    game.habits.collectibles.add(Treasure.cat.title);
    game.claimed.add('home');
    game.habits.bonuses.add('milestone:5');
    final before = jsonEncode(game.toJson());
    final albums = profileAlbums(game);
    expect(albums.map((a) => a.name), [
      'Plants',
      'Furniture',
      'Room Decor',
      'Home Building',
      'Pets',
      'Outfits',
      'Trophies',
      'Life rewards',
      'Arcade prizes',
      'Special Rewards'
    ]);
    expect(albums.every((a) => a.entries.isNotEmpty), isTrue);
    int unlocked(String name) =>
        albums.firstWhere((a) => a.name == name).unlocked;
    expect(unlocked('Home Building'), 1);
    expect(unlocked('Pets'), 1);
    expect(unlocked('Outfits'), 1);
    expect(unlocked('Trophies'), 1);
    expect(unlocked('Life rewards'), 0);
    expect(unlocked('Arcade prizes'), 0);
    expect(unlocked('Special Rewards'), 1);
    expect(jsonEncode(game.toJson()), before);
    game.habits.bonuses.add('played:cat');
    expect(profileAlbums(game).firstWhere((a) => a.name == 'Pets').unlocked, 2);

    // Previously claimed rewards must be reflected in the new albums.
    game.habits.bonuses
        .addAll(['life-gift:first-home-steps', 'arcade-prize:roomSorter']);
    game.xp = 700;
    final saved = jsonEncode(game.toJson());
    final updated = profileAlbums(game);
    expect(updated.firstWhere((a) => a.name == 'Outfits').unlocked, 3);
    expect(updated.firstWhere((a) => a.name == 'Life rewards').unlocked, 1);
    expect(updated.firstWhere((a) => a.name == 'Arcade prizes').unlocked, 1);
    expect(jsonEncode(game.toJson()), saved);
  });
  testWidgets('profile opens a locked album on mobile', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GameController(MemoryStore(), ReminderService());
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(), home: Scaffold(body: ProfileScreen(c))));
    await tester.pumpAndSettle();
    expect(find.text('Customize avatar'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Pets'), 180,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(tester.element(find.text('Pets')),
        alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pets'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 2 unlocked'), findsOneWidget);
    expect(find.text('Locked · Reach level 10'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  testWidgets('guest tutorial to chest, decoration and next morning',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryStore();
    final c = GameController(store, ReminderService())..loading = false;
    c.game.sound = false;
    c.game.haptics = false;
    await tester.pumpWidget(HomeVerseApp(controller: c));
    await tester.pumpAndSettle();
    Future<void> press(String text, {bool scroll = false}) async {
      final match = find.text(text);
      if (scroll) {
        await tester.scrollUntilVisible(match, 180,
            scrollable: find.byType(Scrollable).first);
        await tester.pumpAndSettle();
      }
      await tester.tap(match.first);
      await tester.pumpAndSettle();
    }

    await press('Enter bedroom');
    await press("Yes, I\u2019ve done it!");
    await press('Create my home');
    await press('Play offline as a guest', scroll: true);
    await press('Continue to rooms', scroll: true);
    await press('Create my home', scroll: true);
    await press('Done');
    expect(c.game.habits.history, hasLength(1));
    await press('Open chest');
    expect(c.game.gems, 1);
    await press('Today');
    await press('Collection');
    await press('Home');
    final now = DateTime.now();
    await c.change((g) {
      expect(g.habits.chest(g, now), false);
      expect(g.buy(itemById('lantern')), true);
      expect(g.place('lantern', g.activeRoom, .8, .8), true);
    });
    final restored = (await store.load('test'))!;
    expect(restored.placements.map((p) => p['item']),
        containsAll(['lantern', 'nightstand', 'plant', 'dining']));
    expect(restored.available('plant'), 0);
    expect(restored.habits.collectibles, contains('First bloom'));
    expect(restored.habits.chest(restored, now), false);
    final next = DateTime(now.year, now.month, now.day + 1);
    expect(restored.habits.goal(restored, next), (0, 1));
    expect(restored.habits.state(restored.habits.definitions.first, next),
        'unknown');
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  test('safety, goal and category preferences survive reload', () {
    final g = GameState()..createHome('Test', 'House', ['Bedroom']);
    final now = DateTime.now();
    final door = Responsibility(
        id: 'd',
        name: 'Lock',
        room: g.activeRoom,
        object: 'door',
        reminder: true);
    final bed =
        Responsibility(id: 'b', name: 'Bed', room: g.activeRoom, object: 'bed');
    g.habits.definitions.addAll([door, bed]);
    expect(door.requiresCheck, true);
    g.habits.mark(door, 'na', now);
    expect(g.habits.chest(g, now), false);
    g.habits.complete(g, bed, now);
    expect(g.habits.chest(g, now), true);
    g.mutedRoutines.add(door.routine);
    g.dailyTarget = 3;
    g.petBow = true;
    final saved = GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
    expect(saved.petBow, true);
    expect(saved.dailyTarget, 3);
    expect(saved.reminds(door), false);
  });
  testWidgets('Dream House connects saved rooms at level 100', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GameController(MemoryStore(), ReminderService());
    c.game.createHome('Cedar House', 'House', roomTypes);
    c.game.furnishNewHome();
    c.game.rooms.last['name'] = 'Library';
    c.game.xp = 9899;
    await tester
        .pumpWidget(MaterialApp(theme: homeTheme(), home: DreamHouse(c)));
    await tester.pumpAndSettle();
    expect(find.byType(RoomStage), findsNothing);
    await c.change((g) => g.reward(1, 0));
    await tester.pumpAndSettle();
    expect(find.byType(RoomStage), findsNWidgets(7));
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.byType(RoomPassages), findsOneWidget);
    await tester.ensureVisible(find.text('Garden').first);
    await tester.tap(find.text('Garden').first);
    await tester.pumpAndSettle();
    expect(tester.widget<WorldRoomScreen>(find.byType(WorldRoomScreen)).id,
        c.game.rooms[4]['id']);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  testWidgets('plant portraits occupy both collectible cards', (tester) async {
    final c = GameController(MemoryStore(), ReminderService());
    c.game.habits.collectibles.addAll(['First bloom', 'Cozy fern']);
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(),
        home: Scaffold(
            body: Row(children: [
          for (final t in [Treasure.bloom, Treasure.fern])
            SizedBox(width: 145, height: 185, child: CollectionTile(c, t))
        ]))));
    await tester.pumpAndSettle();
    for (final t in [Treasure.bloom, Treasure.fern]) {
      final art = find
          .byWidgetPredicate((w) => w is Image && w.semanticLabel == t.title);
      expect(tester.getSize(art).height, greaterThan(60));
    }
    c.dispose();
  });
  testWidgets('collectible cards open on mobile and save plant care',
      (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryStore();
    final c = GameController(store, ReminderService())..accountId = 'test';
    c.game.sound = false;
    c.game.haptics = false;
    c.game.habits.collectibles.addAll(Treasure.values.map((t) => t.title));
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(),
        home: Scaffold(
            body: Center(
                child: SizedBox(
                    width: 145,
                    height: 185,
                    child: CollectionTile(c, Treasure.bloom))))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grow a flower'));
    await tester.pumpAndSettle();
    expect(find.byType(CollectionScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Fertilizer +2'), 140);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fertilizer +2'));
    await tester.pumpAndSettle();
    expect(c.game.activity(Treasure.bloom).growth, 1);
    expect(store.saved, contains('activities'));
    for (final item in Treasure.values.skip(1)) {
      await tester.pumpWidget(MaterialApp(
          theme: homeTheme(),
          key: ValueKey(item),
          home: CollectionScreen(c, item)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    c.dispose();
  });
  test('v2 migration adds idempotent account-scoped tables', () async {
    final db = RecordingDatabase();
    await createHabitTables(db);
    expect(db.commands, hasLength(3));
    expect(db.commands.every((s) => s.contains('IF NOT EXISTS')), true);
    expect(
        db.commands
            .every((s) => s.contains('PRIMARY KEY(account_id, entry_key)')),
        true);
    expect(
        db.commands.any((s) => s.startsWith('DROP') || s.startsWith('DELETE')),
        false);
    await createHabitTables(db);
    expect(db.commands.take(3), db.commands.skip(3));
  });
  testWidgets('room object confirmation updates state and saves rewards once',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryStore();
    final c = GameController(store, ReminderService())..accountId = 'test';
    c.game.sound = false;
    c.game.haptics = false;
    final room = c.game.addRoom('My bedroom', 'Bedroom');
    final task = Responsibility(
        id: 'make-bed',
        name: 'Make the bed',
        room: room,
        object: 'bed',
        start: dayKey());
    c.game.habits.definitions.add(task);
    await tester.pumpWidget(
        MaterialApp(theme: homeTheme(), home: WorldRoomScreen(c, room)));
    await tester.pumpAndSettle();
    expect(find.byType(HabitObjectSprite), findsOneWidget);
    await tester.tap(find.byType(HabitObjectSprite));
    await tester.pumpAndSettle();
    expect(find.text('Status · TO CHECK'), findsOneWidget);
    await tester.tap(find.text('I completed this in real life'));
    await tester.pumpAndSettle();
    expect(c.game.habits.state(task, DateTime.now()), 'confirmed');
    expect(c.game.xp, 20);
    expect(store.saved, contains('make-bed'));
    await tester.tap(find.byType(HabitObjectSprite));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I completed this in real life'));
    await tester.pumpAndSettle();
    expect(c.game.xp, 20);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  testWidgets('Home decorates the previewed room with one tap and undo',
      (tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GameController(MemoryStore(), ReminderService());
    c.game.createHome('Home', 'House', ['Bedroom', 'Kitchen']);
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(),
        home: Scaffold(body: HomeScreen(c, onTab: (_) {}))));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Next room'));
    await tap(find.text('Decorate'));
    expect(c.game.activeRoom, c.game.rooms.last['id']);
    await tap(find.text('Modern bed'));
    expect(c.game.placements.single['room'], c.game.activeRoom);
    await tap(find.byTooltip('Undo'));
    expect(c.game.placements, isEmpty);
    final coins = c.game.coins;
    await tap(find.text('Auto'));
    await tap(find.text('Place together'));
    expect(c.game.placements, hasLength(3));
    expect(c.game.coins, coins);
    await tap(find.byTooltip('Undo'));
    expect(c.game.placements, isEmpty);
    await tap(find.text('Furniture'));
    await tester.enterText(find.byType(TextField), 'plant');
    await tester.pumpAndSettle();
    await tap(find.byTooltip('Choose spot for Indoor plant'));
    await tap(find.text('Quick place'));
    expect(c.game.placements.single['item'], 'plant');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  testWidgets('mobile build zoom, placement, editing and themes',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GameController(MemoryStore(), ReminderService());
    c.game.createHome('Home', 'House', ['Bedroom']);
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(),
        home: Scaffold(body: BuilderScreen(c, initialItem: 'bed'))));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    final camera = tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!;
    await tap(find.byTooltip('Zoom in'));
    expect(camera.value.getMaxScaleOnAxis(), greaterThan(1));
    await tap(find.byTooltip('Reset zoom'));
    expect(camera.value.getMaxScaleOnAxis(), 1);
    Future<void> place(Offset point) async {
      final canvas = find.byType(RoomCanvas);
      await tester.ensureVisible(canvas);
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getTopLeft(canvas) +
          floorPoint(tester.getSize(canvas), point));
      await tester.pumpAndSettle();
    }

    await place(const Offset(.5, .5));
    expect(c.game.placements, hasLength(1));
    await tap(find.text('Rotate'));
    expect(c.game.placements.single['rotation'], 1);
    await tap(find.text('Move'));
    await place(const Offset(.7, .7));
    expect(c.game.placements.single['x'], .7);
    await tap(find.text('Remove'));
    expect(c.game.available('bed'), 1);
    await tap(find.text('Meadow'));
    expect(c.game.roomById(c.game.activeRoom)!['floor'], 3);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  testWidgets('daily reminders retain existing controls', (tester) async {
    final c = GameController(MemoryStore(), ReminderService());
    await tester.pumpWidget(
        MaterialApp(theme: homeTheme(), home: HabitReminderSettings(c)));
    for (final label in [
      'Morning reminder',
      'Leaving home reminder',
      'Evening reminder',
      'Quiet hours',
      'Reminder categories',
      'Activity reminders'
    ]) {
      await tester.scrollUntilVisible(find.text(label), 150,
          scrollable: find.byType(Scrollable).first);
      expect(find.text(label), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  test('local routine boundaries and day-only modes survive reload', () {
    final today = DateTime(2026, 12, 25);
    expect(
        [4, 5, 8, 9, 11, 12, 17, 18, 23]
            .map((h) => routineAt(today.add(Duration(hours: h)))),
        [
          'Evening',
          'Morning',
          'Morning',
          'Leaving home',
          'Leaving home',
          'Afternoon',
          'Afternoon',
          'Evening',
          'Evening'
        ]);
    final habits = HabitProgress.fromJson({});
    expect(habits.modeAt(today), 'Normal');
    for (final mode in dayModes) {
      habits.setMode(mode, today);
      final saved = HabitProgress.fromJson(habits.toJson());
      expect(saved.modeAt(today), mode);
      expect(saved.modeAt(today.add(const Duration(days: 1))), 'Normal');
    }
  });

  testWidgets('Today focuses three, defers, skips and requires a safety check',
      (tester) async {
    final store = MemoryStore();
    final c = GameController(store, ReminderService())..accountId = 'test';
    final g = c.game
      ..sound = false
      ..haptics = false;
    final room = g.addRoom('Kitchen', 'Kitchen');
    for (int i = 0; i < 5; i++) {
      g.habits.definitions.add(Responsibility(
          id: 'item$i',
          name: 'Task $i',
          room: room,
          routine: i == 4 ? 'Afternoon' : 'Morning',
          safety: i == 4,
          time: '0$i:00'));
    }
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(), home: Scaffold(body: HabitDashboard(c))));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Select routine'));
    await tap(find.widgetWithText(CheckedPopupMenuItem<String>, 'Morning'));
    expect(find.byTooltip('More task actions'), findsNWidgets(3));
    await tap(find.text('Show 2 more'));
    expect(find.text('Task 4'), findsOneWidget);
    await tap(find.text('Show fewer'));
    await tap(find.byTooltip('More task actions').first);
    await tap(find.text('Skip Today'));
    expect(
        g.habits.state(g.habits.definitions.first, DateTime.now()), 'skipped');
    if (DateTime.now().hour != 23 || DateTime.now().minute < 45) {
      await tap(find.byTooltip('More task actions').first);
      await tap(find.text('Remind Later'));
      expect(g.habits.deferred, hasLength(1));
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, 800));
    await tester.pumpAndSettle();
    await tap(find.text('Away'));
    await tap(find.text('Safety checks'));
    await tap(find.text('Check'));
    expect(find.text('I checked and confirm'), findsOneWidget);
    await tap(find.text('Close'));
    await tap(find.byTooltip('Daily goal'));
    await tap(find.widgetWithText(CheckedPopupMenuItem<int>, '1 activity'));
    expect(g.dailyTarget, 1);
    expect(g.habits.transactions, isEmpty);
    expect(g.habits.chest(g, DateTime.now()), false);
    await tap(find.text('Check'));
    await tap(find.text('I checked and confirm'));
    expect(g.habits.history, hasLength(1));
    expect(find.text('Task 4'), findsNothing);
    await tap(find.text('Completed (1)'));
    expect(find.text('Task 4'), findsOneWidget);
    expect((await store.load('test'))!.habits.modeAt(DateTime.now()), 'Away');
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('dashboard and custom form fit a mobile viewport',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GameController(MemoryStore(), ReminderService());
    c.game.addRoom('Kitchen', 'Kitchen');
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(), home: Scaffold(body: HabitDashboard(c))));
    await tester.pumpAndSettle();
    expect(find.textContaining('Good '), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
        MaterialApp(theme: homeTheme(), home: ResponsibilityForm(c)));
    await tester.pumpAndSettle();
    expect(find.text('Create responsibility'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  testWidgets('gallery opens a renamed room with the correct environment',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = GameController(MemoryStore(), ReminderService());
    c.game.createHome('Oak House', 'House', roomTypes);
    c.game.rooms.last['name'] = 'Library';
    await tester.pumpWidget(MaterialApp(
        theme: homeTheme(),
        home: Scaffold(body: SingleChildScrollView(child: HouseWorld(c)))));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous room'));
    await tester.pumpAndSettle();
    expect(
        tester.widget<RoomBackdrop>(find.byType(RoomBackdrop)).type, 'Study');
    await tester.tap(find.text('Enter'));
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsOneWidget);
    expect(
        tester.widget<RoomBackdrop>(find.byType(RoomBackdrop)).type, 'Study');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
  test('failed writes restore pre-completion rewards and state', () async {
    final store = MemoryStore()..fail = true;
    final c = GameController(store, ReminderService())..accountId = 'test';
    final room = c.game.addRoom('Bedroom', 'Bedroom');
    final task = Responsibility(id: 'bed', name: 'Bed', room: room);
    c.game.habits.definitions.add(task);
    await expectLater(
        c.change((g) => g.habits.complete(g, task, DateTime.now())),
        throwsStateError);
    expect(c.game.xp, 0);
    expect(c.game.habits.history, isEmpty);
    expect(c.game.habits.transactions, isEmpty);
    c.dispose();
  });
  test('restore is account-scoped and only replaces progress after save',
      () async {
    final store = MemoryStore();
    final c = GameController(store, ReminderService())..accountId = 'test';
    addTearDown(c.dispose);
    c.game.name = 'Current';
    final incoming = GameState(name: 'Transferred', xp: 200);
    incoming.createHome('New home', 'House', ['Bedroom']);
    final text = BackupCodec.encode(incoming);

    await expectLater(
        c.restoreBackup(text, expectedAccount: 'other'), throwsStateError);
    expect(c.game.name, 'Current');
    expect(store.saved, isNull);

    store.fail = true;
    await expectLater(
        c.restoreBackup(text, expectedAccount: 'test'), throwsStateError);
    expect(c.game.name, 'Current');
    expect(c.saveRevision, 0);
    expect(store.saved, isNull);

    store.fail = false;
    await c.restoreBackup(text, expectedAccount: 'test');
    expect(c.accountId, 'test');
    expect(c.game.name, 'Transferred');
    expect(c.game.xp, 200);
    expect(c.saveRevision, 1);
    expect((await store.load('test'))!.homeName, 'New home');
  });

  test('concurrent confirmations serialize and save a single reward', () async {
    final store = MemoryStore();
    final c = GameController(store, ReminderService())..accountId = 'test';
    final room = c.game.addRoom('Bedroom', 'Bedroom');
    final task = Responsibility(id: 'bed', name: 'Bed', room: room);
    c.game.habits.definitions.add(task);
    await Future.wait([
      c.change((g) => g.habits.complete(g, task, DateTime.now())),
      c.change((g) => g.habits.complete(g, task, DateTime.now())),
    ]);
    expect(c.game.xp, 20);
    expect(c.game.habits.history, hasLength(1));
    expect(c.game.habits.transactions, hasLength(1));
    expect(store.saved, isNotNull);
    c.dispose();
  });
}
