import 'package:flutter/material.dart';
import 'calendar_view.dart';
import 'game.dart';
import 'theme.dart';

const calendarTaskColor = Color(0xff6852ba);
const calendarEventColor = Color(0xffbd7421);
const calendarHomeColor = Color(0xff18834f);

Color calendarStatusColor(String status) => switch (status) {
      'Completed' || 'Attended' => green,
      'Skipped' || 'Not going' || 'Not applicable' => muted,
      'Did not attend' || 'Unconfirmed' => coral,
      'Postponed' => purple,
      _ => forest,
    };

class PlannerLegend extends StatelessWidget {
  const PlannerLegend({super.key});
  @override
  Widget build(BuildContext context) => const Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            _LegendDot(calendarHomeColor, 'Home'),
            _LegendDot(calendarTaskColor, 'Tasks'),
            _LegendDot(calendarEventColor, 'Events'),
          ]);
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot(this.color, this.label);
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: muted)),
      ]);
}

class PlannerDay extends StatelessWidget {
  final DateTime day, selected, today;
  final CalendarDaySummary summary;
  final VoidCallback onTap;
  const PlannerDay(
      {super.key,
      required this.day,
      required this.selected,
      required this.today,
      required this.summary,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = dayKey(day) == dayKey(selected);
    final isToday = dayKey(day) == dayKey(today);
    final locale = MaterialLocalizations.of(context);
    final colors = [
      if (summary.hasHome) calendarHomeColor,
      if (summary.tasks > 0) calendarTaskColor,
      if (summary.events > 0) calendarEventColor,
    ];
    return Semantics(
        button: true,
        selected: active,
        onTap: onTap,
        label: '${locale.formatFullDate(day)}, ${summary.count} plans, '
            '${summary.confirmed} confirmed',
        child: ExcludeSemantics(
          child: Material(
            color: active
                ? forest
                : isToday
                    ? sunCard
                    : Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                    color: active
                        ? forest
                        : isToday
                            ? goldDeep
                            : cardBorder.withValues(alpha: .5))),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${day.day}',
                        style: TextStyle(
                            color: active ? Colors.white : ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 14)),
                    const SizedBox(height: 4),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (final color in colors)
                        Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                                color: active ? Colors.white : color,
                                shape: BoxShape.circle)),
                      if (colors.isEmpty) const SizedBox(height: 5),
                    ]),
                    if (summary.allConfirmed)
                      Icon(Icons.check_rounded,
                          size: 10, color: active ? Colors.white : green)
                    else
                      const SizedBox(height: 10),
                  ]),
            ),
          ),
        ));
  }
}

class PlannerGrid extends StatelessWidget {
  final GameState game;
  final DateTime selected, now;
  final bool week;
  final void Function(CalendarOccurrence, DateTime)? onDrop;
  final ValueChanged<DateTime> onSelect;
  const PlannerGrid(
      {super.key,
      required this.game,
      required this.selected,
      required this.now,
      this.onDrop,
      required this.week,
      required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final locale = MaterialLocalizations.of(context);
    final first = locale.firstDayOfWeekIndex;
    final start = week
        ? calendarWeekStart(selected, first)
        : DateTime(selected.year, selected.month);
    final leading = week ? 0 : calendarLeadingDays(start, first);
    final count = week ? 7 : DateTime(start.year, start.month + 1, 0).day;
    return GameCard(
        color: cream,
        padding: const EdgeInsets.all(8),
        child: Column(children: [
          Row(children: [
            IconButton(
                tooltip: week ? 'Previous week' : 'Previous month',
                onPressed: () => onSelect(week
                    ? DateTime(selected.year, selected.month, selected.day - 7)
                    : calendarShiftMonth(selected, -1)),
                icon: const Icon(Icons.chevron_left_rounded)),
            Expanded(
                child: Text(locale.formatMonthYear(selected),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 19,
                        color: forest))),
            IconButton(
                tooltip: week ? 'Next week' : 'Next month',
                onPressed: () => onSelect(week
                    ? DateTime(selected.year, selected.month, selected.day + 7)
                    : calendarShiftMonth(selected, 1)),
                icon: const Icon(Icons.chevron_right_rounded)),
          ]),
          Row(children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                  child: Text(locale.narrowWeekdays[(first + i) % 7],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w800))),
          ]),
          const SizedBox(height: 6),
          GridView(
              shrinkWrap: true,
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 3,
                mainAxisSpacing: 3,
                mainAxisExtent:
                    MediaQuery.textScalerOf(context).scale(14) > 20 ? 72 : 44,
              ),
              children: [
                for (var i = 0; i < leading; i++) const SizedBox(),
                for (var i = 0; i < count; i++)
                  Builder(builder: (context) {
                    final day =
                        DateTime(start.year, start.month, start.day + i);
                    return DragTarget<CalendarOccurrence>(
                        onWillAcceptWithDetails: (v) =>
                            dayKey(v.data.when) != dayKey(day),
                        onAcceptWithDetails: (v) => onDrop?.call(v.data, day),
                        builder: (_, hover, __) => hover.isEmpty
                            ? PlannerDay(
                                day: day,
                                selected: selected,
                                today: now,
                                summary: CalendarDaySummary(game, day, now),
                                onTap: () => onSelect(day))
                            : const CircleAvatar(
                                backgroundColor: forest,
                                child: Icon(Icons.move_down,
                                    color: Colors.white)));
                  }),
              ]),
          const SizedBox(height: 10),
          const PlannerLegend(),
        ]));
  }
}
