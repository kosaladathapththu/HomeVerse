import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'game.dart';

/// Portable, local-only progress snapshot. This is not account authentication.
/// The checksum detects accidental damage; it is not encryption or a signature.
class BackupCodec {
  static const format = 'HomeVerse-progress';
  static const version = 1;
  static const maxBytes = 2 * 1024 * 1024;

  static String _digest(String value) =>
      sha256.convert(utf8.encode(value)).toString();

  static String encode(GameState game, {bool forSync = false}) {
    final state = game.toJson();
    // Do not export local filesystem paths or embedded appliance photographs.
    state['appliances'] = [
      for (final appliance in game.appliances)
        {...appliance, 'photo': ''}
    ];
    // Device-specific settings and transient alerts do not create cloud edits.
    if (forSync) {
      state['notifications'] = false;
      state['sound'] = true;
      state['haptics'] = true;
      state['alerts'] = [];
    }
    final payload = jsonEncode(forSync ? _canonical(state) : state);
    final result = jsonEncode({
      'format': format,
      'version': version,
      'payload': payload,
      'sha256': _digest(payload),
    });
    if (utf8.encode(result).length > maxBytes) {
      throw const FormatException('This backup is larger than 2 MB.');
    }
    return result;
  }

  static Object? _canonical(Object? value) {
    if (value is Map) {
      final keys = value.keys.cast<String>().toList()..sort();
      return {for (final key in keys) key: _canonical(value[key])};
    }
    if (value is List) return value.map(_canonical).toList();
    return value;
  }

  static GameState decode(String input) {
    try {
      if (input.length > maxBytes || utf8.encode(input).length > maxBytes) {
        throw const FormatException('This backup is larger than 2 MB.');
      }
      final outer = jsonDecode(input);
      if (outer is! Map || outer['format'] != format ||
          outer['version'] != version || outer['payload'] is! String) {
        throw const FormatException('Unsupported HomeVerse backup format.');
      }
      final payload = outer['payload'] as String;
      if (outer['sha256'] != _digest(payload)) {
        throw const FormatException('The backup is damaged or incomplete.');
      }
      final data = jsonDecode(payload);
      if (data is! Map<String, dynamic> || data['saveVersion'] != 2) {
        throw const FormatException('Unsupported saved game version.');
      }
      // Refuse missing fields instead of silently restoring default progress.
      final schema = GameState().toJson();
      if (data.length != schema.length ||
          !schema.keys.every(data.containsKey)) {
        throw const FormatException('Some saved progress fields are missing or unsupported.');
      }
      for (final key in ['name', 'homeName', 'homeType', 'selectedRoom',
        'avatarHair', 'avatarOutfit', 'avatarTone', 'petName']) {
        if (data[key] is! String || (data[key] as String).length > 200) {
          throw const FormatException('Invalid profile information.');
        }
      }
      for (final key in ['xp', 'coins', 'gems', 'missionsDone', 'streak',
        'dailyTarget']) {
        if (data[key] is! int || (data[key] as int) < 0) {
          throw const FormatException('Invalid progress values.');
        }
      }
      for (final key in ['rooms', 'appliances', 'placements', 'energy',
        'alerts', 'completed', 'claimed', 'recentRewards', 'leavingTimes',
        'dailyEnabled', 'mutedRoutines']) {
        if (data[key] is! List) {
          throw const FormatException('Invalid saved lists.');
        }
      }
      for (final key in ['owned', 'calendar', 'habits', 'activities',
        'dailyTimes', 'matchStars', 'matchDays']) {
        if (data[key] is! Map) {
          throw const FormatException('Invalid saved records.');
        }
      }

      final habit = data['habits'] as Map;
      final calendar = data['calendar'] as Map;
      for (final (record, key) in [
        (habit, 'definitions'), (habit, 'history'), (habit, 'transactions'),
        (habit, 'bonuses'), (habit, 'collectibles'),
        (calendar, 'series'), (calendar, 'deleted'),
      ]) {
        if (record[key] is! List) {
          throw const FormatException('Incomplete activity history.');
        }
      }
      for (final (record, key) in [
        (habit, 'states'), (habit, 'deferred'), (habit, 'plans'),
        (calendar, 'exceptions'), (calendar, 'states'),
      ]) {
        if (record[key] is! Map) {
          throw const FormatException('Incomplete activity records.');
        }
      }

      Set<String> ids(List rows, String key) {
        final result = <String>{};
        for (final row in rows) {
          if (row is! Map || row[key] is! String ||
              (row[key] as String).isEmpty ||
              !result.add(row[key] as String)) {
            throw const FormatException('Duplicate or invalid record identifier.');
          }
        }
        return result;
      }

      final rooms = data['rooms'] as List;
      final roomIds = ids(rooms, 'id');
      ids(data['appliances'] as List, 'id');
      ids(data['placements'] as List, 'id');
      ids(habit['definitions'] as List, 'id');
      ids(habit['history'] as List, 'key');
      ids(habit['transactions'] as List, 'id');
      final seriesIds = ids(calendar['series'] as List, 'id');
      for (final row in rooms.cast<Map>()) {
        if (row['name'] is! String || row['type'] is! String) {
          throw const FormatException('Invalid room information.');
        }
      }
      if ((data['homeName'] as String).isNotEmpty && rooms.isEmpty) {
        throw const FormatException('A saved home needs at least one room.');
      }

      final owned = data['owned'] as Map;
      for (final entry in owned.entries) {
        if (entry.value is! int || (entry.value as int) < 0) {
          throw const FormatException('Invalid furniture inventory.');
        }
      }
      final placed = <String, int>{};
      for (final row in (data['placements'] as List).cast<Map>()) {
        final item = row['item'];
        if (item is! String || !furniture.any((f) => f.id == item) ||
            !roomIds.contains(row['room'])) {
          throw const FormatException('Invalid furniture placement.');
        }
        for (final key in ['x', 'y']) {
          final value = row[key];
          if (value is! num || !value.isFinite || value < 0 || value > 1) {
            throw const FormatException('Invalid furniture position.');
          }
        }
        placed.update(item, (count) => count + 1, ifAbsent: () => 1);
      }
      for (final entry in placed.entries) {
        if (entry.value > asInt(owned[entry.key])) {
          throw const FormatException('Furniture inventory does not match room placements.');
        }
      }
      for (final row in (data['appliances'] as List).cast<Map>()) {
        if (row['name'] is! String || row['type'] is! String ||
            (row['history'] != null && row['history'] is! List)) {
          throw const FormatException('Invalid appliance information.');
        }
        if ((row['photo'] ?? '') != '') {
          throw const FormatException('Portable backups cannot contain appliance photos or paths.');
        }
      }
      for (final row in (habit['history'] as List).cast<Map>()) {
        if (DateTime.tryParse(row['date']?.toString() ?? '') == null) {
          throw const FormatException('Invalid activity history date.');
        }
      }
      for (final key in (habit['plans'] as Map).keys) {
        if (DateTime.tryParse(key.toString()) == null) {
          throw const FormatException('Invalid routine plan date.');
        }
      }
      for (final row in (calendar['exceptions'] as Map).values) {
        if (row is! Map || !seriesIds.contains(row['id'])) {
          throw const FormatException('Invalid calendar occurrence.');
        }
      }

      final restored = GameState.fromJson(data);
      // Notification permissions belong to the destination device.
      restored.notifications = false;
      return restored;
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('This is not a valid HomeVerse progress backup.');
    }
  }
}
