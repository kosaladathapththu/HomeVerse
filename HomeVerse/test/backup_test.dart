import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/backup.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/habits.dart';

String altered(String source, void Function(Map<String, dynamic>) edit) {
  final envelope = jsonDecode(source) as Map<String, dynamic>;
  final state = jsonDecode(envelope['payload'] as String) as Map<String, dynamic>;
  edit(state);
  final payload = jsonEncode(state);
  envelope['payload'] = payload;
  envelope['sha256'] = sha256.convert(utf8.encode(payload)).toString();
  return jsonEncode(envelope);
}

void main() {
  test('portable progress preserves activity and calendar data without photos', () {
    final now = DateTime(2026, 12, 25, 8);
    final g = GameState(name: 'Example', notifications: true);
    g.createHome('My home', 'House', ['Bedroom']);
    final room = g.activeRoom;
    final task = Responsibility(id: 'bed', name: 'Make bed', room: room);
    g.habits.definitions.add(task);
    g.habits.complete(g, task, now);
    g.place('plant', room, .9, .9);
    g.addAppliance({'name': 'Lamp', 'type': 'Other', 'room': room,
      'photo': '/private/photo.jpg'});
    final event = CalendarItem(id: 'event', name: 'Lecture', when: now,
        kind: 'Event');
    g.calendar.series[event.id] = event;
    g.calendar.mark(g, g.calendar.agenda(now, now).single, 'Attended', now);
    final text = BackupCodec.encode(g);
    expect(text, isNot(contains('/private/photo.jpg')));
    final restored = BackupCodec.decode(text);
    expect(restored.name, g.name);
    expect(restored.homeName, g.homeName);
    expect(restored.xp, g.xp);
    expect(restored.coins, g.coins);
    expect(restored.placements, g.placements);
    expect(restored.owned, g.owned);
    expect(restored.habits.transactions, g.habits.transactions);
    expect(restored.calendar.agenda(now, now).single.status, 'Attended');
    expect(restored.appliances.single['photo'], '');
    expect(restored.notifications, isFalse);
    expect(g.notifications, isTrue);
    expect(g.appliances.single['photo'], '/private/photo.jpg');
    final xp = restored.xp;
    restored.calendar.mark(restored, restored.calendar.agenda(now, now).single,
        'Attended', now);
    expect(restored.xp, xp);
  });

  test('rejects damaged and unsupported envelopes', () {
    final original = BackupCodec.encode(GameState());
    final envelope = jsonDecode(original) as Map<String, dynamic>;
    expect(() => BackupCodec.decode('not a backup'), throwsFormatException);
    expect(() => BackupCodec.decode(jsonEncode({...envelope, 'sha256': 'bad'})),
        throwsFormatException);
    expect(() => BackupCodec.decode(jsonEncode({...envelope, 'version': 2})),
        throwsFormatException);
    expect(() => BackupCodec.decode('a' * (BackupCodec.maxBytes + 1)),
        throwsFormatException);
  });

  test('rejects malformed state even when its checksum matches', () {
    final original = BackupCodec.encode(GameState());
    for (final edit in <void Function(Map<String, dynamic>)>[
      (j) => j.remove('habits'),
      (j) => j['coins'] = -1,
      (j) => j['saveVersion'] = 3,
      (j) => j['rooms'] = 'invalid',
      (j) => j['appliances'] = [
        {'id': 'a', 'name': 'Lamp', 'type': 'Other', 'photo': '/private/file'}
      ],
    ]) {
      expect(() => BackupCodec.decode(altered(original, edit)),
          throwsFormatException);
    }
  });
}
