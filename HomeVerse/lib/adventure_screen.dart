import 'package:flutter/material.dart';
import 'adventure.dart';
import 'game.dart';
import 'play.dart';
import 'services.dart';
import 'theme.dart';

class JourneyPreview extends StatelessWidget {
  final GameController c;
  const JourneyPreview(this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    final g = c.game;
    final chapter = currentChapter(g.level);
    final next = nextChapter(g.level);
    return GameCard(
        color: lavenderCard,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => JourneyScreen(c))),
        child: Row(children: [
          SizedBox.square(dimension: 64, child: artPiece(chapter.art)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Your adventure',
                    style: TextStyle(color: purpleDeep, fontSize: 12,
                        fontWeight: FontWeight.w800)),
                Text(chapter.title,
                    style: const TextStyle(color: ink, fontSize: 17,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Progress(chapterProgress(g.xp), color: purple, height: 8),
                const SizedBox(height: 4),
                Text(next == null
                    ? 'All chapters reached!'
                    : 'Next: level ${next.level} · ${next.title}',
                    style: const TextStyle(fontSize: 12, color: muted)),
              ])),
          const Icon(Icons.chevron_right_rounded, color: purpleDeep),
        ]));
  }
}

class JourneyScreen extends StatelessWidget {
  final GameController c;
  const JourneyScreen(this.c, {super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final g = c.game;
        final current = currentChapter(g.level);
        final next = nextChapter(g.level);
        return Scaffold(
            appBar: AppBar(title: const Text('Adventure trail')),
            body: SafeArea(
                child: ScreenBody([
              GameCard(
                  color: mintCard,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Level ${g.level} · ${current.title}',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text(next == null
                            ? 'You reached every chapter. Keep enjoying your home!'
                            : '${(next.level - 1) * 100 - g.xp} XP to your next chapter.'),
                        const SizedBox(height: 10),
                        Progress(chapterProgress(g.xp), color: green, height: 12),
                        const SizedBox(height: 8),
                        const Text(
                            'Your chapters grow with your existing XP. Keep every reward and play at your own pace.',
                            style: TextStyle(fontSize: 12, color: muted)),
                      ])),
              for (final (index, chapter) in journeyChapters.indexed) ...[
                if (index > 0)
                  const Center(child: Icon(Icons.more_vert, color: goldDeep)),
                _ChapterTile(chapter, g, current == chapter),
              ],
              GameButton('How to play',
                  icon: Icons.play_circle_outline_rounded,
                  color: gold,
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const PracticeAdventure()))),
            ])));
      });
}

class _ChapterTile extends StatelessWidget {
  final JourneyChapter chapter;
  final GameState g;
  final bool current;
  const _ChapterTile(this.chapter, this.g, this.current);

  @override
  Widget build(BuildContext context) {
    final reached = g.level >= chapter.level;
    final gift = chapter.giftId;
    final claimed = g.habits.bonuses.contains('milestone:${chapter.level}');
    return GameCard(
        color: current ? sunCard : reached ? mintCard : Colors.white,
        borderColor: current ? goldDeep : cardBorder,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox.square(
              dimension: 76,
              child: Stack(children: [
                Positioned.fill(
                    child: Opacity(
                        opacity: reached ? 1 : .45,
                        child: artPiece(chapter.art))),
                if (!reached)
                  const Align(
                      alignment: Alignment.bottomRight,
                      child: Icon(Icons.lock_rounded, color: forest, size: 22)),
              ])),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Level ${chapter.level} · ${current ? 'YOU ARE HERE' : reached ? 'REACHED' : 'UPCOMING'}',
                    style: const TextStyle(fontSize: 11,
                        color: forest, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(chapter.title,
                    style: Theme.of(context).textTheme.titleMedium),
                Text(chapter.story,
                    style: const TextStyle(color: muted)),
                if (gift != null) ...[
                  const SizedBox(height: 7),
                  Text('${claimed ? 'Gift received' : 'Milestone gift'}: ${itemById(gift).name}',
                      style: const TextStyle(
                          color: purpleDeep, fontWeight: FontWeight.w700)),
                ],
              ])),
        ]));
  }
}

/// Replayable practice scene. It cannot change rewards or real-world tasks.
class PracticeAdventure extends StatefulWidget {
  const PracticeAdventure({super.key});

  @override
  State<PracticeAdventure> createState() => _PracticeAdventureState();
}

class _PracticeAdventureState extends State<PracticeAdventure> {
  bool tidy = false;

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Try an adventure')),
      body: SafeArea(
          child: ScreenBody([
        const Text('Practice mode · No real rewards',
            style: TextStyle(color: muted, fontWeight: FontWeight.w700)),
        GameCard(
            color: skyCard,
            child: Column(children: [
              Text(tidy ? 'Lovely! Your room changed.' : 'Let’s make the bed!',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              AspectRatio(
                  aspectRatio: 1.2,
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(fit: StackFit.expand, children: [
                        Image.asset('assets/art/room_bedroom.png',
                            fit: BoxFit.cover, cacheWidth: 720),
                        Align(
                            alignment: const Alignment(-.4, .55),
                            child: FractionallySizedBox(
                                widthFactor: .62,
                                heightFactor: .55,
                                child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 350),
                                    child: artPiece(tidy ? 'bed' : 'habit_bed_untidy')))),
                        Align(
                            alignment: const Alignment(.9, .85),
                            child: FractionallySizedBox(
                                widthFactor: .33,
                                heightFactor: .54,
                                child: artPiece(tidy ? 'play_win' : 'play_wave'))),
                      ]))),
              const SizedBox(height: 12),
              Text(tidy
                  ? 'In the real game, finish a responsibility at home, confirm it, and earn XP.'
                  : 'Try transforming this virtual bed. This is just a practice activity.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              GameButton(tidy ? 'Try again' : 'Make the virtual bed',
                  color: gold,
                  onPressed: () => setState(() => tidy = !tidy)),
            ])),
        GameButton('Back to my adventure',
            icon: Icons.home_rounded,
            onPressed: () => Navigator.of(context).pop()),
      ])));
}
