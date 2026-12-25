import 'package:flutter/material.dart';
import 'collection_screen.dart';
import 'game.dart';
import 'services.dart';
import 'theme.dart';
import 'world.dart' show roomAsset;

class AlbumEntry {
  final String name, hint;
  final bool unlocked;
  final String? image;
  final Treasure? mission;
  const AlbumEntry(this.name, this.unlocked, this.hint,
      {this.image, this.mission});
}

class ProfileAlbum {
  final String name;
  final Color tint;
  final IconData icon;
  final List<AlbumEntry> entries;
  const ProfileAlbum(this.name, this.tint, this.icon, this.entries);
  int get unlocked => entries.where((e) => e.unlocked).length;
}

List<ProfileAlbum> profileAlbums(GameState g) {
  List<AlbumEntry> inventory(Set<String> categories) => [
        for (final item in furniture)
          if (categories.contains(item.category))
            AlbumEntry(item.name, (g.owned[item.id] ?? 0) > 0,
                'Furniture shop · ${item.price} coins${item.level > 1 ? " · Level ${item.level}" : ""}',
                image: 'assets/art/${item.art}.png')
      ];
  AlbumEntry treasure(Treasure t, String art) => AlbumEntry(
      t.title, g.habits.collectibles.contains(t.title), t.requirement,
      image: 'assets/art/$art.png', mission: t);
  final chests = g.habits.bonuses.where((key) => key.endsWith(':chest')).length;
  final weekly =
      g.habits.bonuses.where((key) => key.endsWith(':weekly')).length;
  return [
    ProfileAlbum('Plants', mintCard, Icons.eco_rounded, [
      treasure(Treasure.bloom, 'first_bloom'),
      treasure(Treasure.fern, 'cozy_fern'),
      ...inventory({'Plants'})
    ]),
    ProfileAlbum(
        'Furniture', sunCard, Icons.chair_rounded, inventory({'Furniture'})),
    ProfileAlbum('Room Decor', lavenderCard, Icons.light_rounded,
        inventory({'Decor', 'Lighting'})),
    ProfileAlbum('Home Building', skyCard, Icons.cottage_rounded, [
      treasure(Treasure.cottage, 'homeverse_cottage'),
      treasure(Treasure.garden, 'topiary'),
      for (final type in roomTypes)
        AlbumEntry(
            type,
            g.rooms.any((r) =>
                r['type'] == type ||
                (type == 'Study' && r['type'] == 'Study room')),
            'Add this room to your home',
            image: roomAsset(type)),
      AlbumEntry('Dream House', g.mansionUnlocked, 'Reach level 100',
          image: 'assets/art/homeverse_cottage.png')
    ]),
    ProfileAlbum('Pets', sunCard, Icons.pets_rounded, [
      treasure(Treasure.cat, 'play_cat'),
      AlbumEntry('Cat companion', g.earned(Treasure.cat) || g.catFollows,
          'Complete Lead the cat home',
          image: 'assets/art/play_cat.png')
    ]),
    ProfileAlbum('Trophies', mintCard, Icons.emoji_events_rounded, [
      for (final goal in goals)
        AlbumEntry(
            goal.name,
            g.claimed.contains(goal.id),
            g.badgeProgress(goal.id) >= goal.target
                ? 'Ready to claim in Achievements'
                : goal.description)
    ]),
    ProfileAlbum('Special Rewards', lavenderCard, Icons.redeem_rounded, [
      treasure(Treasure.outfit, 'habit_avatar_green'),
      for (final (level, id) in GameState.milestones)
        AlbumEntry('Level $level · ${itemById(id).name}',
            g.habits.bonuses.contains('milestone:$level'), 'Reach level $level',
            image: 'assets/art/${itemById(id).art}.png')
    ]),
    ProfileAlbum('Appliances', skyCard, Icons.kitchen_rounded,
        inventory({'Appliances'})),
    ProfileAlbum('Room Match', sunCard, Icons.extension_rounded, [
      for (final room in roomTypes)
        AlbumEntry(room, (g.matchStars[room] ?? 0) > 0,
            'Win the $room stage in Room Match',
            image: roomAsset(room))
    ]),
    ProfileAlbum('Routine Stars', mintCard, Icons.wb_sunny_rounded, [
      for (final (routine, art) in const [
        ('Morning', 'play_window_done'),
        ('Leaving home', 'play_door_done'),
        ('Evening', 'play_lamp_done')
      ])
        for (final target in const [1, 7, 30])
          AlbumEntry(
              '$routine · $target ${target == 1 ? "day" : "days"}',
              g.habits.bonuses
                      .where((key) => key.endsWith(':routine:$routine'))
                      .length >=
                  target,
              'Finish the $routine routine on $target ${target == 1 ? "day" : "days"}',
              image: 'assets/art/$art.png')
    ]),
    ProfileAlbum('Collection Victories', lavenderCard, Icons.stars_rounded, [
      for (final t in Treasure.values)
        AlbumEntry(t.title, g.earned(t), 'Win the mission “${t.mission}”',
            image: 'assets/art/${[
              'first_bloom',
              'cozy_fern',
              'homeverse_cottage',
              'habit_avatar_green',
              'play_cat_done',
              'topiary'
            ][t.index]}.png',
            mission: t)
    ]),
    ProfileAlbum('Chests & Gifts', sunCard, Icons.redeem_rounded, [
      for (final target in const [1, 7, 30, 100])
        AlbumEntry('$target daily ${target == 1 ? "chest" : "chests"}',
            chests >= target, 'Open daily chests · $chests/$target',
            image: 'assets/art/play_chest_done.png'),
      for (final target in const [1, 4, 12])
        AlbumEntry('$target weekly ${target == 1 ? "gift" : "gifts"}',
            weekly >= target, 'Claim weekly garden gifts · $weekly/$target',
            image: 'assets/art/flowers.png')
    ])
  ];
}

class AlbumCover extends StatelessWidget {
  final ProfileAlbum album;
  final GameController c;
  const AlbumCover(this.c, this.album, {super.key});
  @override
  Widget build(BuildContext context) {
    final count = album.unlocked, total = album.entries.length;
    return GameCard(
        gradient: LinearGradient(colors: [album.tint, Colors.white]),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => _AlbumPage(c, album.name))),
        child: Row(children: [
          Container(
              width: 60,
              height: 64,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border(
                      left: BorderSide(
                          width: 5, color: forest.withValues(alpha: .25)))),
              child: album.entries.first.image == null
                  ? Icon(album.icon, size: 38, color: goldDeep)
                  : Image.asset(album.entries.first.image!, cacheWidth: 160)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(album.name,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Progress(count / total, height: 9),
                const SizedBox(height: 5),
                Text('$count/$total unlocked · ${total - count} locked',
                    style: const TextStyle(
                        color: forest,
                        fontSize: 12,
                        fontWeight: FontWeight.w700))
              ])),
          Icon(
              count == total
                  ? Icons.stars_rounded
                  : Icons.chevron_right_rounded,
              color: count == total ? goldDeep : forest)
        ]));
  }
}

class _AlbumPage extends StatelessWidget {
  final GameController c;
  final String name;
  const _AlbumPage(this.c, this.name);
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final album = profileAlbums(c.game).firstWhere((a) => a.name == name);
        final count = album.unlocked, total = album.entries.length;
        return Scaffold(
            appBar: AppBar(title: Text(name)),
            body: ScreenBody([
              GameCard(
                  color: album.tint,
                  child: Column(children: [
                    Icon(album.icon, size: 36, color: forest),
                    const SizedBox(height: 8),
                    Text('$count of $total unlocked',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 10),
                    Progress(count / total, height: 12)
                  ])),
              for (final entry in album.entries)
                GameCard(
                    color: entry.unlocked ? Colors.white : cream,
                    onTap: entry.unlocked && entry.mission != null
                        ? () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) =>
                                CollectionScreen(c, entry.mission!)))
                        : null,
                    child: Row(children: [
                      SizedBox.square(
                          dimension: 54,
                          child: Opacity(
                              opacity: entry.unlocked ? 1 : .45,
                              child: entry.image == null
                                  ? Icon(album.icon,
                                      size: 40,
                                      color: entry.unlocked ? goldDeep : muted)
                                  : Image.asset(entry.image!,
                                      cacheWidth: 160))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(entry.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, color: ink)),
                            Text(
                                !entry.unlocked
                                    ? 'Locked · ${entry.hint}'
                                    : entry.mission == null
                                        ? 'Unlocked'
                                        : 'Unlocked · ${entry.mission!.mission}',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: entry.unlocked ? forest : muted,
                                    fontWeight: FontWeight.w600))
                          ])),
                      Icon(
                          !entry.unlocked
                              ? Icons.lock_rounded
                              : entry.mission != null
                                  ? Icons.play_circle_fill_rounded
                                  : Icons.check_circle_rounded,
                          color: entry.unlocked ? green : muted)
                    ]))
            ]));
      });
}
