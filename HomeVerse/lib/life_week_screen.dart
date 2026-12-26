import 'package:flutter/material.dart';
import 'life_progress.dart';
import 'game.dart';
import 'services.dart';
import 'theme.dart';

class LifeWeekScreen extends StatefulWidget {
  final GameController c;
  const LifeWeekScreen(this.c, {super.key});

  @override
  State<LifeWeekScreen> createState() => _LifeWeekScreenState();
}

class _LifeWeekScreenState extends State<LifeWeekScreen> {
  int weeksBack = 0;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.c,
      builder: (context, _) {
        final now = DateTime.now();
        final end = DateTime(now.year, now.month, now.day - weeksBack * 7);
        final days = lifeWeek(widget.c.game, end, now);
        int total(int Function(LifeDay) read) =>
            days.fold(0, (sum, d) => sum + read(d));
        final peak = days.fold(1, (n, d) => d.confirmed > n ? d.confirmed : n);
        final local = MaterialLocalizations.of(context);
        String date(DateTime d) => local.formatShortMonthDay(d);
        return Scaffold(
            appBar: AppBar(title: const Text('My life journey')),
            body: SafeArea(
                child: ScreenBody([
              GameCard(
                  color: mintCard,
                  child: Column(children: [
                    Row(children: [
                      IconButton(
                          tooltip: 'Previous seven days',
                          onPressed: weeksBack < 52
                              ? () => setState(() => weeksBack++) : null,
                          icon: const Icon(Icons.chevron_left_rounded)),
                      Expanded(child: Text(
                          '${date(days.first.date)} – ${date(end)}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium)),
                      IconButton(
                          tooltip: 'Next seven days',
                          onPressed: weeksBack > 0
                              ? () => setState(() => weeksBack--) : null,
                          icon: const Icon(Icons.chevron_right_rounded)),
                    ]),
                    const SizedBox(height: 8),
                    Text('${total((d) => d.confirmed)}',
                        style: const TextStyle(fontSize: 42,
                            color: forest, fontWeight: FontWeight.w900)),
                    const Text('Confirmed activities and events',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text('${days.where((d) => d.confirmed > 0).length} of 7 days with activity',
                        style: const TextStyle(color: muted)),
                    const SizedBox(height: 10),
                    const Text('Small steps count. Rest days are welcome.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: forest,
                            fontWeight: FontWeight.w700)),
                  ])),
              Stats([
                ('${total((d) => d.homeDone)}', 'Home activities',
                    Icons.home_rounded, green),
                ('${total((d) => d.personalDone)}', 'Personal tasks',
                    Icons.task_alt_rounded, purple),
                ('${total((d) => d.attended)}', 'Events attended',
                    Icons.event_available_rounded, goldDeep),
              ]),
              GameCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const SectionTitle('Seven days of progress'),
                    for (final d in days)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(children: [
                            SizedBox(width: 62, child: Text(date(d.date),
                                style: const TextStyle(fontSize: 12))),
                            Expanded(child: Progress(d.confirmed / peak,
                                color: green, height: 11)),
                            const SizedBox(width: 10),
                            SizedBox(width: 30, child: Text('${d.confirmed}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontWeight: FontWeight.w800))),
                          ])),
                    const SizedBox(height: 6),
                    const Text('Each bar shows confirmed actions, not a score for your day.',
                        style: TextStyle(color: muted, fontSize: 12)),
                  ])),
              GameCard(
                  color: skyCard,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const SectionTitle('Plans and choices'),
                    _summary('Skipped home activities', total((d) => d.homeSkipped)),
                    _summary('Not applicable', total((d) => d.homeNotApplicable)),
                    _summary('Skipped personal tasks', total((d) => d.personalSkipped)),
                    _summary('Decided not to go', total((d) => d.notGoing)),
                    _summary('Did not attend', total((d) => d.didNotAttend)),
                    _summary('Events awaiting confirmation', total((d) => d.eventUnconfirmed)),
                    _summary('Home activities unconfirmed', total((d) => d.homeUnconfirmed)),
                    _summary('Other pending calendar plans', total((d) => d.personalPending)),
                  ])),
              const Text(
                  'Home activity counts use saved history and plans. Calendar counts '
                  'reflect your current saved entries, so editing or deleting a plan '
                  'can change the summary. Nothing here automatically confirms an '
                  'activity, grants rewards or penalizes you.',
                  style: TextStyle(fontSize: 12, color: muted)),
            ])));
      });

  Widget _summary(String label, int count) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(label)),
        Text('$count', style: const TextStyle(
            color: forest, fontWeight: FontWeight.w800)),
      ]));
}
