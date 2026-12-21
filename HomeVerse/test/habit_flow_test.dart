import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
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
  bool fail = false;
  @override
  Future<void> save(String id, String json) async {
    if (fail) throw StateError('Simulated storage failure');
    saved = json;
  }
}

void main() {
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
    expect(find.text('Current state · unknown'), findsOneWidget);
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
    expect(find.text('Your daily rhythm'), findsOneWidget);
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
