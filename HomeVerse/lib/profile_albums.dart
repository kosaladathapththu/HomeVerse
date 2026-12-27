import 'package:flutter/material.dart';
import 'collection_screen.dart';
import 'home_screens.dart' show BuilderScreen;
import 'game.dart';
import 'avatar_style.dart';
import 'arcade.dart';
import 'arcade_screen.dart';
import 'player_screens.dart' show AvatarScreen;
import 'life_gifts.dart';
import 'life_gifts_screen.dart';
import 'services.dart';
import 'theme.dart';
import 'world.dart' show roomAsset;

class AlbumEntry {
  final String name, hint;
  final bool unlocked;
  final String? image, furnitureId;
  final Treasure? mission;
  const AlbumEntry(this.name, this.unlocked, this.hint,
      {this.image, this.mission, this.furnitureId});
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
                image: 'assets/art/${item.art}.png', furnitureId: item.id)
      ];
  AlbumEntry treasure(Treasure t, String art) => AlbumEntry(
      t.title, g.habits.collectibles.contains(t.title), t.requirement,
      image: 'assets/art/$art.png', mission: t);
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
    ProfileAlbum('Outfits', lavenderCard, Icons.checkroom_rounded, [
      for (final style in avatarStyles)
        AlbumEntry(style.title, style.unlocked(g), style.requirement,
            image: style.id == 'Green'
                ? 'assets/art/habit_avatar_green.png'
                : 'assets/art/hero_avatar.png'),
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
    ProfileAlbum('Life rewards', lavenderCard, Icons.card_giftcard_rounded, [
      for (final gift in lifeGifts)
        AlbumEntry(gift.title, gift.claimed(g), gift.requirement,
            image: 'assets/art/${itemById(gift.furnitureId).art}.png',
            furnitureId: gift.furnitureId),
    ]),
    ProfileAlbum('Arcade prizes', sunCard, Icons.sports_esports_rounded, [
      for (final game in ArcadeGame.values)
        AlbumEntry(game.title, game.earned(g), 'Get a perfect round',
            image: 'assets/art/${itemById(game.furnitureId).art}.png',
            furnitureId: game.furnitureId),
    ]),
    ProfileAlbum('Special Rewards', lavenderCard, Icons.redeem_rounded, [
      treasure(Treasure.outfit, 'habit_avatar_green'),
      for (final (level, id) in GameState.milestones)
        AlbumEntry('Level $level · ${itemById(id).name}',
            g.habits.bonuses.contains('milestone:$level'), 'Reach level $level',
            image: 'assets/art/${itemById(id).art}.png', furnitureId: id)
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
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => album.name == 'Life rewards'
                ? LifeGiftsScreen(c)
                : album.name == 'Outfits'
                    ? AvatarScreen(c)
                    : album.name == 'Arcade prizes'
                        ? ArcadeScreen(c)
                        : _AlbumPage(c, album.name))),
        padding: const EdgeInsets.all(9),
        child:
            Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Row(children: [
            if (album.entries.first.image == null)
              Icon(album.icon, color: goldDeep, size: 38)
            else
              Image.asset(album.entries.first.image!,
                  width: 42, height: 42, cacheWidth: 136),
            const Spacer(),
            if (count == total)
              const Icon(Icons.stars, color: goldDeep)
            else
              Text('$count/$total',
                  style: const TextStyle(
                      color: forest, fontWeight: FontWeight.bold))
          ]),
          FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(album.name,
                  style: const TextStyle(
                      color: ink, fontSize: 15, fontWeight: FontWeight.w900))),
          Progress(count / total, height: 6)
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
                        : entry.unlocked &&
                                entry.furnitureId != null &&
                                c.game.rooms.isNotEmpty &&
                                c.game.available(entry.furnitureId!) > 0
                            ? () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => Scaffold(
                                        appBar: AppBar(
                                            title: const Text(
                                                'Decorate with reward')),
                                        body: BuilderScreen(c,
                                            initialItem: entry.furnitureId))))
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
                                        ? entry.furnitureId != null
                                            ? (c.game.available(
                                                        entry.furnitureId!) >
                                                    0
                                                ? (c.game.rooms.isNotEmpty
                                                    ? 'Available · Tap to decorate'
                                                    : 'Available · Create a room first')
                                                : 'In use in your home')
                                            : 'Unlocked'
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
                                  : entry.furnitureId != null &&
                                          c.game.rooms.isNotEmpty &&
                                          c.game.available(entry.furnitureId!) >
                                              0
                                      ? Icons.chair_rounded
                                      : Icons.check_circle_rounded,
                          color: entry.unlocked ? green : muted)
                    ]))
            ]));
      });
}
