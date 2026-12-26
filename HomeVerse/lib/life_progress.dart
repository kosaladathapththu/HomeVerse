import 'adventure.dart';
import 'game.dart';
import 'habits.dart';

/// Suggestions only. Day modes never modify a responsibility or mark a check.
Responsibility? companionTask(GameState game, DateTime now, {String? room}) {
  final mode = game.habits.modeAt(now);
  if (mode == 'Away' || mode == 'Rest') return null;
  final routine = routineAt(now);
  final staying =
      game.leavingAnsweredDay == dayKey(now) && game.goingOutside == false;
  final candidates = pendingAdventures(game, now, room: room).where((r) {
    if (staying && r.routine == 'Leaving home') return false;
    if (mode == 'Busy' && !r.requiresCheck && r.priority != 'High') {
      return false;
    }
    // Do not present an evening activity as a morning obligation.
    return r.routine == routine ||
        (r.routine == 'Anytime' &&
            !game.habits.reminderTime(r, now)!.isAfter(now));
  }).toList();
  candidates.sort((a, b) {
    int rank(Responsibility r) =>
        (r.requiresCheck
            ? 0
            : r.priority == 'High'
                ? 1
                : 2) +
        (r.routine == routine ? 0 : 3);
    final priority = rank(a).compareTo(rank(b));
    if (priority != 0) return priority;
    final time = game.habits
        .reminderTime(a, now)!
        .compareTo(game.habits.reminderTime(b, now)!);
    return time != 0 ? time : a.id.compareTo(b.id);
  });
  return candidates.firstOrNull;
}

String companionMessage(GameState game, DateTime now, Responsibility? task) {
  switch (game.habits.modeAt(now)) {
    case 'Away':
      return 'Enjoy your time away. Check your home only when you are there.';
    case 'Rest':
      return 'Take today at your own pace. Your progress is safe.';
  }
  if (task != null) return objectPrompt(task);
  if (game.leavingAnsweredDay == dayKey(now) &&
      game.goingOutside == false &&
      routineAt(now) == 'Leaving home') {
    return 'Staying home today? Your other activities are still in Today.';
  }
  if (game.habits.modeAt(now) == 'Busy') {
    return 'Busy day? Focus on what matters. Other activities can wait.';
  }
  if (pendingAdventures(game, now).isNotEmpty) {
    return 'Nothing to rush right now. See your other routines in Today.';
  }
  return todayEncouragement(now);
}

String objectPrompt(Responsibility task) {
  if (task.requiresCheck) {
    return 'Check the real object in person, then tell me what you observed.';
  }
  return switch (task.object) {
    'bed' ||
    'pillows' =>
      'Make your real bed or tidy your pillows, then confirm here.',
    'sink' => 'Wash the real dishes, then enjoy your clean virtual sink.',
    'bin' => 'Take care of the real rubbish, then update your virtual home.',
    'plant' ||
    'garden' =>
      'Check what your real plants need before completing this activity.',
    _ => 'Finish this in real life first. I will be here when you return.',
  };
}

String observationLabel(String state) => switch (state) {
      'confirmed' => 'Confirmed by you',
      'skipped' => 'Skipped today',
      'na' => 'Not applicable',
      _ => 'Not confirmed',
    };

/// A read-only summary of seven local calendar dates. Household completions
/// are recorded history; calendar counts reflect the current saved agenda.
class LifeDay {
  final DateTime date;
  final int homeDone, homeSkipped, homeNotApplicable, homeUnconfirmed;
  final int personalDone,
      attended,
      notGoing,
      didNotAttend,
      personalSkipped,
      eventUnconfirmed,
      personalPending;
  const LifeDay({
    required this.date,
    required this.homeDone,
    required this.homeSkipped,
    required this.homeNotApplicable,
    required this.homeUnconfirmed,
    required this.personalDone,
    required this.attended,
    required this.notGoing,
    required this.didNotAttend,
    required this.personalSkipped,
    required this.eventUnconfirmed,
    required this.personalPending,
  });
  int get confirmed => homeDone + personalDone + attended;
}

class LifeQuest {
  final bool monthly;
  const LifeQuest(this.monthly);
  int get target => monthly ? 18 : 5;
  String key(DateTime now) => monthly
      ? 'studioMonth:${now.year}-${now.month}'
      : 'studioWeek:${dayKey(DateTime(now.year, now.month, now.day - now.weekday + 1))}';
  List<LifeDay> days(GameState g, DateTime now) =>
      lifeDays(g, now, now, monthly ? now.day : now.weekday);
  bool claim(GameState g, DateTime now) {
    if (days(g, now).where((d) => d.confirmed > 0).length < target ||
        !g.habits.bonuses.add(key(now))) {
      return false;
    }
    g.gems += monthly ? 5 : 1;
    return true;
  }
}

List<LifeDay> lifeWeek(GameState game, DateTime end, DateTime now) =>
    lifeDays(game, end, now, 7);

List<LifeDay> lifeDays(
    GameState game, DateTime end, DateTime now, int countDays) {
  final h = game.habits;
  return List.generate(countDays, (index) {
    final date = DateTime(end.year, end.month, end.day - countDays + 1 + index);
    final day = dayKey(date);
    final confirmed = h.history
        .where((row) => row['date'] == day)
        .map((row) => row['key'].toString())
        .toSet();
    final planned = (h.plans[day] ?? const <Map<String, dynamic>>[])
        .map((row) => '$day:${row['id']}')
        .toSet();
    // Include saved decisions for optional/removed tasks without assuming
    // that a day with no plan means the user missed all tasks.
    final decided = h.states.keys.where((key) => key.startsWith('$day:'));
    final considered = {...planned, ...decided};
    final skipped = considered
        .where((key) => !confirmed.contains(key) && h.states[key] == 'skipped')
        .length;
    final na = considered
        .where((key) => !confirmed.contains(key) && h.states[key] == 'na')
        .length;
    final unknown = planned
        .where((key) =>
            !confirmed.contains(key) &&
            !['skipped', 'na'].contains(h.states[key]))
        .length;
    final agenda = game.calendar.agenda(date, now);
    int count(String status) => agenda.where((o) => o.status == status).length;
    return LifeDay(
      date: date,
      homeDone: confirmed.length,
      homeSkipped: skipped,
      homeNotApplicable: na,
      homeUnconfirmed: unknown,
      personalDone: count('Completed'),
      attended: count('Attended'),
      notGoing: count('Not going'),
      didNotAttend: count('Did not attend'),
      personalSkipped: count('Skipped'),
      eventUnconfirmed: count('Unconfirmed'),
      personalPending:
          count('Pending') + count('Postponed') + count('Planning to go'),
    );
  });
}
