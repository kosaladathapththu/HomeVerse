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
import 'backup.dart';
import 'cloud_sync.dart';
import 'reminder_actions.dart';
import 'storage.dart';

class ReminderService {
  final FlutterLocalNotificationsPlugin plugin;
  ReminderService({FlutterLocalNotificationsPlugin? plugin})
      : plugin = plugin ?? FlutterLocalNotificationsPlugin();
  bool ready = false;
  Future<void> init() async {
    if (kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      await plugin.initialize(
          InitializationSettings(
              android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
              iOS: DarwinInitializationSettings(
                  requestAlertPermission: false,
                  requestBadgePermission: false,
                  requestSoundPermission: false,
                  notificationCategories: [
                    for (final habit in [false, true])
                      DarwinNotificationCategory(
                        habit ? 'homeverse-habit' : 'homeverse-review',
                        actions: [
                          DarwinNotificationAction.plain(
                            reviewReminderAction, 'Review',
                            options: {DarwinNotificationActionOption.foreground}),
                          if (habit)
                            DarwinNotificationAction.plain(
                              snoozeReminderAction, 'Remind in 15 min',
                              options: {DarwinNotificationActionOption.foreground}),
                        ]),
                  ])),
          onDidReceiveNotificationResponse: receive);
      final launch = await plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true &&
          launch?.notificationResponse != null) {
        receive(launch!.notificationResponse!);
      }
      ready = true;
    } catch (e) {
      debugPrint('Reminder init: $e');
    }
  }

  Future<bool> permission() async {
    if (kIsWeb) return true;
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

  final tapped = ValueNotifier<ReminderTap?>(null);
  void receive(NotificationResponse response) {
    final tap = ReminderTap.parse(response.payload, response.actionId);
    if (tap != null) tapped.value = tap;
  }

  Future<void> sync(GameState g, String owner) async {
    if (!ready) return;
    try {
      final ios = Platform.isIOS
          ? await plugin
              .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin>()
              ?.checkPermissions()
          : null;
      if (!g.notifications ||
          (ios != null && !ios.isEnabled && !ios.isProvisionalEnabled) ||
          (Platform.isAndroid &&
              await plugin
                      .resolvePlatformSpecificImplementation<
                          AndroidFlutterLocalNotificationsPlugin>()
                      ?.areNotificationsEnabled() ==
                  false)) {
        await clear();
        return;
      }
      final now = DateTime.now();
      final plan = notificationPlan(g, owner, now);
      final remaining = {for (final entry in plan) entry.id: entry};
      for (final existing in await plugin.pendingNotificationRequests()) {
        final desired = remaining[existing.id];
        if (desired != null &&
            desired.payload == existing.payload &&
            desired.title == existing.title &&
            desired.body == existing.body) {
          remaining.remove(existing.id);
        } else {
          await plugin.cancel(existing.id);
        }
      }
      if (Platform.isAndroid || Platform.isIOS) {
        try {
          final active = await plugin.getActiveNotifications();
          final current = {
            for (final a in g.routineAlerts(now)) notificationId(owner, a.id),
            for (final a in g.appliances)
              notificationId(owner, "service-${a['id']}")
          };
          for (final a in active) {
            if (a.id != null && !current.contains(a.id)) {
              await plugin.cancel(a.id!);
            }
          }
        } catch (e) {
          debugPrint('Active reminders unavailable: $e');
        }
      }
      for (final entry in remaining.values) {
        if (!entry.when.isAfter(DateTime.now())) continue;
        final habit = ReminderTap.parse(entry.payload, null)?.key
            .startsWith('habit-') ?? false;
        final details = NotificationDetails(
          android: AndroidNotificationDetails(
            'homeverse_maintenance', 'HomeVerse reminders',
            channelDescription: 'Calendar, home care and appliance reminders',
            importance: Importance.high,
            priority: Priority.high,
            actions: [
              const AndroidNotificationAction(reviewReminderAction, 'Review',
                  showsUserInterface: true),
              if (habit)
                const AndroidNotificationAction(
                    snoozeReminderAction, 'Remind in 15 min',
                    showsUserInterface: true),
            ]),
          iOS: DarwinNotificationDetails(
              categoryIdentifier: habit ? 'homeverse-habit' : 'homeverse-review'));
        try {
          await plugin.zonedSchedule(entry.id, entry.title, entry.body,
              tz.TZDateTime.from(entry.when, tz.UTC), details,
              payload: entry.payload,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
        } catch (e) {
          debugPrint('Schedule: $e');
        }
      }
    } catch (e) {
      debugPrint('Reminder sync: $e');
    }
  }
}

typedef ScheduledAlert = ({
  int id,
  String title,
  String body,
  String payload,
  DateTime when
});

int notificationId(String owner, String key) {
  int id = 17;
  for (final code in '$owner/$key'.codeUnits) {
    id = (id * 31 + code) & 0x7fffffff;
  }
  return id;
}

List<ScheduledAlert> notificationPlan(GameState g, String owner, DateTime now) {
  if (!g.notifications) return [];
  final result = <ScheduledAlert>[];
  final seen = <String>{};
  final ids = <int>{};
  void add(String key, String title, String body, DateTime when) {
    if (!when.isAfter(now) || g.habits.quiet(when) || !seen.add(key)) return;
    // Keep platform IDs stable across restarts and resolve collisions in this plan.
    int id = notificationId(owner, key);
    while (!ids.add(id)) {
      id = (id + 1) & 0x7fffffff;
    }
    result.add((
      id: id,
      title: title,
      body: body,
      when: when,
      payload: jsonEncode([owner, key, when.millisecondsSinceEpoch, reminderActionVersion])
    ));
  }

  for (var day = 0; day < 7; day++) {
    final date = DateTime(now.year, now.month, now.day + day);
    for (final alert in g.routineAlerts(date)) {
      add(alert.id, alert.title, alert.body, alert.when);
    }
  }
  for (final a in g.appliances.take(50)) {
    final d = DateTime.tryParse(a['nextService']?.toString() ?? '');
    if (d == null) continue;
    final when = DateTime(d.year, d.month, d.day - 7, 9);
    add('service-${a['id']}', 'HomeVerse · Maintenance',
        '${a['name']} is due ${a['nextService']}.', when);
  }
  result.sort((a, b) => a.when.compareTo(b.when));
  return result;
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
  int saveRevision = 0;
  CloudSession? cloud;
  String _lastDay = dayKey();
  Timer? _clock;
  bool loading = true;
  String? error;
  Future<void> _writes = Future.value();
  Future<void> _changes = Future.value();
  Future<void> _reminderWrites = Future.value();
  GameController(this.store, this.reminders) {
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (accountId == null) return;
      final newDay = _lastDay != dayKey();
      _lastDay = dayKey();
      change((_) {}, clockTick: !newDay, sync: newDay).catchError((Object e) {
        error = 'Could not save reminders: $e';
      });
      if (cloud != null && cloud!.pending == null) {
        unawaited(checkCloud());
      }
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
          // The local save is ready. Render the home while the serialized
          // notification scheduling work continues.
          loading = false;
          notifyListeners();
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
    disconnectCloud();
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
        if (clockTick && previous == jsonEncode(game.toJson())) {
          notifyListeners();
          return;
        }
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


  /// Opt-in, mobile-only synchronization. A private server is configured by
  /// the user; no connection or upload occurs on an ordinary local sign-in.
  Future<void> connectCloud(String endpoint, String key) async {
    if (kIsWeb) throw StateError('Cloud sync currently supports mobile only.');
    final owner = accountId;
    if (owner == null) throw StateError('Open a local profile first.');
    final transport = CloudTransport(endpoint, key);
    disconnectCloud();
    cloud = CloudSession(owner, transport);
    notifyListeners();
    await checkCloud();
  }

  void disconnectCloud({bool notify = true}) {
    final old = cloud;
    cloud = null;
    old?.transport.close();
    if (old != null && notify) notifyListeners();
  }

  bool _currentCloud(CloudSession session) =>
      identical(cloud, session) && accountId == session.owner;

  Future<void> checkCloud({CloudResolution? resolution}) async {
    final session = cloud;
    if (session == null || session.busy || !_currentCloud(session)) return;
    session.busy = true;
    notifyListeners();
    try {
      final local = await _readCloudSnapshot(session);
      if (local == null || !_currentCloud(session)) return;
      final remote = await session.transport.fetch();
      if (!_currentCloud(session)) return;

      var step = planCloudSync(session.base, local, remote);
      if (resolution != null) {
        final preview = session.pending;
        if (preview == null || !preview.sameAs(remote) ||
            session.localAtConflict != local) {
          session.conflict(local, remote);
          session.status = 'Progress changed. Review both versions again.';
          return;
        }
        step = resolution == CloudResolution.usePhone
            ? CloudStep.upload : CloudStep.download;
      }
      switch (step) {
        case CloudStep.equal:
          session.acknowledge(remote);
        case CloudStep.conflict:
          session.conflict(local, remote);
        case CloudStep.upload:
          final latest = await _readCloudSnapshot(session);
          if (latest == null || !_currentCloud(session)) return;
          if (latest != local) {
            session.conflict(latest, remote);
            return;
          }
          // Verify that our own snapshot is portable before uploading it.
          BackupCodec.decode(local);
          final uploaded = await session.transport.put(remote.revision, local);
          if (!_currentCloud(session)) return;
          if (uploaded.revision != remote.revision + 1 ||
              uploaded.backup != local) {
            throw const FormatException('The server returned an unexpected save.');
          }
          session.acknowledge(uploaded);
        case CloudStep.download:
          final incoming = remote.backup;
          if (incoming == null) {
            session.conflict(local, remote);
            return;
          }
          final applied = await _applyCloud(session, local, incoming);
          if (!_currentCloud(session)) return;
          if (applied) {
            session.acknowledge(remote);
          } else {
            session.conflict(cloudSnapshot(game), remote);
          }
      }
    } on CloudRace {
      if (_currentCloud(session)) {
        session.status = 'Another phone saved first. Check again before choosing.';
        session.pending = null;
        session.localAtConflict = null;
      }
    } on FormatException catch (e) {
      if (_currentCloud(session)) session.status = e.message;
    } catch (_) {
      if (_currentCloud(session)) {
        session.status = 'Sync unavailable. Your local progress is safe. Try again.';
      }
    } finally {
      session.busy = false;
      if (_currentCloud(session)) notifyListeners();
    }
  }

  Future<String?> _readCloudSnapshot(CloudSession session) {
    String? snapshot;
    final operation = _changes.catchError((Object _) {}).then((_) async {
      if (!_currentCloud(session)) return;
      await _writes.catchError((Object _) {});
      if (_currentCloud(session)) snapshot = cloudSnapshot(game);
    });
    _changes = operation;
    return operation.then((_) => snapshot);
  }

  Future<bool> _applyCloud(CloudSession session, String expectedLocal,
      String incoming) {
    var applied = false;
    final operation = _changes.catchError((Object _) {}).then((_) async {
      if (!_currentCloud(session) || cloudSnapshot(game) != expectedLocal) {
        return;
      }
      await _writes.catchError((Object _) {});
      if (!_currentCloud(session) || cloudSnapshot(game) != expectedLocal) {
        return;
      }
      final replacement = cloudReplacement(incoming, game);
      try {
        await store.save(session.owner, jsonEncode(replacement.toJson()));
      } on SaveConflict {
        final latest = await store.load(session.owner);
        if (latest != null && accountId == session.owner) {
          game = latest;
          saveRevision++;
          notifyListeners();
        }
        rethrow;
      }
      if (accountId != session.owner) return;
      // A local write that already committed must be reflected even if the
      // connection was closed while SQLite was completing the transaction.
      game = replacement;
      saveRevision++;
      demoBedDay = null;
      laterBed = false;
      applied = true;
      notifyListeners();
      await syncReminders();
    });
    _changes = operation;
    return operation.then((_) => applied);
  }

  /// Replace only the signed-in profile's progress using the same serialized
  /// save queue and transactional conflict checks as ordinary edits.
  Future<void> restoreBackup(String text, {required String expectedAccount}) {
    final replacement = BackupCodec.decode(text);
    disconnectCloud();
    final operation = _changes.catchError((Object _) {}).then((_) async {
      if (accountId != expectedAccount) {
        throw StateError('The active profile changed. Reopen the backup page.');
      }
      await _writes.catchError((Object _) {});
      if (accountId != expectedAccount) {
        throw StateError('The active profile changed.');
      }
      // Keep the live game untouched until the transactional write succeeds.
      try {
        await store.save(expectedAccount, jsonEncode(replacement.toJson()));
      } on SaveConflict {
        final latest = await store.load(expectedAccount);
        if (latest != null && accountId == expectedAccount) {
          game = latest;
          saveRevision++;
          notifyListeners();
        }
        rethrow;
      }
      game = replacement;
      saveRevision++;
      demoBedDay = null;
      laterBed = false;
      error = null;
      notifyListeners();
      // Do not turn a successfully saved restore into a failed operation
      // just because the device cannot clear its old notifications.
      try {
        await syncReminders();
      } catch (e) {
        debugPrint('Restore reminder cleanup: $e');
      }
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
    final owner = accountId;
    if (owner == null) return Future.value();
    final snapshot = GameState.fromJson(Map<String, dynamic>.from(
        jsonDecode(jsonEncode(game.toJson())) as Map));
    _reminderWrites = _reminderWrites.catchError((Object e) {
      debugPrint('$e');
    }).then((_) => reminders.sync(snapshot, owner));
    return _reminderWrites;
  }

  Future<void> logout() async {
    disconnectCloud();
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
    disconnectCloud();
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
    disconnectCloud(notify: false);
    _audio.dispose();
    super.dispose();
  }
}
