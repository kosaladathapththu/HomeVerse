import 'game.dart';
import 'habits.dart';

/// Flutter weekday values are Monday=1 to Sunday=7. Material localizations
/// use Sunday=0. Normalize both to avoid shifting the first column.
int calendarLeadingDays(DateTime month, int firstDayOfWeek) =>
    (DateTime(month.year, month.month).weekday % 7 - firstDayOfWeek + 7) % 7;

DateTime calendarWeekStart(DateTime date, int firstDayOfWeek) =>
    DateTime(date.year, date.month,
        date.day - (date.weekday % 7 - firstDayOfWeek + 7) % 7);

DateTime calendarShiftMonth(DateTime date, int delta) {
  final month = DateTime(date.year, date.month + delta);
  final last = DateTime(month.year, month.month + 1, 0).day;
  return DateTime(month.year, month.month, date.day.clamp(1, last));
}

class CalendarDaySummary {
  final List<CalendarOccurrence> entries;
  final List<Responsibility> routines;
  final int homeConfirmed;
  final int homeExcluded;
  CalendarDaySummary(GameState game, DateTime date, DateTime now)
      : entries = game.calendar.agenda(date, now),
        routines = game.habits.scheduled(game, date),
        homeConfirmed = game.habits.scheduled(game, date)
            .where((r) => game.habits.done(r, date)).length,
        homeExcluded = game.habits.scheduled(game, date)
            .where((r) => !game.habits.done(r, date) &&
                ['skipped', 'na'].contains(
                    game.habits.states[game.habits.key(r, date)])).length;
  int get tasks => entries.where((o) => !o.item.event).length;
  int get events => entries.where((o) => o.item.event).length;
  int get confirmed => entries.where((o) => o.confirmed).length + homeConfirmed;
  int get count => entries.length + routines.length;
  bool get hasHome => routines.isNotEmpty;
  bool get allConfirmed => count > 0 && confirmed == count;
  int get awaitingAttendance =>
      entries.where((o) => o.status == 'Unconfirmed').length;
}

bool calendarStatusAllowed(CalendarOccurrence o, String status, DateTime now) =>
    !(['Completed', 'Attended', 'Did not attend'].contains(status) &&
        (o.item.event ? o.when.isAfter(now)
            : dateOnly(o.when).isAfter(dateOnly(now))));
