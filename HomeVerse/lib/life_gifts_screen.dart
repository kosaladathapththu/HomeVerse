import 'package:flutter/material.dart';
import 'game.dart';
import 'home_screens.dart' show BuilderScreen;
import 'life_gifts.dart';
import 'services.dart';
import 'theme.dart';

class LifeGiftPreview extends StatelessWidget {
  final GameController c;
  const LifeGiftPreview(this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    final g = c.game;
    final progress = LifeGiftProgress.read(g, DateTime.now());
    final ready = lifeGifts.where((gift) =>
        !gift.claimed(g) && progress.count(gift) >= gift.target).length;
    final done = lifeGifts.where((gift) => gift.claimed(g)).length;
    return GameCard(
      color: lavenderCard,
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => LifeGiftsScreen(c))),
      child: Row(children: [
        const Art('play_chest_done', ext: 'png', width: 52, height: 52,
            fit: BoxFit.contain, radius: 10),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Life rewards', style: TextStyle(
                fontWeight: FontWeight.w900, color: forest, fontSize: 16)),
            Text(ready > 0 ? '$ready gifts ready to collect!'
                : '$done/${lifeGifts.length} gifts collected',
                style: const TextStyle(color: muted, fontSize: 12)),
          ])),
        const Icon(Icons.chevron_right_rounded, color: forest),
      ]),
    );
  }
}

class LifeGiftsScreen extends StatefulWidget {
  final GameController c;
  const LifeGiftsScreen(this.c, {super.key});
  @override
  State<LifeGiftsScreen> createState() => _LifeGiftsScreenState();
}

class _LifeGiftsScreenState extends State<LifeGiftsScreen> {
  bool saving = false;
  String filter = 'All';

  Future<void> claim(LifeGift gift) async {
    if (saving) return;
    setState(() => saving = true);
    try {
      var earned = false;
      await widget.c.change((g) {
        earned = claimLifeGift(g, gift.id, DateTime.now());
      });
      if (!mounted) return;
      if (earned) {
        toast(context, '${itemById(gift.furnitureId).name} added to your furniture!');
      } else {
        toast(context, 'Gift already collected or not yet ready.');
      }
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void decorate(LifeGift gift) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Decorate with your gift')),
        body: BuilderScreen(widget.c, initialItem: gift.furnitureId),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.c,
    builder: (context, _) {
      final g = widget.c.game;
      final progress = LifeGiftProgress.read(g, DateTime.now());
      final claimed = lifeGifts.where((gift) => gift.claimed(g)).length;
      final visible = lifeGifts.where((gift) {
        final collected = gift.claimed(g);
        return switch (filter) {
          'Ready' => !collected && progress.count(gift) >= gift.target,
          'Collected' => collected,
          _ => true,
        };
      }).toList();
      return Scaffold(
        appBar: AppBar(title: const Text('Life rewards')),
        body: SafeArea(child: ScreenBody([
          GameCard(
            gradient: const LinearGradient(
                colors: [Color(0xffffedba), Color(0xffd9f3d7)]),
            child: Column(children: [
              Row(children: [
                const Art('play_chest_done', ext: 'png', width: 76, height: 76,
                    fit: BoxFit.contain),
                const SizedBox(width: 12),
                Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Build a life you love', style: TextStyle(
                      color: forest, fontWeight: FontWeight.w900, fontSize: 20)),
                  Text('$claimed of ${lifeGifts.length} gifts collected',
                      style: const TextStyle(color: muted)),
                  const Text('Real activities earn virtual furniture.',
                      style: TextStyle(color: forest, fontSize: 12)),
                ])),
              ]),
              const SizedBox(height: 10),
              Progress(claimed / lifeGifts.length, color: green),
            ])),
          Stats([
            ('${progress.home}', 'Home tasks', Icons.home_rounded, green),
            ('${progress.calendar}', 'Personal plans', Icons.event_rounded, purple),
            ('${progress.days}', 'Active days', Icons.calendar_month_rounded, goldDeep),
          ]),
          Wrap(spacing: 8, children: [
            for (final option in ['All', 'Ready', 'Collected'])
              ChoiceChip(label: Text(option), selected: filter == option,
                  onSelected: (_) => setState(() => filter = option)),
          ]),
          if (visible.isEmpty)
            const GameCard(child: Text('No gifts in this view yet. Your progress is safe.')),
          for (final gift in visible)
            giftCard(g, gift, progress.count(gift)),
          const Text(
            'These are lifetime milestones, not daily streaks. Rest days are fine. '
            'Previously confirmed personal activities remain in reward history even '
            'if their calendar entries are later changed or deleted.',
            style: TextStyle(color: muted, fontSize: 12)),
        ])),
      );
    });

  Widget giftCard(GameState g, LifeGift gift, int count) {
    final collected = gift.claimed(g);
    final ready = count >= gift.target && !collected;
    final item = itemById(gift.furnitureId);
    final available = g.available(item.id);
    final canDecorate = collected && available > 0 && g.rooms.isNotEmpty;
    return GameCard(
      color: collected ? mintCard : ready ? sunCard : Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 78, height: 78,
            decoration: BoxDecoration(color: cream,
                borderRadius: BorderRadius.circular(16)),
            child: Padding(padding: const EdgeInsets.all(5),
                child: Image.asset('assets/art/${item.art}.png',
                    fit: BoxFit.contain, cacheWidth: 180))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(gift.title, style: const TextStyle(
                  color: forest, fontWeight: FontWeight.w900, fontSize: 16)),
              Text(gift.requirement, style: const TextStyle(color: muted, fontSize: 12)),
              const SizedBox(height: 5),
              Text('Gift: ${item.name}', style: const TextStyle(
                  color: forest, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Tag(collected ? 'Collected' : ready ? 'Ready to collect' :
                  '${count.clamp(0, gift.target)}/${gift.target}',
                  color: collected ? green : ready ? gold : purple),
            ])),
        ]),
        const SizedBox(height: 9),
        Progress(count / gift.target, height: 10, color: collected ? green : purple),
        if (ready || canDecorate) ...[
          const SizedBox(height: 10),
          SizedBox(height: 52, child: GameButton(
            ready ? 'Collect gift' : 'Decorate with gift',
            color: ready ? gold : green, compact: true,
            icon: ready ? Icons.redeem_rounded : Icons.chair_rounded,
            onPressed: saving ? null : ready ? () => claim(gift) : () => decorate(gift))),
        ] else if (collected)
          Padding(padding: const EdgeInsets.only(top: 8),
            child: Text(available == 0 ? 'Already in use in your home.'
                : 'Create a room to place your gift.',
                style: const TextStyle(color: muted, fontSize: 12))),
      ]),
    );
  }
}
