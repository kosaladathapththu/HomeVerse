import 'package:flutter/material.dart';
import 'album_games.dart';
import 'game.dart';
import 'home_screens.dart' show BuilderScreen;
import 'services.dart';
import 'theme.dart';

const _rooms = [
  'garden',
  'study',
  'garden',
  'bedroom',
  'kitchen',
  'bathroom',
  'living',
  'bedroom',
  'kitchen',
  'living',
  'garden',
  'study'
];
const _tints = [
  Color(0xff134c45),
  Color(0xff52334f),
  Color(0xff213565),
  Color(0xff653627)
];

class AlbumScene extends StatelessWidget {
  final int index;
  final String title, detail, object;
  final VoidCallback? onTap;
  final bool large;
  const AlbumScene(this.index, this.title, this.detail, this.object,
      {this.onTap, this.large = false, super.key});
  @override
  Widget build(BuildContext context) {
    final color = _tints[index % 4];
    return Semantics(
        button: onTap != null,
        child: Material(
            color: color,
            borderRadius: BorderRadius.circular(21),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: onTap,
                child: SizedBox(
                    height: large ? 134 : 152,
                    child: Stack(fit: StackFit.expand, children: [
                      Image.asset(
                          'assets/art/room_${_rooms[index % _rooms.length]}.png',
                          cacheWidth: 580,
                          fit: BoxFit.cover,
                          alignment: Alignment.center),
                      DecoratedBox(
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    color.withValues(alpha: .12),
                                    color.withValues(alpha: .15),
                                    color
                                  ],
                                  stops: const [
                                    0,
                                    .35,
                                    .88
                                  ]),
                              borderRadius: BorderRadius.circular(21),
                              border: Border.all(
                                  color: gold.withValues(alpha: .65),
                                  width: 1.5))),
                      Positioned(
                          top: 9,
                          left: 10,
                          child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(15)),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.card_giftcard,
                                        size: 15, color: gold),
                                    const SizedBox(width: 5),
                                    Text(detail,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800))
                                  ]))),
                      Positioned(
                          right: 8,
                          top: large ? 6 : 28,
                          child: Container(
                              width: large ? 104 : 82,
                              height: large ? 104 : 82,
                              decoration: const BoxDecoration(
                                  gradient: RadialGradient(colors: [
                                Color(0xfffff4bc),
                                Colors.transparent
                              ])),
                              child: Image.asset('assets/art/$object.png',
                                  cacheWidth: 220))),
                      Positioned(
                          left: 12,
                          right: 10,
                          bottom: 12,
                          child: Row(children: [
                            Expanded(
                                child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(title,
                                            style: TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: large ? 21 : 16,
                                                color: Colors.white,
                                                shadows: const [
                                                  Shadow(
                                                      color: Colors.black54,
                                                      blurRadius: 5)
                                                ]))))),
                            if (onTap != null)
                              const Icon(Icons.chevron_right,
                                  color: gold, size: 18)
                          ]))
                    ])))));
  }
}

class AlbumShelf extends StatefulWidget {
  final GameState game;
  final ValueChanged<int> select;
  const AlbumShelf(this.game, this.select, {super.key});
  @override
  State<AlbumShelf> createState() => _AlbumShelfState();
}

class _AlbumShelfState extends State<AlbumShelf> {
  int page = 0;
  @override
  Widget build(BuildContext context) => Column(children: [
        SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0, label: Text('1 – 4')),
              ButtonSegment(value: 1, label: Text('5 – 8')),
              ButtonSegment(value: 2, label: Text('9 – 12'))
            ],
            selected: {page},
            onSelectionChanged: (v) => setState(() => page = v.first)),
        const SizedBox(height: 10),
        AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: GridView.count(
                key: ValueKey(page),
                shrinkWrap: true,
                primary: false,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisExtent: 146,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  for (int i = page * 4; i < page * 4 + 4; i++)
                    AlbumScene(
                        i,
                        books[i].$1,
                        '${List.generate(5, (j) => i * 5 + j).where((k) => cleared(widget.game, k)).length}/5',
                        prize(i * 5 + 4),
                        onTap: () => widget.select(i))
                ]))
      ]);
}

/// Rewards are committed before opening the chest, so closing it cannot lose a win.
Future<void> showPrize(BuildContext context, GameController c,
    {required String title,
    required String image,
    String? furniture,
    String? bonus,
    VoidCallback? send}) async {
  bool opened = false;
  final action = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, refresh) => Dialog(
              backgroundColor: const Color(0xff203359),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                  side: const BorderSide(color: gold, width: 2)),
              child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.auto_awesome, color: gold, size: 30),
                    Text(opened ? title : 'Puzzle solved!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 24)),
                    GestureDetector(
                        onTap: () => refresh(() => opened = true),
                        child: Container(
                            height: 184,
                            decoration: const BoxDecoration(
                                gradient: RadialGradient(colors: [
                              Color(0xffffdb88),
                              Color(0x00ffcb67)
                            ])),
                            child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 450),
                                transitionBuilder: (child, a) =>
                                    ScaleTransition(
                                        scale: CurvedAnimation(
                                            parent: a,
                                            curve: Curves.easeOutBack),
                                        child: child),
                                child: Image.asset(
                                    'assets/art/${opened ? image : "play_chest"}.png',
                                    key: ValueKey(opened),
                                    cacheWidth: 360,
                                    height: 164)))),
                    if (!opened)
                      GameButton('Open gift',
                          icon: Icons.redeem,
                          color: gold,
                          onPressed: () => refresh(() => opened = true))
                    else ...[
                      Text(
                          furniture == null
                              ? 'Unlocked in your home'
                              : 'Added to your furniture',
                          style: const TextStyle(color: Colors.white)),
                      if (bonus != null)
                        Text(bonus,
                            style: const TextStyle(
                                color: gold, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      if (furniture != null)
                        GameButton('Place in my home',
                            color: gold,
                            onPressed: () => Navigator.pop(ctx, 'place')),
                      if (send != null)
                        TextButton.icon(
                            onPressed: () => Navigator.pop(ctx, 'send'),
                            icon: const Icon(Icons.redeem, color: gold),
                            label: const Text('Gift a copy',
                                style: TextStyle(color: gold))),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Done',
                              style: TextStyle(color: Colors.white)))
                    ]
                  ])))));
  if (!context.mounted) return;
  if (action == 'send') send?.call();
  if (action == 'place') {
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => Scaffold(
                appBar: AppBar(title: Text(title)),
                body: BuilderScreen(c, initialItem: furniture))));
  }
}
