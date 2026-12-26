import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'game.dart';

// Local-only PBKDF2-HMAC-SHA256. This is not cloud authentication.
String passwordHash(List<String> args) {
  final h = Hmac(sha256, utf8.encode(args[0]));
  final salt = base64Decode(args[1]);
  var u = h.convert([...salt, 0, 0, 0, 1]).bytes;
  final result = Uint8List.fromList(u);
  for (var i = 1; i < 120000; i++) {
    u = h.convert(u).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= u[j];
    }
  }
  return base64Encode(result);
}

bool equalHash(String a, String b) {
  if (a.length != b.length) return false;
  var d = 0;
  for (var i = 0; i < a.length; i++) {
    d |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return d == 0;
}

Future<void> createHabitTables(DatabaseExecutor db) async {
  for (final table in [
    'habit_definitions',
    'habit_occurrences',
    'reward_transactions'
  ]) {
    await db.execute('CREATE TABLE IF NOT EXISTS $table ('
        'account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE, '
        'entry_key TEXT NOT NULL, payload TEXT NOT NULL, '
        'PRIMARY KEY(account_id, entry_key))');
  }
}

/// Compare the actual mirrored rows rather than trusting a previous JSON
/// snapshot. This also repairs missing rows from older databases.
class HabitRowDelta {
  final List<String> removed;
  final Map<String, String> upserts;
  const HabitRowDelta(this.removed, this.upserts);

  factory HabitRowDelta.between(
          Map<String, String> current, Map<String, String> desired) =>
      HabitRowDelta(
        current.keys.where((key) => !desired.containsKey(key)).toList(),
        {
          for (final entry in desired.entries)
            if (current[entry.key] != entry.value) entry.key: entry.value
        },
      );

  bool get isEmpty => removed.isEmpty && upserts.isEmpty;
}

class SaveConflict implements Exception {
  @override
  String toString() =>
      'Progress changed in another window. The latest save was loaded. Please repeat your action.';
}

class LocalStore {
  Database? _database;
  final Map<String, String?> _expectedSaves = {};
  Future<Database> get db async {
    if (_database != null) return _database!;
    // Chrome uses SQLite WASM and IndexedDB. Mobile uses native SQLite.
    if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
    final path = kIsWeb
        ? 'homeverse.db'
        : p.join(await getDatabasesPath(), 'homeverse.db');
    return _database ??= await openDatabase(path,
        version: 2,
        onUpgrade: (db, old, version) async {
          if (old < 2) await createHabitTables(db);
        },
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          final schema =
              await rootBundle.loadString('assets/database/schema.sql');
          for (final command in schema
              .split(';')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty && !s.startsWith('PRAGMA'))) {
            await db.execute(command);
          }
          await createHabitTables(db);
        });
  }

  Future<String?> session() async {
    final r = await (await db)
        .query('settings', where: 'key = ?', whereArgs: ['session']);
    return r.isEmpty ? null : r.first['value'] as String;
  }

  Future<void> setSession(String? id) async {
    final d = await db;
    if (id == null) {
      await d.delete('settings', where: 'key = ?', whereArgs: ['session']);
    } else {
      await d.insert('settings', {'key': 'session', 'value': id},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<String> guest() async {
    final d = await db;
    await d.insert(
        'accounts',
        {
          'id': 'guest',
          'email': 'guest@local.invalid',
          'name': 'Guest',
          'salt': '',
          'password_hash': '',
          'created_at': DateTime.now().toIso8601String()
        },
        conflictAlgorithm: ConflictAlgorithm.ignore);
    return 'guest';
  }

  Future<String> register(String name, String email, String password) async {
    email = email.trim().toLowerCase();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) ||
        email == 'guest@local.invalid') {
      throw StateError('Enter a valid email address.');
    }
    if (name.trim().isEmpty || password.length < 8) {
      throw StateError(
          'Enter your name and a password of at least 8 characters.');
    }
    final d = await db;
    if ((await d.query('accounts', where: 'email = ?', whereArgs: [email]))
        .isNotEmpty) {
      throw StateError(
          'An account with this email already exists on this device.');
    }
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    final hash = await compute(passwordHash, [password, salt]);
    final id = newId();
    await d.insert('accounts', {
      'id': id,
      'email': email,
      'name': name.trim(),
      'salt': salt,
      'password_hash': hash,
      'created_at': DateTime.now().toIso8601String()
    });
    return id;
  }

  Future<String> login(String email, String password) async {
    final r = await (await db).query('accounts',
        where: 'email = ?', whereArgs: [email.trim().toLowerCase()]);
    if (r.isEmpty || r.first['id'] == 'guest') {
      throw StateError('Email or password is incorrect.');
    }
    final row = r.first;
    final hash = await compute(passwordHash, [password, row['salt'] as String]);
    if (!equalHash(hash, row['password_hash'] as String)) {
      throw StateError('Email or password is incorrect.');
    }
    return row['id'] as String;
  }

  Future<GameState?> load(String id) async {
    final d = await db;
    final a = await d.query('accounts', where: 'id = ?', whereArgs: [id]);
    if (a.isEmpty) return null;
    final r = await d.query('saves', where: 'account_id = ?', whereArgs: [id]);
    _expectedSaves[id] = r.isEmpty ? null : r.first['state_json'] as String;
    return r.isEmpty
        ? GameState(name: a.first['name'] as String)
        : GameState.fromJson(Map<String, dynamic>.from(
            jsonDecode(r.first['state_json'] as String) as Map));
  }

  Future<void> save(String id, String json) async {
    final state = Map<String, dynamic>.from(jsonDecode(json) as Map);
    final habits = Map<String, dynamic>.from(state['habits'] ?? {});
    await (await db).transaction((t) async {
      final current =
          await t.query('saves', where: 'account_id = ?', whereArgs: [id]);
      final saved =
          current.isEmpty ? null : current.first['state_json'] as String;
      if (!_expectedSaves.containsKey(id) || saved != _expectedSaves[id]) {
        throw SaveConflict();
      }
      if (saved != json) {
        await t.insert(
            'saves',
            {
              'account_id': id,
              'state_json': json,
              'updated_at': DateTime.now().toIso8601String()
            },
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      final entries = {
        'habit_definitions': maps(habits['definitions']),
        'habit_occurrences': maps(habits['history']),
        'reward_transactions': maps(habits['transactions']),
      };
      final batch = t.batch();
      var changed = false;
      for (final group in entries.entries) {
        final current = await t.query(group.key,
            columns: ['entry_key', 'payload'],
            where: 'account_id = ?',
            whereArgs: [id]);
        final delta = HabitRowDelta.between({
          for (final row in current)
            row['entry_key'] as String: row['payload'] as String
        }, {
          for (final row in group.value)
            (row['key'] ?? row['id']) as String: jsonEncode(row)
        });
        if (delta.isEmpty) continue;
        changed = true;
        for (final key in delta.removed) {
          batch.delete(group.key,
              where: 'account_id = ? AND entry_key = ?', whereArgs: [id, key]);
        }
        for (final entry in delta.upserts.entries) {
          batch.insert(
              group.key,
              {
                'account_id': id,
                'entry_key': entry.key,
                'payload': entry.value
              },
              conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }
      if (changed) await batch.commit(noResult: true);
    });
    _expectedSaves[id] = json;
  }

  Future<List<({String id, String name, int wins})>> studioRanks() async {
    final rows = await (await db).rawQuery(
        'SELECT a.id,a.name,s.state_json FROM accounts a LEFT JOIN saves s ON a.id=s.account_id ORDER BY a.created_at');
    final players = [
      for (final r in rows)
        (
          id: r['id'] as String,
          name: r['name'] as String,
          wins: studioCount(r['state_json'] as String?)
        )
    ];
    return players..sort((a, b) => b.wins.compareTo(a.wins));
  }

  int studioCount(String? json) {
    final bonuses =
        json == null ? null : jsonDecode(json)['habits']?['bonuses'] as List?;
    return bonuses
            ?.where((k) => k.toString().startsWith('studio:'))
            .toSet()
            .length ??
        0;
  }

  Future<Database> _mail() async {
    final d = await db;
    await d.execute(
        'CREATE TABLE IF NOT EXISTS studio_mail(sender TEXT REFERENCES accounts(id) ON DELETE CASCADE, recipient TEXT REFERENCES accounts(id) ON DELETE CASCADE, stage INTEGER, PRIMARY KEY(sender,stage))');
    return d;
  }

  Future<void> sendCopy(String sender, String recipient, int level) async {
    if (sender == recipient) throw StateError('Choose another profile.');
    final d = await _mail();
    await d.transaction((t) async {
      final row =
          await t.query('saves', where: 'account_id=?', whereArgs: [sender]);
      if (row.isEmpty ||
          jsonDecode(row.single['state_json'] as String)['habits']['bonuses']
                  .contains('studio:$level') !=
              true) {
        throw StateError('Win this prize first.');
      }
      if ((await t.query('studio_mail',
              where: 'sender=? AND stage=?', whereArgs: [sender, level]))
          .isNotEmpty) {
        throw StateError('Gift already sent.');
      }
      await t.insert('studio_mail',
          {'sender': sender, 'recipient': recipient, 'stage': level});
    });
  }

  Future<
      List<
          Map<String,
              Object?>>> inbox(String id) async => (await _mail()).rawQuery(
      'SELECT m.sender,m.stage,a.name FROM studio_mail m JOIN accounts a ON a.id=m.sender WHERE m.recipient=?',
      [id]);

  Future<void> delete(String id) async {
    final d = await db;
    await d.transaction((t) async {
      await t.delete('accounts', where: 'id = ?', whereArgs: [id]);
      await t.delete('settings',
          where: 'key = ? AND value = ?', whereArgs: ['session', id]);
    });
  }
}
