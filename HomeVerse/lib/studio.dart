import 'album_art.dart';
import 'package:flutter/material.dart';
import 'album_games.dart';
import 'game.dart';
import 'services.dart';
import 'theme.dart';

Widget art(String id, [double size = 52]) => Image.asset('assets/art/$id.png',
    width: size, height: size, cacheWidth: 180, fit: BoxFit.contain);

class Studio extends StatefulWidget {
  final GameController c;
  final int? initialBook;
  const Studio(this.c, {this.initialBook, super.key});
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  GameController get c => widget.c;
  late int? book = widget.initialBook;
  late var ranks = c.store.studioRanks();
  late final mail = c.store.inbox(c.accountId!);
  Future<void> gift(int level) async {
    try {
      final others = (await ranks).where((p) => p.id != c.accountId);
      if (!mounted) return;
      if (others.isEmpty) {
        toast(context, 'Add another profile on this device to send gifts.');
        return;
      }
      final to = await showDialog<String>(
          context: context,
          builder: (ctx) => SimpleDialog(
                  title:
                      Text('Gift one copy of ${itemById(prize(level)).name}'),
                  children: [
                    for (final p in others)
                      SimpleDialogOption(
                          onPressed: () => Navigator.pop(ctx, p.id),
                          child: Text('Send to ${p.name}'))
                  ]));
      if (to == null || !mounted) return;
      await c.store.sendCopy(c.accountId!, to, level);
      if (mounted) {
        toast(context, 'Sent! Open Album studio on their profile to claim.');
      }
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> play(int level) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => StudioPlay(c, level, send: () => gift(level))));
    if (mounted) setState(() => ranks = c.store.studioRanks());
  }

  @override
  Widget build(BuildContext context) {
    final g = c.game;
    return Scaffold(
        appBar: AppBar(
            title: Text(book == null ? 'Album studio' : books[book!].$1)),
        body: SafeArea(
            child: ScreenBody([
          if (book == null)
            FutureBuilder(
                future: ranks,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return const Text('Local scores unavailable');
                  }
                  if (!snap.hasData) return const LinearProgressIndicator();
                  return GameCard(
                      gradient: const LinearGradient(colors: [sunCard, peach]),
                      child: Column(children: [
                        const Text('Top 3 on this device',
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                color: forest)),
                        Row(children: [
                          for (final (i, p) in snap.data!.take(3).indexed)
                            Expanded(
                                child: Column(children: [
                              Icon(Icons.emoji_events_rounded,
                                  size: i == 0 ? 40 : 32,
                                  color: [
                                    goldDeep,
                                    Colors.blueGrey,
                                    Colors.brown
                                  ][i]),
                              Text('#${i + 1}  ${p.name}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text('${p.wins} / $studioSize wins')
                            ]))
                        ])
                      ]));
                }),
          if (book == null)
            FutureBuilder(
                future: mail,
                builder: (context, s) {
                  if (s.hasError) return const Text('Gift inbox unavailable');
                  return Column(children: [
                    for (final row in s.data ?? <Map<String, Object?>>[])
                      received(row['sender'] as String, row['name'] as String,
                          row['stage'] as int)
                  ]);
                }),
          if (book == null) ...[
            const Text(
                'Choose an album. Win each stage to keep the prize and gift one copy.'),
            AlbumShelf(g, (i) => setState(() => book = i))
          ] else ...[
            TextButton.icon(
                onPressed: () => setState(() => book = null),
                icon: const Icon(Icons.grid_view),
                label: const Text('All albums')),
            AlbumScene(
                book!,
                'Your gift collection',
                '${List.generate(5, (i) => book! * 5 + i).where((i) => cleared(g, i)).length} of 5 won',
                'play_chest',
                large: true),
            Row(children: [
              for (int i = book! * 5; i < book! * 5 + 5; i++)
                Expanded(
                    child: Tooltip(
                        message: itemById(prize(i)).name,
                        child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                                color: cleared(g, i) ? sunCard : cream,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: cleared(g, i) ? gold : cardBorder,
                                    width: 2)),
                            child:
                                Stack(alignment: Alignment.center, children: [
                              Opacity(
                                  opacity: cleared(g, i) ? 1 : .38,
                                  child: art(prize(i), 42)),
                              if (cleared(g, i))
                                const Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Icon(Icons.check_circle,
                                        color: forest, size: 16))
                            ]))))
            ]),
            for (int i = book! * 5; i < book! * 5 + 5; i++)
              GameCard(
                  padding: const EdgeInsets.all(6),
                  gradient: LinearGradient(
                      colors: cleared(g, i)
                          ? [mintCard, Colors.white]
                          : available(g, i)
                              ? [sunCard, peach]
                              : [lavenderCard, Colors.white]),
                  child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                      leading: art(prize(i)),
                      title: Text('${i % 5 + 1}. ${[
                        'Memory',
                        'Lights',
                        'Expert pairs',
                        'Perfect lights',
                        'Clean sweep'
                      ][i % 5]}'),
                      subtitle: Text(
                          '${cleared(g, i) ? "Won" : "Gift"}  /  ${itemById(prize(i)).name}'),
                      onTap: available(g, i) ? () => play(i) : null,
                      trailing: cleared(g, i)
                          ? IconButton(
                              tooltip: 'Gift a copy',
                              onPressed: () => gift(i),
                              icon: const Icon(Icons.redeem, color: forest))
                          : Icon(available(g, i)
                              ? Icons.play_circle
                              : Icons.lock_outline))),
            const Text('Clear the previous stage to unlock the next.')
          ]
        ])));
  }

  Widget received(String sender, String name, int level) {
    final key = 'mail:$sender:$level';
    if (c.game.habits.bonuses.contains(key)) return const SizedBox.shrink();
    return ListTile(
        leading: art(prize(level)),
        title: Text('${itemById(prize(level)).name} from $name'),
        trailing: FilledButton(
            onPressed: () async {
              try {
                await c.change((g) {
                  if (g.habits.bonuses.add(key)) g.awardFurniture(prize(level));
                }, reward: true);
                if (mounted) setState(() {});
              } catch (e) {
                if (mounted) toast(context, errorText(e));
              }
            },
            child: const Text('Claim')));
  }
}

class StudioPlay extends StatefulWidget {
  final GameController c;
  final int level;
  final VoidCallback? send;
  const StudioPlay(this.c, this.level, {this.send, super.key});
  @override
  State<StudioPlay> createState() => _StudioPlayState();
}

class _StudioPlayState extends State<StudioPlay> {
  late var r = StudioRound(widget.level);
  bool saving = false;
  Future<void> tap(int i) async {
    final current = r;
    if (r.over || r.second != null) return;
    setState(() => r.choose(i));
    if (r.second != null) {
      await Future<void>.delayed(const Duration(milliseconds: 720));
      if (mounted && current == r) setState(r.hide);
    } else if (r.won && !cleared(widget.c.game, r.level)) {
      saving = true;
      try {
        bool earned = false;
        await widget.c.change((g) => earned = current.collect(g), reward: true);
        if (mounted && earned) {
          final id = prize(current.level);
          await showPrize(context, widget.c,
              title: itemById(id).name,
              image: id,
              furniture: id,
              send: widget.send);
        }
      } catch (e) {
        if (mounted) toast(context, errorText(e));
      } finally {
        if (mounted) setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = prize(r.level);
    return Scaffold(
        appBar: AppBar(title: Text(books[r.level ~/ 5].$1)),
        body: SafeArea(
            child: ScreenBody([
          AlbumScene(r.level ~/ 5, itemById(id).name,
              cleared(widget.c.game, r.level) ? 'Collected' : 'Your gift', id,
              large: true),
          Text(
              r.sweep
                  ? 'Tap neighboring tiles to sweep every spot once. Finish at the flag. No diagonals.'
                  : r.memory
                      ? 'Find every pair in ${r.limit} turns.'
                      : 'Switch off every light. Taps flip the tile and its neighbors above, below, left and right.',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Row(children: [
            Expanded(child: Progress(1 - r.moves / r.limit, color: green)),
            const SizedBox(width: 12),
            Text('${r.limit - r.moves} turns left')
          ]),
          Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: GameCard(
                      padding: const EdgeInsets.all(9),
                      gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xff22665b), Color(0xff172b48)]),
                      child: GridView.count(
                          primary: false,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: r.sweep ? 5 : 4,
                          crossAxisSpacing: 7,
                          mainAxisSpacing: 7,
                          children: [
                            for (int i = 0;
                                i <
                                    (r.sweep
                                        ? 25
                                        : r.memory
                                            ? r.cards.length
                                            : 16);
                                i++)
                              tile(i)
                          ])))),
          if (r.over)
            TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 380),
                tween: Tween(begin: 0, end: 1),
                builder: (_, value, child) =>
                    Transform.scale(scale: value, child: child),
                child: GameCard(
                    color: r.won ? mintCard : peach,
                    child: Text(!r.won
                        ? r.sweep
                            ? 'Path blocked. Save the flag for last.'
                            : 'Out of turns. Try a different pattern.'
                        : saving
                            ? 'Saving…'
                            : cleared(widget.c.game, r.level)
                                ? '${itemById(id).name} collected! Gift a copy from the album.'
                                : 'Prize could not be saved. Please replay.'))),
          GameButton(r.won ? 'Back to album' : 'Restart',
              onPressed: saving
                  ? null
                  : () {
                      if (r.won) {
                        Navigator.pop(context);
                      } else {
                        setState(() => r = StudioRound(widget.level));
                      }
                    })
        ])));
  }

  Widget tile(int i) {
    if (r.sweep) {
      final wall = r.room.skip(2).contains(i);
      return Material(
          color: wall
              ? cream
              : r.matched.contains(i)
                  ? mintCard
                  : r.canSweep(i)
                      ? sunCard
                      : skyCard,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
              onTap: r.canSweep(i) ? () => tap(i) : null,
              child: Center(
                  child: wall
                      ? art(prize(r.level), 36)
                      : Icon(
                          i == r.first
                              ? Icons.cleaning_services
                              : i == r.room[1]
                                  ? Icons.flag
                                  : r.matched.contains(i)
                                      ? Icons.check
                                      : Icons.grain,
                          color: i == r.room[1] ? coralDeep : forest))));
    }
    final up = r.memory
        ? r.matched.contains(i) || r.first == i || r.second == i
        : r.board & (1 << i) != 0;
    return Semantics(
        key: ValueKey('studio-tile-$i'),
        button: true,
        label:
            'Tile ${i + 1}, ${up ? (r.memory ? itemById(r.cards[i]).name : "lit") : "closed"}',
        child: GestureDetector(
            onTap: () => tap(i),
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: up
                            ? [
                                Colors.white,
                                r.matched.contains(i) ? mintCard : sunCard
                              ]
                            : [
                                const Color(0xff476d79),
                                const Color(0xff203e51)
                              ]),
                    border:
                        Border.all(color: up ? gold : Colors.white, width: 2)),
                child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    child: up
                        ? art(r.memory ? r.cards[i] : prize(r.level))
                        : Icon(
                            r.memory
                                ? Icons.auto_awesome
                                : Icons.lightbulb_outline,
                            color: Colors.white54)))));
  }
}
