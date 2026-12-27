import 'game.dart';
import 'habits.dart';

/// A read-only story layer over the existing level and reward system.
class JourneyChapter {
  final int level;
  final String title, story, art;
  final String? giftId;
  const JourneyChapter(this.level, this.title, this.story, this.art,
      [this.giftId]);
}

// These gifts match GameState.grantMilestones. No rewards are granted here.
const journeyChapters = [
  JourneyChapter(1, 'My first home',
      'Start with small improvements to your real home.', 'homeverse_cottage'),
  JourneyChapter(5, 'A room of my own',
      'Give your favourite room a new look.', 'dresser', 'dresser'),
  JourneyChapter(15, 'Little lights',
      'Create a warm, welcoming space.', 'floorlamp', 'floorlamp'),
  JourneyChapter(20, 'Green life',
      'Give your virtual garden a little love.', 'hedge', 'hedge'),
  JourneyChapter(30, 'Dream home',
      'Bring your favourite spaces together.', 'island', 'island'),
  JourneyChapter(50, 'HomeVerse champion',
      'Celebrate all the small steps you have taken.', 'topiary', 'topiary'),
  JourneyChapter(60, 'Garden retreat',
      'Make a peaceful spot to relax.', 'bench', 'bench'),
  JourneyChapter(70, 'Fresh start',
      'Refresh your favourite spaces.', 'vanity', 'vanity'),
  JourneyChapter(80, 'Cozy together',
      'Make room for a little comfort.', 'sofa', 'sofa'),
  JourneyChapter(90, 'Almost home',
      'Your dream home is getting closer.', 'tv', 'tv'),
  JourneyChapter(100, 'Dream House unlocked',
      'Explore your connected rooms from Home.', 'lantern', 'lantern'),
];

JourneyChapter currentChapter(int level) =>
    journeyChapters.lastWhere((chapter) => chapter.level <= level,
        orElse: () => journeyChapters.first);

JourneyChapter? nextChapter(int level) {
  for (final chapter in journeyChapters) {
    if (chapter.level > level) return chapter;
  }
  return null;
}

double chapterProgress(int xp) {
  final level = 1 + xp ~/ 100;
  final current = currentChapter(level);
  final next = nextChapter(level);
  if (next == null) return 1;
  final start = (current.level - 1) * 100;
  final end = (next.level - 1) * 100;
  return ((xp - start) / (end - start)).clamp(0.0, 1.0).toDouble();
}

/// Scheduled, applicable, incomplete tasks only. Optional tasks stay optional.
List<Responsibility> pendingAdventures(GameState game, DateTime now,
    {String? room}) {
  final tasks = game.habits.scheduled(game, now).where((r) =>
      (room == null || r.room == room) &&
      game.habits.reminderTime(r, now) != null &&
      (!game.habits.deferred.containsKey(game.habits.key(r, now)) ||
          !game.habits.reminderTime(r, now)!.isAfter(now))).toList();
  tasks.sort((a, b) {
    final byTime = a.time.compareTo(b.time);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  });
  return tasks;
}

String dayGreeting(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 18) return 'Good afternoon';
  return 'Good evening';
}

String todayEncouragement(DateTime now) => const [
      'A little progress is still progress.',
      'Small steps make a lovely home.',
      'Make a moment for yourself today.',
      'One small thing at a time.',
      'Your home, your pace.',
      'Little wins make a big difference.',
      'A fresh day, a fresh start.',
    ][now.weekday - 1];
