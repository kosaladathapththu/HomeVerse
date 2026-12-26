import 'studio.dart';
import 'package:flutter/material.dart';
import 'arcade.dart';
import 'game.dart';
import 'home_screens.dart' show BuilderScreen;
import 'room_match.dart';
import 'services.dart';
import 'theme.dart';

class ArcadeBanner extends StatelessWidget {
  final GameController c;
  const ArcadeBanner(this.c, {super.key});

  @override
  Widget build(BuildContext context) => GameCard(
        gradient: const LinearGradient(
            colors: [Color(0xffe6d8ff), Color(0xffffedba)]),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => ArcadeScreen(c))),
        child: Row(children: [
          const IconMedallion(Icons.sports_esports_rounded,
              color: purple, iconColor: Colors.white, size: 50),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('HomeVerse arcade',
                    style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: forest)),
                Text(
                    '${ArcadeGame.values.where((g) => g.earned(c.game)).length}/2 prizes collected · Play anytime',
                    style: const TextStyle(color: muted, fontSize: 12)),
              ])),
          const Icon(Icons.play_circle_fill_rounded,
              size: 32, color: purpleDeep),
        ]),
      );
}

class ArcadeScreen extends StatelessWidget {
  final GameController c;
  const ArcadeScreen(this.c, {super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) => Scaffold(
            appBar: AppBar(title: const Text('HomeVerse arcade')),
            body: SafeArea(
                child: ScreenBody([
              const PageTitle(
                  'A little playtime', 'Practice, explore and collect prizes',
                  icon: Icons.sports_esports_rounded, color: gold),
              GameCard(
                  color: sunCard,
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => Studio(c))),
                  child: const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.emoji_events_rounded,
                          color: goldDeep, size: 36),
                      title: Text('Album studio'),
                      subtitle: Text('40 challenges, gifts and local ranks'),
                      trailing: Icon(Icons.arrow_forward_ios_rounded))),
              for (final game in ArcadeGame.values)
                GameCard(
                  gradient: LinearGradient(colors: [
                    game == ArcadeGame.roomSorter ? mintCard : lavenderCard,
                    Colors.white
                  ]),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ArcadePlay(c, game))),
                  child: Row(children: [
                    SizedBox.square(
                        dimension: 75,
                        child: Art(itemById(game.furnitureId).art,
                            fit: BoxFit.contain)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(game.title,
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: forest)),
                          Text(game.description,
                              style: const TextStyle(color: muted)),
                          const SizedBox(height: 6),
                          Tag(
                              game.earned(c.game)
                                  ? 'Prize collected'
                                  : 'Win: ${itemById(game.furnitureId).name}',
                              color: game.earned(c.game) ? green : purple),
                        ])),
                    const Icon(Icons.play_circle_fill_rounded,
                        size: 32, color: forest),
                  ]),
                ),
              MatchBanner(c),
              const Text(
                  'Mini-games do not confirm real household tasks. Play again whenever you like, without losing progress.',
                  style: TextStyle(color: muted, fontSize: 12)),
            ])),
          ));
}

class ArcadePlay extends StatefulWidget {
  final GameController c;
  final ArcadeGame game;
  const ArcadePlay(this.c, this.game, {super.key});

  @override
  State<ArcadePlay> createState() => _ArcadePlayState();
}

class _ArcadePlayState extends State<ArcadePlay> {
  late ArcadeRound round = ArcadeRound(widget.game);
  bool saving = false;
  String? message;

  void restart() => setState(() {
        round = ArcadeRound(widget.game);
        message = null;
      });

  Future<void> claim() async {
    if (saving || !round.won) return;
    final account = widget.c.accountId;
    setState(() => saving = true);
    try {
      var earned = false;
      await widget.c.change((g) {
        if (widget.c.accountId != account) {
          throw StateError('The active profile changed.');
        }
        earned = collectArcadePrize(g, round);
      });
      if (!mounted) return;
      setState(() => message = earned
          ? 'Your new furniture is ready in Build!'
          : 'Prize already collected.');
    } catch (e) {
      if (mounted) setState(() => message = errorText(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.c,
      builder: (context, _) => Scaffold(
            appBar: AppBar(title: Text(widget.game.title), actions: [
              IconButton(
                  tooltip: 'Start again',
                  onPressed: saving ? null : restart,
                  icon: const Icon(Icons.refresh_rounded)),
            ]),
            body: SafeArea(
                child: ScreenBody([
              if (round.finished) ...result() else ...question(round.current!),
            ])),
          ));

  List<Widget> question(ArcadeQuestion q) {
    final selected = round.selected;
    return [
      GameCard(
          color: lavenderCard,
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: Text(
                      'Round ${round.index + 1}/${round.questions.length}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, color: forest))),
              Tag('${round.score} correct', color: purple),
            ]),
            const SizedBox(height: 8),
            Progress(round.index / round.questions.length, color: purple),
          ])),
      GameCard(
          color: mintCard,
          child: Column(children: [
            Art(q.art, width: 112, height: 112, fit: BoxFit.contain),
            const SizedBox(height: 10),
            Text(q.prompt,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w900, color: forest)),
          ])),
      for (final option in q.options)
        GameCard(
            color: selected == null
                ? Colors.white
                : option == q.answer
                    ? mintCard
                    : selected == option
                        ? peach
                        : Colors.white,
            onTap: selected == null
                ? () => setState(() => round.answer(option))
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Icon(
                  selected == null
                      ? Icons.radio_button_unchecked_rounded
                      : option == q.answer
                          ? Icons.check_circle_rounded
                          : selected == option
                              ? Icons.cancel_rounded
                              : Icons.radio_button_unchecked_rounded,
                  color:
                      selected == option && option != q.answer ? coral : green),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(option,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, color: ink))),
            ])),
      if (selected != null) ...[
        GameCard(
            color: selected == q.answer ? mintCard : sunCard,
            child: Text(
                '${selected == q.answer ? "Great job!" : "Good practice!"} ${q.explanation}')),
        SizedBox(
            height: 60,
            child: GameButton(
                round.index + 1 == round.questions.length
                    ? 'See result'
                    : 'Next round',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => setState(() => round.advance()))),
      ],
    ];
  }

  List<Widget> result() {
    final g = widget.c.game;
    final earned = widget.game.earned(g);
    final item = itemById(widget.game.furnitureId);
    return [
      GameCard(
          color: round.won ? mintCard : sunCard,
          child: Column(children: [
            Icon(
                round.won ? Icons.emoji_events_rounded : Icons.favorite_rounded,
                color: goldDeep,
                size: 64),
            Text(round.won ? 'Perfect round!' : 'Nice practice!',
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w900, color: forest)),
            Text('${round.score}/${round.questions.length} correct'),
            const SizedBox(height: 8),
            Text(
                round.won
                    ? 'You solved every question.'
                    : 'Try again for a perfect score. There is no penalty.',
                textAlign: TextAlign.center),
          ])),
      GameCard(
          color: lavenderCard,
          child: Column(children: [
            Art(item.art, width: 108, height: 108, fit: BoxFit.contain),
            Text(item.name,
                style:
                    const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            const SizedBox(height: 6),
            Text(earned
                ? 'Prize collected'
                : 'Get all six correct to earn this gift.'),
            if (round.won && !earned) ...[
              const SizedBox(height: 10),
              SizedBox(
                  height: 60,
                  width: double.infinity,
                  child: GameButton(saving ? 'Saving…' : 'Collect prize',
                      icon: Icons.redeem_rounded,
                      color: gold,
                      onPressed: saving ? null : claim)),
            ],
            if (earned && g.rooms.isNotEmpty && g.available(item.id) > 0) ...[
              const SizedBox(height: 10),
              SizedBox(
                  height: 60,
                  width: double.infinity,
                  child: GameButton('Decorate with prize',
                      icon: Icons.chair_rounded,
                      onPressed: () =>
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => Scaffold(
                                    appBar: AppBar(
                                        title:
                                            const Text('Decorate with prize')),
                                    body: BuilderScreen(widget.c,
                                        initialItem: item.id),
                                  ))))),
            ],
            if (message != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(message!)),
          ])),
      SizedBox(
          height: 60,
          child: GameButton('Play again',
              icon: Icons.refresh_rounded,
              color: purple,
              onPressed: saving ? null : restart)),
    ];
  }
}
