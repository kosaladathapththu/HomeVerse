import 'package:flutter/material.dart';
import 'game.dart';
import 'match_game.dart';
import 'services.dart';
import 'theme.dart';
import 'world.dart' show roomAsset;

class MatchBanner extends StatelessWidget {
  final GameController c;
  const MatchBanner(this.c, {super.key});
  @override
  Widget build(BuildContext context) => Material(
      color: purpleDeep,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => RoomMatch(c))),
          child: Ink(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Color(0xff5026ac), Color(0xff9043db)])),
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                GentleFloat(
                    distance: 3,
                    child: SizedBox(
                        width: 56,
                        height: 58,
                        child: Stack(children: [
                          for (final front in [false, true])
                            Positioned(
                                left: front ? 13 : 3,
                                top: front ? 6 : 3,
                                child: Transform.rotate(
                                    angle: front ? .16 : -.22,
                                    child: Container(
                                        width: 39,
                                        height: 48,
                                        decoration: BoxDecoration(
                                            color: front ? sunCard : gold,
                                            border: Border.all(
                                                color: Colors.white, width: 2),
                                            borderRadius:
                                                BorderRadius.circular(9)),
                                        child: Image.asset(
                                            'assets/art/plant.png',
                                            cacheWidth: 120))))
                        ]))),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('Room Match',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 20)),
                      Text('${c.game.totalStars}/21 stars  •  Win coins & XP',
                          style: const TextStyle(color: Colors.white))
                    ])),
                const CircleAvatar(
                    backgroundColor: gold,
                    child:
                        Icon(Icons.play_arrow_rounded, color: forest, size: 32))
              ]))));
}

class RoomMatch extends StatefulWidget {
  final GameController c;
  const RoomMatch(this.c, {super.key});
  @override
  State<RoomMatch> createState() => _RoomMatchState();
}

class _RoomMatchState extends State<RoomMatch> {
  MatchRound? round;
  String? result;
  bool failed = false;
  GameState get g => widget.c.game;
  void start(int? i) => setState(() {
        round = i == null ? null : MatchRound(i);
        result = null;
        failed = false;
      });
  Future<void> saveWin(MatchRound r) async {
    setState(() {
      failed = false;
      result = 'Saving…';
    });
    String prize = '';
    try {
      await widget.c.change((game) {
        prize = game.finishMatch(r);
      }, reward: g.matchDays[roomTypes[r.stage]] != dayKey());
      if (mounted && round == r) setState(() => result = prize);
    } catch (_) {
      if (mounted && round == r) {
        setState(() {
          failed = true;
          result = 'Could not save your prize.';
        });
      }
    }
  }

  Future<void> flip(MatchRound r, int i) async {
    if (r.second != null || r.first == i || r.matched.contains(i)) return;
    final turn = r.flip(i);
    setState(() {});
    if (turn == Turn.first) return;
    await Future<void>.delayed(Duration(
        milliseconds: turn == Turn.miss || turn == Turn.lost ? 850 : 400));
    if (!mounted || round != r) return;
    if (turn == Turn.won) {
      await saveWin(r);
      return;
    }
    setState(() {
      if (turn == Turn.lost) {
        result = 'Out of moves';
      } else {
        r.closePair();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = round;
    return Scaffold(
        backgroundColor: cream,
        appBar: AppBar(
            backgroundColor: forest,
            foregroundColor: Colors.white,
            leading: r == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => start(null)),
            title: Text(r == null ? 'Room Match' : roomTypes[r.stage]),
            actions: [
              if (r != null && result == null)
                IconButton(
                    tooltip: 'Shuffle and restart',
                    icon: const Icon(Icons.refresh),
                    onPressed: () => start(r.stage))
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 530),
                    child: r == null
                        ? tour()
                        : result != null
                            ? summary(r)
                            : board(r)))));
  }

  Widget tour() => ListView(padding: const EdgeInsets.all(16), children: [
        Text('${g.totalStars} / 21 stars',
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w900, color: forest)),
        const SizedBox(height: 8),
        Progress(g.totalStars / 21),
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text(
                'Match all pairs before you run out of moves. Each room pays once a day. Earn 3 stars on your first win today for a gem. Finish the Study to win a floor lamp.')),
        for (int i = 0; i < decks.length; i++) stageTile(i)
      ]);
  Widget stageTile(int i) {
    final room = roomTypes[i];
    final open = g.unlocked(i);
    final paid = g.matchDays[room] == dayKey();
    return Card(
        color: open ? Colors.white : creamWarm,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
            enabled: open,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(roomAsset(room),
                    width: 60, height: 56, fit: BoxFit.cover, cacheWidth: 180)),
            title: Text('${i + 1}. $room',
                style: const TextStyle(fontWeight: FontWeight.w900)),
            subtitle:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                for (int s = 0; s < 3; s++)
                  Icon(Icons.star_rounded,
                      size: 19,
                      color: s < (g.matchStars[room] ?? 0)
                          ? goldDeep
                          : Colors.black26)
              ]),
              Text(paid ? 'Prize collected' : '${15 + i * 5} coins + 10 XP')
            ]),
            trailing: Icon(open ? Icons.play_circle_fill : Icons.lock_rounded,
                color: open ? green : muted, size: 30),
            onTap: open ? () => start(i) : null));
  }

  Widget board(MatchRound r) => Column(children: [
        Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${r.matched.length ~/ 2}/${r.pairs} pairs',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                Text('${r.limit - r.moves} moves left',
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: r.limit - r.moves <= 2 ? coralDeep : forest))
              ]),
              const SizedBox(height: 10),
              Progress(r.matched.length / r.cards.length),
              const SizedBox(height: 10),
              Text('3 stars in ${r.pairs + r.pairs ~/ 2} moves or fewer')
            ])),
        Expanded(child: LayoutBuilder(builder: (context, size) {
          final columns = r.pairs == 3 || r.pairs == 6 ? 3 : 4;
          final rows = (r.cards.length / columns).ceil();
          final side = ((size.maxHeight - 20) / rows)
              .clamp(0.0, (size.maxWidth - 20) / columns);
          return Center(
              child: SizedBox(
                  width: side * columns,
                  child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: columns,
                      children: [
                        for (int i = 0; i < r.cards.length; i++) tile(r, i)
                      ])));
        })),
        Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
                r.second != null
                    ? r.matched.contains(r.second)
                        ? 'Perfect pair!'
                        : 'Remember those two…'
                    : r.first == null
                        ? 'Flip a card'
                        : 'Find its twin',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w900, color: forest)))
      ]);
  Widget tile(MatchRound r, int i) {
    final done = r.matched.contains(i);
    final show = done || i == r.first || i == r.second;
    final item = itemById(r.cards[i]);
    return Semantics(
        button: true,
        label: show ? item.name : 'Hidden card ${i + 1}',
        child: GestureDetector(
            key: ValueKey('card-$i'),
            onTap: () => flip(r, i),
            child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: Container(
                    key: ValueKey(show),
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: done
                                ? [mintCard, Colors.white]
                                : show
                                    ? [sunCard, Colors.white]
                                    : [purple, purpleDeep]),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                            color: done
                                ? green
                                : show
                                    ? gold
                                    : Colors.white,
                            width: 2),
                        boxShadow: const [
                          BoxShadow(
                              color: Colors.black12,
                              offset: Offset(0, 3),
                              blurRadius: 2)
                        ]),
                    child: show
                        ? Stack(fit: StackFit.expand, children: [
                            Image.asset('assets/art/${item.art}.png',
                                cacheWidth: 240),
                            if (done)
                              const Align(
                                  alignment: Alignment.topRight,
                                  child: Icon(Icons.check_circle,
                                      color: green, size: 18))
                          ])
                        : const Icon(Icons.cottage_rounded,
                            color: lavenderCard, size: 32)))));
  }

  Widget summary(MatchRound r) {
    final won = r.matched.length == r.cards.length;
    return SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(children: [
          Icon(won ? Icons.emoji_events_rounded : Icons.replay_rounded,
              size: 88, color: won ? goldDeep : purple),
          if (won)
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (int i = 0; i < 3; i++)
                Icon(Icons.star_rounded,
                    size: 46, color: i < r.stars ? gold : Colors.black12)
            ]),
          Text(won ? 'Room cleared!' : 'Try again',
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w900, color: forest)),
          Text('${r.matched.length ~/ 2} pairs in ${r.moves} moves'),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(result!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold))),
          if (failed)
            GameButton('Retry save', onPressed: () => saveWin(r))
          else if (result != 'Saving…') ...[
            if (won && r.stage + 1 < decks.length)
              GameButton('Next room', onPressed: () => start(r.stage + 1)),
            const SizedBox(height: 12),
            GameButton('Play again',
                color: purple, onPressed: () => start(r.stage)),
            TextButton(
                onPressed: () => start(null), child: const Text('All rooms'))
          ]
        ]));
  }
}
