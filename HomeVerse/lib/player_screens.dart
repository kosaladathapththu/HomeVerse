import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';
import 'services.dart';
import 'theme.dart';
import 'main.dart' show openPage;

class ProfileScreen extends StatelessWidget {
  final GameController c;
  const ProfileScreen(this.c, {super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final g = c.game;
        return ScreenBody([
          const PageTitle('My profile', 'Your HomeVerse journey',
              icon: Icons.person_rounded),
          GameCard(
              color: const Color(0xffe2f0d0),
              child: Column(children: [
                AvatarView(g, size: 135),
                const SizedBox(height: 10),
                Text(g.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Tag('Level ${g.level} • Home keeper', icon: Icons.star_rounded),
                const SizedBox(height: 12),
                Progress(g.levelXp / 100),
                const SizedBox(height: 5),
                Text('${g.levelXp}/100 XP to next level',
                    style: const TextStyle(
                        color: muted, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                GameButton('Customize avatar',
                    icon: Icons.palette_rounded,
                    color: gold,
                    onPressed: () => openPage(context, AvatarScreen(c)))
              ])),
          Stats([
            ('${g.xp}', 'Total XP', Icons.star_rounded, purple),
            ('${g.coins}', 'Coins', Icons.monetization_on_rounded, green),
            ('${g.gems}', 'Gems', Icons.diamond_rounded, purple)
          ]),
          GameCard(
              onTap: () => openPage(context, AchievementsScreen(c)),
              child: Row(children: [
                const CircleAvatar(
                    backgroundColor: gold,
                    child: Icon(Icons.emoji_events_rounded, color: forest)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Achievements',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                          '${g.claimed.length}/${goals.length} rewards claimed',
                          style: const TextStyle(color: muted))
                    ])),
                const Icon(Icons.chevron_right)
              ])),
          for (final (title, sub, icon, page) in [
            (
              'Furniture shop',
              'Spend coins on new decor',
              Icons.storefront_rounded,
              FurnitureShop(c)
            ),
            (
              'Energy tracker',
              'Log and review your energy usage',
              Icons.bolt_rounded,
              EnergyScreen(c)
            ),
            (
              'Notifications',
              'Your mission and maintenance updates',
              Icons.notifications_rounded,
              NotificationsScreen(c)
            ),
            (
              'Settings',
              'Manage home and preferences',
              Icons.settings_rounded,
              SettingsScreen(c)
            )
          ])
            GameCard(
                onTap: () => openPage(context, page),
                child: Row(children: [
                  CircleAvatar(
                      backgroundColor: const Color(0xffdff0d3),
                      child: Icon(icon, color: forest)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(title,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(sub,
                            style: const TextStyle(color: muted, fontSize: 12))
                      ])),
                  const Icon(Icons.chevron_right)
                ]))
        ]);
      });
}

class AvatarView extends StatelessWidget {
  final GameState g;
  final double size;
  const AvatarView(this.g, {this.size = 120, super.key});
  @override
  Widget build(BuildContext context) {
    final hair = switch (g.avatarHair) {
      'Curly' => const Color(0xff43302b),
      'Short' => const Color(0xff292d32),
      'Golden' => const Color(0xffd59741),
      _ => const Color(0xff624031)
    };
    final tone = switch (g.avatarTone) {
      'Fair' => const Color(0xffffddc3),
      'Deep' => const Color(0xff926047),
      _ => const Color(0xffd9a47b)
    };
    final shirt = switch (g.avatarOutfit) {
      'Green' => green,
      'Purple' => purple,
      'Gold' => gold,
      _ => const Color(0xff58a8d8)
    };
    return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [sky, Color(0xffb9e9bd)]),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(color: forest.withValues(alpha: .18), blurRadius: 8)
            ]),
        child: CustomPaint(
            painter: AvatarPainter(
                hair: hair, tone: tone, shirt: shirt, style: g.avatarHair)));
  }
}

class AvatarPainter extends CustomPainter {
  final Color hair, tone, shirt;
  final String style;
  AvatarPainter(
      {required this.hair,
      required this.tone,
      required this.shirt,
      required this.style});
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    Paint p(Color c) => Paint()..color = c;
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * .5, h * .94), width: w * .78, height: h * .50),
        p(shirt));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(w * .5, h * .69),
                width: w * .20,
                height: h * .22),
            Radius.circular(w * .05)),
        p(tone));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * .5, h * .44), width: w * .56, height: h * .63),
        p(hair));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * .5, h * .49), width: w * .46, height: h * .49),
        p(tone));
    for (final x in [.27, .73]) {
      canvas.drawCircle(Offset(w * x, h * .5), w * .055, p(tone));
    }
    if (style == 'Curly') {
      for (int i = 0; i < 7; i++) {
        final a = math.pi + i * math.pi / 6;
        canvas.drawCircle(
            Offset(w * .5 + math.cos(a) * w * .23,
                h * .35 + math.sin(a) * h * .19),
            w * .08,
            p(hair));
      }
    } else {
      final path = Path()
        ..moveTo(w * .26, h * .38)
        ..quadraticBezierTo(w * .24, h * .10, w * .5, h * .13)
        ..quadraticBezierTo(w * .77, h * .13, w * .74, h * .39)
        ..quadraticBezierTo(w * .49, h * .38, w * .41, h * .25)
        ..quadraticBezierTo(w * .37, h * .35, w * .26, h * .38);
      canvas.drawPath(path, p(hair));
    }
    for (final x in [.41, .59]) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(w * x, h * .49),
              width: w * .041,
              height: h * .063),
          p(const Color(0xff29322e)));
      canvas.drawCircle(
          Offset(w * x - .006 * w, h * .48), w * .007, p(Colors.white));
    }
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * .35, h * .55), width: w * .08, height: h * .035),
        p(const Color(0xffdb8679).withValues(alpha: .6)));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * .65, h * .55), width: w * .08, height: h * .035),
        p(const Color(0xffdb8679).withValues(alpha: .6)));
    canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * .5, h * .57), width: w * .15, height: h * .1),
        0,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xff754838)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * .018);
  }

  @override
  bool shouldRepaint(AvatarPainter old) =>
      old.hair != hair ||
      old.tone != tone ||
      old.shirt != shirt ||
      old.style != style;
}

class AvatarScreen extends StatelessWidget {
  final GameController c;
  const AvatarScreen(this.c, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final g = c.game;
            Widget choices(String label, List<String> vals, String selected,
                    void Function(GameState, String) change) =>
                GameCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      SectionTitle(label),
                      Wrap(spacing: 9, runSpacing: 5, children: [
                        for (final v in vals)
                          ChoiceChip(
                              label: Text(v),
                              selected: selected == v,
                              onSelected: (_) => c.change((g) => change(g, v)))
                      ])
                    ]));
            return ScreenBody([
              const PageTitle('Customize avatar', 'Create your cozy character',
                  icon: Icons.palette_rounded),
              GameCard(
                  color: const Color(0xffdcefc6),
                  child: Center(child: AvatarView(g, size: 190))),
              choices('Hairstyle', ['Classic', 'Curly', 'Short', 'Golden'],
                  g.avatarHair, (g, v) => g.avatarHair = v),
              choices('Skin tone', ['Fair', 'Warm', 'Deep'], g.avatarTone,
                  (g, v) => g.avatarTone = v),
              choices('Outfit', ['Blue', 'Green', 'Purple', 'Gold'],
                  g.avatarOutfit, (g, v) => g.avatarOutfit = v),
              GameButton('Done',
                  icon: Icons.check_rounded,
                  color: gold,
                  onPressed: () => Navigator.pop(context))
            ]);
          }));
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
                  color: const Color(0xffffe8bd),
                  child: Column(children: [
                    const Icon(Icons.emoji_events_rounded,
                        color: Color(0xffdb971c), size: 58),
                    Text('${g.claimed.length} / ${goals.length} claimed',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 10),
                    Progress(g.claimed.length / goals.length, color: gold)
                  ])),
              for (int i = 0; i < goals.length; i++)
                Builder(builder: (context) {
                  final b = goals[i],
                      progress = g.badgeProgress(b.id),
                      claimed = g.claimed.contains(b.id),
                      ready = progress >= b.target;
                  return GameCard(
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                                color: ready ? gold : const Color(0xffe3e5df),
                                shape: BoxShape.circle),
                            child: Icon(icons[i],
                                size: 29, color: ready ? forest : muted)),
                        const SizedBox(width: 13),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(b.name,
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              Text(b.description,
                                  style: const TextStyle(
                                      color: muted, fontSize: 12)),
                              const SizedBox(height: 8),
                              Progress(progress / b.target, color: purple),
                              const SizedBox(height: 5),
                              Text(
                                  '${math.min(progress, b.target)}/${b.target} • +${b.coins} coins +1 gem',
                                  style: const TextStyle(
                                      color: muted, fontSize: 12)),
                              const SizedBox(height: 8),
                              GameButton(
                                  claimed
                                      ? 'Claimed'
                                      : ready
                                          ? 'Claim reward'
                                          : 'Locked',
                                  color: gold,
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
                const Art('shop', height: 170, width: double.infinity),
                Positioned(
                    right: 8,
                    top: 8,
                    child: Tag('${g.coins} coins',
                        icon: Icons.stars_rounded, color: forest))
              ]),
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final s in [
                      'All',
                      'Furniture',
                      'Decor',
                      'Lighting',
                      'Plants'
                    ])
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
                          child: Column(children: [
                            Expanded(
                                child: Art(item.art,
                                    width: double.infinity,
                                    fit: BoxFit.contain)),
                            Text(item.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            Text('Owned: ${g.owned[item.id] ?? 0}',
                                style: const TextStyle(
                                    fontSize: 12, color: muted)),
                            const SizedBox(height: 5),
                            GameButton(
                                g.level < item.level
                                    ? 'Level ${item.level}'
                                    : '${item.price} coins',
                                icon: g.level < item.level
                                    ? Icons.lock_rounded
                                    : Icons.stars_rounded,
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
                                                    content: Text(
                                                        'Spend ${item.price} coins? You can place this item in the room builder.'),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                  ctx, false),
                                                          child: const Text(
                                                              'Cancel')),
                                                      FilledButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                  ctx, true),
                                                          child:
                                                              const Text('Buy'))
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
                                      })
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
    final amount = TextEditingController(
            text: old == null ? '' : asDouble(old['kwh']).toString()),
        tariff = TextEditingController(
            text: old == null ? '0' : asDouble(old['tariff']).toString());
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
                                              if (d != null) {
                                                setState(
                                                    () => date = dayKey(d));
                                              }
                                            }),
                                  TextFormField(
                                      controller: amount,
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
                                      controller: tariff,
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
                                double.parse(amount.text),
                                double.tryParse(tariff.text) ?? 0.0
                              ));
                            }
                          },
                          child: const Text('Save'))
                    ])));
    amount.dispose();
    tariff.dispose();
    if (result != null) {
      try {
        await c.change((g) => g.recordEnergy(result.$1, result.$2, result.$3));
        if (!context.mounted) return;
        toast(context, 'Reading saved. Claim the daily mission from Missions.');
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
                    color: a['read'] == true
                        ? Colors.white
                        : const Color(0xffe2f3d5),
                    onTap: () => c.change((g) => a['read'] = true),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                              backgroundColor:
                                  a['kind'] == 'maintenance' ? peach : gold,
                              child: Icon(
                                  a['kind'] == 'maintenance'
                                      ? Icons.build_rounded
                                      : Icons.star_rounded,
                                  color: forest)),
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
                                        color: muted, fontSize: 11))
                              ])),
                          if (a['read'] != true)
                            const Icon(Icons.circle, size: 10, color: green)
                        ]))
            ]);
          }));
}

class SettingsScreen extends StatelessWidget {
  final GameController c;
  const SettingsScreen(this.c, {super.key});
  Future<void> rename(BuildContext context, bool home) async {
    final ctrl =
        TextEditingController(text: home ? c.game.homeName : c.game.name);
    final val = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: Text(home ? 'Rename home' : 'Change display name'),
                content: TextField(
                    controller: ctrl,
                    maxLength: 40,
                    decoration: const InputDecoration(labelText: 'Name')),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                      child: const Text('Save'))
                ]));
    ctrl.dispose();
    if (val != null && val.isNotEmpty) {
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
                    leading: const Icon(Icons.person_rounded, color: forest),
                    title: const Text('Display name'),
                    subtitle: Text(g.name),
                    trailing: const Icon(Icons.edit),
                    onTap: () => rename(context, false)),
                const Divider(),
                ListTile(
                    leading: const Icon(Icons.home_rounded, color: forest),
                    title: const Text('Home name'),
                    subtitle: Text(g.homeName),
                    trailing: const Icon(Icons.edit),
                    onTap: () => rename(context, true))
              ])),
              GameCard(
                  child: Column(children: [
                SwitchListTile(
                    secondary:
                        const Icon(Icons.volume_up_rounded, color: forest),
                    title: const Text('Reward sounds'),
                    value: g.sound,
                    onChanged: (v) => c.change((g) => g.sound = v)),
                SwitchListTile(
                    secondary:
                        const Icon(Icons.vibration_rounded, color: forest),
                    title: const Text('Haptic feedback'),
                    value: g.haptics,
                    onChanged: (v) => c.change((g) => g.haptics = v)),
                SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_rounded,
                        color: forest),
                    title: const Text('Maintenance reminders'),
                    subtitle: const Text(
                        '7 days before next service; notification permission required'),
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
                        toast(context, 'Maintenance reminders enabled');
                      }
                    })
              ])),
              const GameCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    SectionTitle('About HomeVerse'),
                    Text('Version 1.0.0 • Offline-first home-care simulation.'),
                    SizedBox(height: 6),
                    Text(
                        'Your rooms, appliance photos and game progress are saved locally. No cloud account, ads or payments are included.',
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
