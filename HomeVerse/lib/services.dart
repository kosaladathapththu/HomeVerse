import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'game.dart';
import 'habits.dart' show adventure;
import 'storage.dart';

class ReminderService {
  final plugin = FlutterLocalNotificationsPlugin();
  bool ready = false;
  Future<void> init() async {
    if (kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      await plugin.initialize(const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false)));
      ready = true;
    } catch (e) {
      debugPrint('Reminder init: $e');
    }
  }

  Future<bool> permission() async {
    if (!ready) return false;
    try {
      if (Platform.isAndroid) {
        return await plugin
                .resolvePlatformSpecificImplementation<
                    AndroidFlutterLocalNotificationsPlugin>()
                ?.requestNotificationsPermission() ??
            true;
      }
      if (Platform.isIOS) {
        return await plugin
                .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin>()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> clear() async {
    if (ready) {
      try {
        await plugin.cancelAll();
      } catch (e) {
        debugPrint('$e');
      }
    }
  }

  Future<void> sync(GameState g) async {
    if (!ready) return;
    await clear();
    if (!g.notifications) return;
    final now = DateTime.now();
    const details = NotificationDetails(
        android: AndroidNotificationDetails(
            'homeverse_maintenance', 'HomeVerse reminders',
            channelDescription: 'Home care and appliance reminders',
            importance: Importance.high,
            priority: Priority.high),
        iOS: DarwinNotificationDetails());
    var id = 1;
    for (var day = 0; day < 7; day++) {
      final date = DateTime(now.year, now.month, now.day + day);
      for (final r in g.habits.scheduled(g, date).where(g.reminds)) {
        final parts = r.time.split(':');
        final when = DateTime(date.year, date.month, date.day,
            int.tryParse(parts.first) ?? 9, int.tryParse(parts.last) ?? 0);
        if (!when.isAfter(now) ||
            g.habits.quiet(when) ||
            g.habits.done(r, date) ||
            g.habits.state(r, date) == 'na') {
          continue;
        }
        try {
          await plugin.zonedSchedule(id++, adventure(r.routine), r.name,
              tz.TZDateTime.from(when, tz.UTC), details,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
        } catch (e) {
          debugPrint('Routine schedule: $e');
        }
      }
    }
    for (final a in g.appliances.take(50)) {
      final d = DateTime.tryParse(a['nextService']?.toString() ?? '');
      if (d == null) continue;
      var when =
          DateTime(d.year, d.month, d.day, 9).subtract(const Duration(days: 7));
      if (!when.isAfter(now)) when = now.add(const Duration(minutes: 1));
      try {
        await plugin.zonedSchedule(
            id++,
            'HomeVerse • Maintenance',
            '${a['name']} is due ${a['nextService']}.',
            tz.TZDateTime.from(when, tz.UTC),
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
      } catch (e) {
        debugPrint('Schedule: $e');
      }
    }
  }
}

class GameController extends ChangeNotifier {
  bool sawIntro = false;
  String? demoBedDay;
  bool laterBed = false;
  final LocalStore store;
  final ReminderService reminders;
  final AudioPlayer _audio = AudioPlayer();
  GameState game = GameState();
  String? accountId;
  Timer? _clock;
  bool loading = true;
  String? error;
  Future<void> _writes = Future.value();
  Future<void> _changes = Future.value();
  Future<void> _reminderWrites = Future.value();
  GameController(this.store, this.reminders) {
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (accountId == null) return;
      change((_) {}, clockTick: true).catchError((Object e) {
        error = 'Could not save reminders: $e';
      });
    });
  }
  Future<void> init() async {
    try {
      final id = await store.session();
      if (id != null) {
        final save = await store.load(id);
        if (save != null) {
          game = save;
          accountId = id;
          game.refreshAlerts();
          await persist();
          await syncReminders();
        } else {
          await store.setSession(null);
        }
      }
    } catch (e) {
      error = 'Unable to open local database: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> open(String id) async {
    await _changes.catchError((Object _) {});
    await _writes.catchError((Object _) {});
    await _reminderWrites;
    final loaded = await store.load(id);
    if (loaded == null) throw StateError('Account not found');
    await store.setSession(id);
    accountId = id;
    game = loaded;
    if (game.homeName.isNotEmpty) {
      demoBedDay = null;
      laterBed = false;
    }
    game.refreshAlerts();
    await persist();
    notifyListeners();
    await syncReminders();
  }

  Future<void> persist() {
    final id = accountId;
    if (id == null) return Future.value();
    final json = jsonEncode(game.toJson());
    final write = _writes.catchError((Object e) {
      debugPrint('Previous save: $e');
    }).then((_) => store.save(id, json));
    _writes = write;
    return write;
  }

  Future<void> change(void Function(GameState) fn,
      {bool reward = false, bool sync = false, bool clockTick = false}) {
    final operation = _changes.catchError((Object _) {}).then((_) async {
      final previous = jsonEncode(game.toJson());
      try {
        fn(game);
        game.refreshAlerts();
        if (clockTick && previous == jsonEncode(game.toJson())) return;
        await persist();
        error = null;
      } catch (e) {
        game = GameState.fromJson(
            Map<String, dynamic>.from(jsonDecode(previous) as Map));
        if (e is SaveConflict && accountId != null) {
          game = await store.load(accountId!) ?? game;
        }
        error = 'Could not save progress: $e';
        notifyListeners();
        rethrow;
      }
      notifyListeners();
      if (reward) await celebrate();
      if (sync) await syncReminders();
    });
    _changes = operation;
    return operation;
  }

  Future<void> celebrate() async {
    if (game.haptics) {
      try {
        await HapticFeedback.mediumImpact();
      } catch (_) {}
    }
    if (game.sound) {
      try {
        await _audio.play(AssetSource('audio/reward.wav'));
      } catch (_) {}
    }
  }

  Future<void> syncReminders() {
    final snapshot = GameState.fromJson(Map<String, dynamic>.from(
        jsonDecode(jsonEncode(game.toJson())) as Map));
    _reminderWrites = _reminderWrites.catchError((Object e) {
      debugPrint('$e');
    }).then((_) => reminders.sync(snapshot));
    return _reminderWrites;
  }

  Future<void> logout() async {
    await _changes.catchError((Object _) {});
    await _writes.catchError((Object _) {});
    await _reminderWrites;
    await store.setSession(null);
    await reminders.clear();
    accountId = null;
    game = GameState();
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await _changes.catchError((Object _) {});
    final id = accountId;
    if (id == null) return;
    await _writes.catchError((Object _) {});
    await _reminderWrites;
    await reminders.clear();
    await store.delete(id);
    try {
      if (!kIsWeb) {
        final base = await getApplicationDocumentsDirectory();
        final folder = Directory(p.join(base.path, 'homeverse_photos', id));
        if (await folder.exists()) await folder.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('Photo cleanup: $e');
    }
    accountId = null;
    game = GameState();
    notifyListeners();
  }

  Future<String?> photo(ImageSource source) async {
    final file = await ImagePicker()
        .pickImage(source: source, maxWidth: 1200, imageQuality: 82);
    if (file == null) return null;
    if (kIsWeb) {
      final bytes = await file.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        throw StateError('Choose a photo smaller than 5 MB.');
      }
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    }
    final base = await getApplicationDocumentsDirectory();
    final folder =
        Directory(p.join(base.path, 'homeverse_photos', accountId ?? 'guest'));
    await folder.create(recursive: true);
    final dst = p.join(folder.path, '${newId()}.jpg');
    await File(file.path).copy(dst);
    return dst;
  }

  @override
  void dispose() {
    _clock?.cancel();
    _audio.dispose();
    super.dispose();
  }
}
