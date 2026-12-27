import 'dart:convert';
import 'game.dart';
import 'placement.dart';

/// A session-only furniture edit. Never rewind rewards, inventory purchases,
/// calendar data, or other changes made outside the room editor.
class LayoutEdit {
  final String room;
  final String before, after;
  const LayoutEdit(this.room, this.before, this.after);

  static String snapshot(GameState game, String room) =>
      jsonEncode(game.placements.where((p) => p['room'] == room).toList());

  void apply(GameState game, {required bool undo}) {
    final expected = undo ? after : before;
    final destination = undo ? before : after;
    if (game.roomById(room) == null || snapshot(game, room) != expected) {
      throw StateError('Room layout changed. Start a new edit.');
    }
    final rows = maps(jsonDecode(destination));
    final otherRooms = game.placements.where((p) => p['room'] != room);
    final counts = <String, int>{};
    for (final p in [...otherRooms, ...rows]) {
      final item = p['item'].toString();
      counts.update(item, (n) => n + 1, ifAbsent: () => 1);
    }
    if (counts.entries.any((e) => e.value > (game.owned[e.key] ?? 0))) {
      throw StateError('That furniture is no longer available.');
    }
    // Validate against current task and appliance objects, plus the restored
    // furniture layout. Nothing changes until all validation succeeds.
    final currentIds = game.placements
        .where((p) => p['room'] == room).map((p) => p['id']).toSet();
    final obstacles = game.roomObstacles(room)
        .where((p) => !currentIds.contains(p['id'])).toList();
    for (final row in rows) {
      if (!clearFloor(asDouble(row['x']), asDouble(row['y']), obstacles)) {
        throw StateError('A new object blocks the previous layout.');
      }
      obstacles.add(row);
    }
    game.placements
      ..removeWhere((p) => p['room'] == room)
      ..addAll(rows);
  }
}
