import 'studio.dart';
import 'profile_albums.dart';
import 'avatar_style.dart';
import 'life_week_screen.dart';
import 'life_gifts_screen.dart';
import 'backup_screen.dart';
import 'cloud_sync_screen.dart';
import 'dream_house.dart';
import 'appliance_screens.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';
import 'habits.dart' show levelTitle;
import 'world.dart' show WorldAvatar;
import 'services.dart';
import 'theme.dart';
import 'main.dart' show openPage, openReminder;

class ProfileScreen extends StatelessWidget {
  final GameController c;
  const ProfileScreen(this.c, {super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final g = c.game;
        final claimable = goals
            .where((b) =>
                !g.claimed.contains(b.id) && g.badgeProgress(b.id) >= b.target)
            .length;
        final albums = profileAlbums(g);
        final collected = albums.fold<int>(0, (n, a) => n + a.unlocked);
        final routines =
            g.habits.bonuses.where((key) => key.contains(':routine:')).length;
        return ScreenBody([
          GameCard(
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xffdef6fb),
                    Color(0xffd8f4cf),
                    Color(0xffffefc6)
                  ]),
              borderColor: Colors.white,
              child: Column(children: [
                Row(children: [
                  GentleFloat(distance: 4, child: AvatarView(g, size: 92)),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(g.name.isEmpty ? 'My profile' : g.name,
                            style: Theme.of(context).textTheme.headlineSmall),
                        Text('Level ${g.level} · ${levelTitle(g.level)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, color: forest)),
                        const SizedBox(height: 8),
                        Progress(g.levelXp / 100, height: 12),
                        const SizedBox(height: 5),
                        Text(
                            g.mansionUnlocked
                                ? 'Max level reached'
                                : '${100 - g.levelXp} XP to next level',
                            style: const TextStyle(
                                color: forest,
                                fontSize: 12,
                                fontWeight: FontWeight.w700))
                      ]))
                ]),
                const SizedBox(height: 16),
                Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      Tag('${g.xp} XP',
                          icon: Icons.star_rounded, color: purple, solid: true),
                      Tag('${g.coins} coins',
                          icon: Icons.monetization_on_rounded,
                          color: gold,
                          solid: true),
                      Tag('${g.gems} gems',
                          icon: Icons.diamond_rounded,
                          color: forest,
                          solid: true),
                      Tag('${g.streak} day streak',
                          icon: Icons.local_fire_department_rounded,
                          color: coral,
                          solid: true)
                    ]),
                const SizedBox(height: 14),
                SizedBox(
                    width: double.infinity,
                    child: GameButton('Customize avatar',
                        compact: true,
                        icon: Icons.palette_rounded,
                        color: gold,
                        onPressed: () => openPage(context, AvatarScreen(c))))
              ])),
          const SectionTitle('My progress'),
          Stats([
            (
              '${g.missionsDone}',
              'Completed tasks',
              Icons.task_alt_rounded,
              green
            ),
            ('$routines', 'Routines finished', Icons.wb_sunny_rounded, goldDeep)
          ]),
          Stats([
            ('$collected', 'Collectibles', Icons.auto_awesome_rounded, purple),
            (
              '${g.placements.length}',
              'Decorations placed',
              Icons.chair_rounded,
              forest
            )
          ]),
          MenuTile(
              title: 'My life journey',
              subtitle: 'Weekly activities, calendar and attendance',
              icon: Icons.insights_rounded,
              badgeColor: mintCard,
              iconColor: forest,
              onTap: () => openPage(context, LifeWeekScreen(c))),
          LifeGiftPreview(c),
          const SectionTitle('Collection albums'),
          MenuTile(
              title: 'Album studio',
              subtitle: '12 albums / 60 stages / Gifts and top 3',
              icon: Icons.auto_awesome,
              badgeColor: sunCard,
              iconColor: forest,
              onTap: () => openPage(context, Studio(c))),
          GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 3 : 2,
              mainAxisExtent: 122,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              shrinkWrap: true,
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final album in albums)
                  if (album.name != 'Life rewards') AlbumCover(c, album)
              ]),
          const SectionTitle('My home'),
          DreamHouseBanner(c),
          ListTile(
              leading: const Icon(Icons.devices_other),
              title: const Text('Appliances & maintenance'),
              onTap: () => openPage(
                  context,
                  Scaffold(
                      appBar: AppBar(title: const Text('Appliances')),
                      body: InventoryScreen(c)))),
          MenuTile(
              title: 'Achievements',
              subtitle: '${g.claimed.length}/${goals.length} rewards claimed',
              icon: Icons.emoji_events_rounded,
              badgeColor: gold,
              iconColor: forestDeep,
              badge: claimable > 0 ? '$claimable READY' : null,
              onTap: () => openPage(context, AchievementsScreen(c))),
          MenuTile(
              title: 'Furniture shop',
              subtitle: 'Spend coins on new decor',
              icon: Icons.storefront_rounded,
              badgeColor: lavenderCard,
              iconColor: purple,
              onTap: () => openPage(context, FurnitureShop(c))),
          MenuTile(
              title: 'Energy tracker',
              subtitle: 'Log and review your energy usage',
              icon: Icons.bolt_rounded,
              badgeColor: mintCard,
              iconColor: green,
              onTap: () => openPage(context, EnergyScreen(c))),
          MenuTile(
              title: 'Notifications',
              subtitle: 'Your mission and maintenance updates',
              icon: Icons.notifications_rounded,
              badgeColor: sunCard,
              iconColor: forestDeep,
              badge: g.unread > 0 ? '${g.unread}' : null,
              onTap: () => openPage(context, NotificationsScreen(c))),
          MenuTile(
              title: 'Settings',
              subtitle: 'Manage home and preferences',
              icon: Icons.settings_rounded,
              badgeColor: skyCard,
              iconColor: forest,
              onTap: () => openPage(context, SettingsScreen(c))),
        ]);
      });
}

class AvatarView extends StatelessWidget {
  final GameState g;
  final double size;
  const AvatarView(this.g, {this.size = 120, super.key});
  @override
  Widget build(BuildContext context) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xffb5ebff), Color(0xffb9e9bd)]),
          border: Border.all(color: Colors.white, width: 4.5),
          boxShadow: [
            BoxShadow(
                color: forest.withValues(alpha: .2),
                offset: const Offset(0, 5)),
            BoxShadow(
                color: gold.withValues(alpha: .28),
                blurRadius: 16,
                spreadRadius: 1)
          ]),
      child: Center(child: WorldAvatar(g, size: size * .55)));
}

class AvatarScreen extends StatefulWidget {
  final GameController c;
  const AvatarScreen(this.c, {super.key});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
  String? previewOutfit, previewPose;
  bool saving = false;

  Future<void> wear(AvatarStyle style) async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await widget.c.change((g) {
        if (!wearAvatarStyle(g, style.id)) {
          throw StateError('This outfit is still locked.');
        }
      });
      if (mounted) toast(context, '${style.title} equipped!');
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> hair(String value) async {
    try {
      await widget.c.change((g) => g.avatarHair = value);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.c,
      builder: (context, _) {
        final g = widget.c.game;
        final style = avatarStyle(previewOutfit ?? g.avatarOutfit);
        final unlocked = avatarStyles.where((s) => s.unlocked(g)).length;
        final equipped = style.id == g.avatarOutfit;
        return Scaffold(
          appBar: AppBar(title: const Text('Avatar wardrobe')),
          body: SafeArea(
              child: ScreenBody([
            GameCard(
                gradient: LinearGradient(colors: [
                  style.color.withValues(alpha: .18),
                  sunCard,
                  Colors.white
                ]),
                child: Column(children: [
                  Row(children: [
                    Expanded(
                        child: Text(style.title,
                            style: const TextStyle(
                                fontSize: 20,
                                color: forest,
                                fontWeight: FontWeight.w900))),
                    Tag(
                        equipped
                            ? 'Equipped'
                            : style.unlocked(g)
                                ? 'Preview'
                                : 'Locked',
                        color: equipped ? green : purple),
                  ]),
                  const SizedBox(height: 6),
                  SizedBox(
                      height: 184,
                      child: Center(
                          child: WorldAvatar(g,
                              size: 105,
                              pose: previewPose,
                              outfitOverride: style.id))),
                  Text(style.unlocked(g) ? 'Ready to wear' : style.requirement,
                      style: const TextStyle(color: muted)),
                  const SizedBox(height: 10),
                  SizedBox(
                      height: 54,
                      width: double.infinity,
                      child: GameButton(
                          equipped
                              ? 'Currently wearing'
                              : style.unlocked(g)
                                  ? 'Wear this outfit'
                                  : style.requirement,
                          icon: equipped
                              ? Icons.check_circle_rounded
                              : style.unlocked(g)
                                  ? Icons.checkroom_rounded
                                  : Icons.lock_rounded,
                          color: gold,
                          compact: true,
                          onPressed: saving || equipped || !style.unlocked(g)
                              ? null
                              : () => wear(style))),
                ])),
            GameCard(
                color: lavenderCard,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(
                          'Outfits · $unlocked/${avatarStyles.length}'),
                      const Text('Tap a color to try it on before wearing it.',
                          style: TextStyle(color: muted, fontSize: 12)),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final option in avatarStyles)
                          ChoiceChip(
                              avatar: CircleAvatar(
                                  backgroundColor: option.color,
                                  child: option.unlocked(g)
                                      ? null
                                      : const Icon(Icons.lock_rounded,
                                          color: Colors.white, size: 13)),
                              label: Text(option.title),
                              selected: style.id == option.id,
                              onSelected: (_) =>
                                  setState(() => previewOutfit = option.id)),
                      ]),
                    ])),
            GameCard(
                color: mintCard,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Hairstyle'),
                      Wrap(spacing: 8, children: [
                        for (final value in ['Classic', 'Side part'])
                          ChoiceChip(
                              label: Text(value),
                              selected: g.avatarHair == value,
                              onSelected: (_) => hair(value)),
                      ]),
                    ])),
            GameCard(
                color: skyCard,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Expressions & actions'),
                      const Text('Try your outfit with different game poses.',
                          style: TextStyle(color: muted, fontSize: 12)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, runSpacing: 4, children: [
                        ChoiceChip(
                            label: const Text('Idle'),
                            selected: previewPose == null,
                            onSelected: (_) =>
                                setState(() => previewPose = null)),
                        for (final entry in avatarPoses.entries)
                          ChoiceChip(
                              label: Text(entry.value),
                              selected: previewPose == entry.key,
                              onSelected: (_) =>
                                  setState(() => previewPose = entry.key)),
                      ]),
                    ])),
            const Text(
                'Outfits are cosmetic. They never affect XP, task '
                'confirmation or real-life progress.',
                style: TextStyle(color: muted, fontSize: 12)),
          ])),
        );
      });
}

class AchievementsScreen extends StatelessWidget {
  final GameController c;
  const AchievementsScreen(this.c, {super.key});
  static const icons = [
    Icons.cottage_rounded,
    Icons.meeting_room_rounded,
    Icons.devices_rounded,
    Icons.cleaning_services_rounded,
    Icons.build_rounded,
    Icons.chair_rounded,
    Icons.bolt_rounded,
    Icons.local_fire_department_rounded,
    Icons.star_rounded
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final g = c.game;
            return ScreenBody([
              const PageTitle(
                  'Achievements', 'Small wins deserve big celebrations',
                  icon: Icons.emoji_events_rounded),
              GameCard(
                  gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xfffff2c9), Color(0xffffdc85)]),
                  borderColor: Colors.white,
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    const IconMedallion(Icons.emoji_events_rounded,
                        color: gold, iconColor: forestDeep, size: 64),
                    const SizedBox(height: 10),
                    Text('${g.claimed.length} / ${goals.length} claimed',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 10),
                    Progress(g.claimed.length / goals.length,
                        color: gold, height: 15)
                  ])),
              for (int i = 0; i < goals.length; i++)
                Builder(builder: (context) {
                  final b = goals[i],
                      progress = g.badgeProgress(b.id),
                      claimed = g.claimed.contains(b.id),
                      ready = progress >= b.target;
                  return GameCard(
                      color: claimed
                          ? mintCard
                          : ready
                              ? sunCard
                              : Colors.white,
                      borderColor: claimed
                          ? green.withValues(alpha: .5)
                          : ready
                              ? gold
                              : cardBorder,
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconMedallion(icons[i],
                                color: claimed
                                    ? green
                                    : ready
                                        ? gold
                                        : const Color(0xffe3e7df),
                                iconColor: claimed
                                    ? Colors.white
                                    : ready
                                        ? forestDeep
                                        : muted,
                                size: 52),
                            const SizedBox(width: 13),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(b.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                  Text(b.description,
                                      style: const TextStyle(
                                          color: muted,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 8),
                                  Progress(progress / b.target,
                                      color: claimed ? green : purple,
                                      height: 12),
                                  const SizedBox(height: 6),
                                  Wrap(spacing: 6, runSpacing: 4, children: [
                                    Tag('${math.min(progress, b.target)}/${b.target}',
                                        color: claimed ? green : purple),
                                    Tag('+${b.coins} coins · +1 gem',
                                        color: gold, solid: ready && !claimed)
                                  ]),
                                  const SizedBox(height: 9),
                                  GameButton(
                                      claimed
                                          ? 'Claimed'
                                          : ready
                                              ? 'Claim reward'
                                              : 'Locked',
                                      color: claimed ? green : gold,
                                      compact: true,
                                      icon: claimed
                                          ? Icons.check_rounded
                                          : ready
                                              ? Icons.card_giftcard_rounded
                                              : Icons.lock_rounded,
                                      onPressed: !claimed && ready
                                          ? () async {
                                              try {
                                                bool claimed = false;
                                                await c.change((g) {
                                                  claimed = g.claim(b);
                                                }, reward: true);
                                                if (claimed) {
                                                  if (!context.mounted) return;
                                                  toast(context,
                                                      'Achievement reward unlocked!');
                                                }
                                              } catch (e) {
                                                if (!context.mounted) return;
                                                toast(context, errorText(e));
                                              }
                                            }
                                          : null)
                                ]))
                          ]));
                })
            ]);
          }));
}

class FurnitureShop extends StatefulWidget {
  final GameController c;
  const FurnitureShop(this.c, {super.key});
  @override
  State<FurnitureShop> createState() => _FurnitureShopState();
}

class _FurnitureShopState extends State<FurnitureShop> {
  String category = 'All';
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: widget.c,
          builder: (context, _) {
            final g = widget.c.game,
                items = furniture
                    .where((i) => category == 'All' || i.category == category);
            return ScreenBody([
              const PageTitle('Furniture shop', 'Make your home more magical',
                  icon: Icons.storefront_rounded),
              Stack(children: [
                const Art('shop',
                    height: 165,
                    width: double.infinity,
                    radius: 24,
                    framed: true),
                Positioned(
                    right: 12,
                    top: 12,
                    child: CurrencyPill(
                        value: '${g.coins}',
                        icon: Icons.monetization_on_rounded,
                        color: gold,
                        iconColor: forestDeep,
                        textColor: forestDeep))
              ]),
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final s in furnitureCategories)
                      Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                              label: Text(s),
                              selected: category == s,
                              onSelected: (_) => setState(() => category = s)))
                  ])),
              GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: .79,
                  children: [
                    for (final item in items)
                      GameCard(
                          padding: const EdgeInsets.all(10),
                          borderColor: g.level < item.level
                              ? cardBorder
                              : (g.owned[item.id] ?? 0) > 0
                                  ? green.withValues(alpha: .45)
                                  : cardBorder,
                          child: Column(children: [
                            Expanded(
                                child: Stack(children: [
                              Positioned.fill(
                                  child: Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(15),
                                          gradient: const RadialGradient(
                                              radius: .85,
                                              colors: [
                                                Colors.white,
                                                Color(0xffe7f0de)
                                              ])),
                                      child: Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Image.asset(
                                              'assets/art/${item.art}.png',
                                              fit: BoxFit.contain,
                                              cacheWidth: 320)))),
                              if ((g.owned[item.id] ?? 0) > 0)
                                Positioned(
                                    right: 4,
                                    top: 4,
                                    child: Tag('x${g.owned[item.id]}',
                                        color: green, solid: true)),
                              if (g.level < item.level)
                                Positioned(
                                    left: 4,
                                    top: 4,
                                    child: Tag('Lv ${item.level}',
                                        icon: Icons.lock_rounded,
                                        color: purple,
                                        solid: true)),
                            ])),
                            const SizedBox(height: 6),
                            Text(item.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                    color: ink),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            Text('Owned: ${g.owned[item.id] ?? 0}',
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    color: muted,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            SizedBox(
                                width: double.infinity,
                                child: GameButton(
                                    g.level < item.level
                                        ? 'Level ${item.level}'
                                        : '${item.price} coins',
                                    icon: g.level < item.level
                                        ? Icons.lock_rounded
                                        : Icons.monetization_on_rounded,
                                    compact: true,
                                    color: gold,
                                    onPressed: g.level < item.level ||
                                            g.coins < item.price
                                        ? null
                                        : () async {
                                            final ok = await showDialog<bool>(
                                                context: context,
                                                builder: (ctx) => AlertDialog(
                                                        title: Text(
                                                            'Buy ${item.name}?'),
                                                        content: Text(item
                                                                    .category ==
                                                                'Appliances'
                                                            ? 'Spend ${item.price} coins? This decorative appliance does not track energy use.'
                                                            : 'Spend ${item.price} coins? You can place this item in the room builder.'),
                                                        actions: [
                                                          TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                      ctx,
                                                                      false),
                                                              child: const Text(
                                                                  'Cancel')),
                                                          FilledButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                      ctx,
                                                                      true),
                                                              child: const Text(
                                                                  'Buy'))
                                                        ]));
                                            if (ok == true) {
                                              try {
                                                bool bought = false;
                                                await widget.c.change((g) {
                                                  bought = g.buy(item);
                                                });
                                                if (!context.mounted) return;
                                                toast(
                                                    context,
                                                    bought
                                                        ? 'Added to your furniture inventory'
                                                        : 'Not enough coins or level too low');
                                              } catch (e) {
                                                if (!context.mounted) return;
                                                toast(context, errorText(e));
                                              }
                                            }
                                          }))
                          ]))
                  ]),
              const Text(
                  'Coins are virtual rewards only. No real-money purchases.',
                  style: TextStyle(color: muted, fontSize: 12),
                  textAlign: TextAlign.center)
            ]);
          }));
}

class EnergyScreen extends StatelessWidget {
  final GameController c;
  const EnergyScreen(this.c, {super.key});
  Future<void> reading(BuildContext context,
      {Map<String, dynamic>? old}) async {
    var amount = old == null ? '' : asDouble(old['kwh']).toString();
    var tariff = old == null ? '0' : asDouble(old['tariff']).toString();
    final form = GlobalKey<FormState>();
    String date = old?['date']?.toString() ?? dayKey();
    final result = await showDialog<(String, double, double)>(
        context: context,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, setState) => AlertDialog(
                    title: const Text('Record daily usage'),
                    content: SingleChildScrollView(
                        child: Form(
                            key: form,
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                      'Enter energy used for this day in kWh, not the cumulative meter reading.',
                                      style: TextStyle(
                                          color: muted, fontSize: 12)),
                                  ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(date),
                                      leading: const Icon(Icons.calendar_today),
                                      onTap: old != null
                                          ? null
                                          : () async {
                                              final d = await showDatePicker(
                                                  context: ctx,
                                                  initialDate:
                                                      DateTime.tryParse(date) ??
                                                          DateTime.now(),
                                                  firstDate: DateTime(2000),
                                                  lastDate: DateTime.now());
                                              if (ctx.mounted && d != null) {
                                                setState(
                                                    () => date = dayKey(d));
                                              }
                                            }),
                                  TextFormField(
                                      initialValue: amount,
                                      onChanged: (v) => amount = v,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      decoration: const InputDecoration(
                                          labelText: 'Daily usage (kWh)'),
                                      validator: (v) {
                                        final n = double.tryParse(v ?? '');
                                        return n == null ||
                                                !n.isFinite ||
                                                n < 0 ||
                                                n > 100000
                                            ? 'Enter a valid non-negative amount'
                                            : null;
                                      }),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                      initialValue: tariff,
                                      onChanged: (v) => tariff = v,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      decoration: const InputDecoration(
                                          labelText:
                                              'Cost per kWh (LKR, optional)'),
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) {
                                          return null;
                                        }
                                        final n = double.tryParse(v);
                                        return n == null ||
                                                !n.isFinite ||
                                                n < 0 ||
                                                n > 100000
                                            ? 'Enter a valid cost'
                                            : null;
                                      })
                                ]))),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () {
                            if (form.currentState!.validate()) {
                              Navigator.pop(ctx, (
                                date,
                                double.parse(amount),
                                double.tryParse(tariff) ?? 0.0
                              ));
                            }
                          },
                          child: const Text('Save'))
                    ])));
    if (context.mounted && result != null) {
      try {
        await c.change((g) => g.recordEnergy(result.$1, result.$2, result.$3));
        if (!context.mounted) return;
        toast(context, 'Reading saved.');
      } catch (e) {
        if (!context.mounted) return;
        toast(context, errorText(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final g = c.game;
            final now = DateTime.now();
            final month = g.energy
                .where((e) => e['date']
                    .toString()
                    .startsWith(dayKey(now).substring(0, 7)))
                .toList();
            final usage =
                month.fold<double>(0, (s, e) => s + asDouble(e['kwh']));
            final cost = month.fold<double>(
                0, (s, e) => s + asDouble(e['kwh']) * asDouble(e['tariff']));
            final dates = List.generate(7,
                (i) => dayKey(DateTime(now.year, now.month, now.day - 6 + i)));
            final values = dates.map((d) {
              final r = g.energy.where((e) => e['date'] == d);
              return r.isEmpty ? null : asDouble(r.first['kwh']);
            }).toList();
            final max = values.fold<double>(1, (s, e) => math.max(s, e ?? 0));
            return ScreenBody([
              const PageTitle(
                  'Energy tracker', 'Understand your home energy habits',
                  icon: Icons.bolt_rounded),
              Stats([
                (
                  usage.toStringAsFixed(1),
                  'kWh this month',
                  Icons.bolt_rounded,
                  green
                ),
                (
                  'Rs ${cost.toStringAsFixed(0)}',
                  'Estimated cost',
                  Icons.payments_rounded,
                  purple
                ),
                (
                  '${month.length}',
                  'Days logged',
                  Icons.calendar_month_rounded,
                  coral
                )
              ]),
              GameCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const SectionTitle('Last 7 days'),
                    const Text('Daily usage in kWh',
                        style: TextStyle(color: muted, fontSize: 12)),
                    const SizedBox(height: 16),
                    SizedBox(
                        height: 180,
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (int i = 0; i < 7; i++)
                                Expanded(
                                    child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                      Text(
                                          values[i] == null
                                              ? '—'
                                              : values[i]!.toStringAsFixed(1),
                                          style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 4),
                                      Container(
                                          width: 24,
                                          height: values[i] == null
                                              ? 4
                                              : math
                                                  .max(
                                                      4, values[i]! / max * 128)
                                                  .toDouble(),
                                          decoration: BoxDecoration(
                                              gradient: values[i] == null
                                                  ? null
                                                  : const LinearGradient(
                                                      begin:
                                                          Alignment.topCenter,
                                                      end: Alignment
                                                          .bottomCenter,
                                                      colors: [lime, green]),
                                              color: values[i] == null
                                                  ? const Color(0xffe0e1d9)
                                                  : null,
                                              borderRadius:
                                                  BorderRadius.circular(7))),
                                      const SizedBox(height: 6),
                                      Text(dates[i].substring(8),
                                          style: const TextStyle(
                                              fontSize: 11, color: muted))
                                    ]))
                            ])),
                    const Text(
                        '— indicates no reading. Missing days are not treated as zero usage.',
                        style: TextStyle(color: muted, fontSize: 11))
                  ])),
              GameButton('Log daily usage',
                  icon: Icons.add_circle_rounded,
                  color: gold,
                  onPressed: () => reading(context)),
              const SectionTitle('Recent readings'),
              if (g.energy.isEmpty)
                const EmptyState('No readings yet',
                    'Add your first daily reading to see trends.',
                    icon: Icons.bolt_rounded),
              for (final e in g.energy.reversed.take(31))
                GameCard(
                    child: Row(children: [
                  const Icon(Icons.bolt_rounded, color: green, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(e['date'].toString(),
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        Text(
                            '${asDouble(e['kwh']).toStringAsFixed(2)} kWh • Rs ${(asDouble(e['kwh']) * asDouble(e['tariff'])).toStringAsFixed(2)} estimated',
                            style: const TextStyle(color: muted, fontSize: 12))
                      ])),
                  IconButton(
                      tooltip: 'Edit reading',
                      onPressed: () => reading(context, old: e),
                      icon: const Icon(Icons.edit_rounded, color: forest)),
                  IconButton(
                      tooltip: 'Delete reading',
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                                    title: const Text('Delete this reading?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, false),
                                          child: const Text('Cancel')),
                                      FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, true),
                                          child: const Text('Delete'))
                                    ]));
                        if (ok == true) {
                          await c.change((g) => g.energy
                              .removeWhere((r) => r['date'] == e['date']));
                        }
                      },
                      icon: const Icon(Icons.delete_outline, color: coral))
                ])),
              const GameCard(
                  color: Color(0xffe0f4d5),
                  child: Text(
                      'Cost is a simple estimate using your entered per-kWh rate. It does not include fixed charges, taxes or tiered electricity tariffs.',
                      style: TextStyle(color: forest, fontSize: 12)))
            ]);
          }));
}

class NotificationsScreen extends StatelessWidget {
  final GameController c;
  const NotificationsScreen(this.c, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final g = c.game;
            return ScreenBody([
              PageTitle('Notifications', '${g.unread} unread updates',
                  icon: Icons.notifications_rounded),
              GameButton('Mark all as read',
                  icon: Icons.done_all_rounded,
                  compact: true,
                  onPressed: g.unread == 0
                      ? null
                      : () => c.change((g) {
                            for (final a in g.alerts) {
                              a['read'] = true;
                            }
                          })),
              if (g.alerts.isEmpty)
                const EmptyState('All caught up',
                    'Mission and maintenance notifications will appear here.',
                    icon: Icons.notifications_none_rounded),
              for (final a in g.alerts)
                GameCard(
                    color: a['read'] == true ? Colors.white : mintCard,
                    borderColor: a['read'] == true
                        ? cardBorder
                        : green.withValues(alpha: .45),
                    onTap: () {
                      c.change((g) => a['read'] = true);
                      if (a['kind'] == 'routine') {
                        openReminder(context, c, a['id'].toString());
                      }
                    },
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconMedallion(
                              a['kind'] == 'maintenance'
                                  ? Icons.build_rounded
                                  : Icons.star_rounded,
                              color: a['kind'] == 'maintenance' ? peach : gold,
                              iconColor: forestDeep,
                              size: 42),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(a['title'].toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                Text(a['message'].toString()),
                                const SizedBox(height: 5),
                                Text(a['date'].toString().split('T').first,
                                    style: const TextStyle(
                                        color: muted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700))
                              ])),
                          if (a['read'] != true)
                            const Tag('NEW', color: green, solid: true)
                        ]))
            ]);
          }));
}

class SettingsScreen extends StatelessWidget {
  final GameController c;
  const SettingsScreen(this.c, {super.key});
  Future<void> rename(BuildContext context, bool home) async {
    final val = await showNameDialog(context,
        title: home ? 'Rename home' : 'Change display name',
        initialName: home ? c.game.homeName : c.game.name);
    if (context.mounted && val != null && val.isNotEmpty) {
      await c.change((g) {
        if (home) {
          g.homeName = val;
        } else {
          g.name = val;
        }
      });
    }
  }

  Future<void> exit(BuildContext context, {bool delete = false}) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: Text(delete ? 'Delete local account?' : 'Sign out?'),
                content: Text(delete
                    ? 'All progress for this local profile will be permanently deleted.'
                    : 'Your game is saved on this device.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(delete ? 'Delete' : 'Sign out'))
                ]));
    if (ok != true) return;
    try {
      if (delete) {
        await c.deleteAccount();
      } else {
        await c.logout();
      }
      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (!context.mounted) return;
      toast(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final g = c.game;
            return ScreenBody([
              const PageTitle('Settings', 'Make HomeVerse yours',
                  icon: Icons.settings_rounded),
              GameCard(
                  child: Column(children: [
                ListTile(
                    leading: const IconMedallion(Icons.person_rounded,
                        color: lavenderCard, iconColor: purple, size: 40),
                    title: const Text('Display name',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(g.name),
                    trailing: const Icon(Icons.edit_rounded, color: forest),
                    onTap: () => rename(context, false)),
                const Divider(color: cardBorder),
                ListTile(
                    leading: const IconMedallion(Icons.home_rounded,
                        color: mintCard, iconColor: forest, size: 40),
                    title: const Text('Home name',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(g.homeName),
                    trailing: const Icon(Icons.edit_rounded, color: forest),
                    onTap: () => rename(context, true))
              ])),
              GameCard(
                  child: Column(children: [
                SwitchListTile(
                    secondary: const IconMedallion(Icons.volume_up_rounded,
                        color: sunCard, iconColor: forestDeep, size: 40),
                    title: const Text('Reward sounds',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    value: g.sound,
                    onChanged: (v) => c.change((g) => g.sound = v)),
                const Divider(height: 1, color: cardBorder),
                SwitchListTile(
                    secondary: const IconMedallion(Icons.vibration_rounded,
                        color: skyCard, iconColor: forest, size: 40),
                    title: const Text('Haptic feedback',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    value: g.haptics,
                    onChanged: (v) => c.change((g) => g.haptics = v)),
                const Divider(height: 1, color: cardBorder),
                SwitchListTile(
                    secondary: const IconMedallion(
                        Icons.notifications_active_rounded,
                        color: lavenderCard,
                        iconColor: purple,
                        size: 40),
                    title: const Text('Routine & maintenance reminders',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: const Text(
                        'Daily routines and service alerts 7 days before maintenance'),
                    value: g.notifications,
                    onChanged: (v) async {
                      if (v && !await c.reminders.permission()) {
                        if (!context.mounted) return;
                        toast(context,
                            'Notification permission unavailable or denied');
                        return;
                      }
                      await c.change((g) => g.notifications = v, sync: true);
                      if (v && context.mounted) {
                        toast(context, 'Reminders enabled');
                      }
                    })
              ])),
              GameCard(
                  child: ListTile(
                      leading: const IconMedallion(Icons.backup_rounded,
                          color: skyCard, iconColor: forest, size: 40),
                      title: const Text('Backup & transfer',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: const Text('Copy or restore local progress'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => openPage(context, BackupScreen(c)))),
              MenuTile(
                  title: 'Device synchronization',
                  subtitle: c.cloud == null
                      ? 'Optional private server connection'
                      : c.cloud!.status,
                  icon: Icons.sync_rounded,
                  badgeColor: lavenderCard,
                  onTap: () => openPage(context, CloudSyncScreen(c))),
              const GameCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    SectionTitle('About HomeVerse'),
                    Text('Version 1.0.0 • Offline-first home-care simulation.'),
                    SizedBox(height: 6),
                    Text(
                        'Progress is stored locally by default. Optional synchronization uses a server you choose. Photos and sign-in passwords remain on this device. Deleting a local account does not delete a server copy. No ads or payments are included.',
                        style: TextStyle(color: muted, fontSize: 12))
                  ])),
              GameButton('Sign out',
                  icon: Icons.logout_rounded, onPressed: () => exit(context)),
              TextButton.icon(
                  onPressed: () => exit(context, delete: true),
                  icon: const Icon(Icons.delete_forever, color: coral),
                  label: const Text('Delete local account and progress',
                      style: TextStyle(color: coral)))
            ]);
          }));
}
