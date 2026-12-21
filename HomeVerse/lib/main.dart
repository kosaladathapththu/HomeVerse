import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'world.dart';
import 'habit_screens.dart';
import 'package:flutter/services.dart';
import 'storage.dart';
import 'services.dart';
import 'theme.dart';
import 'home_screens.dart';
import 'appliance_screens.dart';
import 'player_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final reminders = ReminderService();
  await reminders.init();
  final controller = GameController(LocalStore(), reminders);
  runApp(HomeVerseApp(controller: controller));
  await controller.init();
}

class HomeVerseApp extends StatelessWidget {
  final GameController controller;
  const HomeVerseApp({super.key, required this.controller});
  @override
  Widget build(BuildContext context) => MaterialApp(
      title: 'HomeVerse',
      debugShowCheckedModeBanner: false,
      theme: homeTheme(),
      builder: (context, child) {
        if (!kIsWeb) return child!;
        return LayoutBuilder(builder: (context, b) {
          final w = math.min(b.maxWidth, 480.0);
          return ColoredBox(
              color: const Color(0xff173e34),
              child: Center(
                  child: SizedBox(
                      width: w,
                      height: b.maxHeight,
                      child: MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(size: Size(w, b.maxHeight)),
                          child: child!))));
        });
      },
      home: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            if (controller.loading) {
              return const Scaffold(
                  body: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                Logo(size: 40),
                SizedBox(height: 20),
                CircularProgressIndicator()
              ])));
            }
            if (controller.error != null && controller.accountId == null) {
              return Scaffold(
                  body: SafeArea(
                      child: Center(
                          child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: EmptyState(
                                  'Unable to start', controller.error!,
                                  icon: Icons.error_outline,
                                  action:
                                      GameButton('Retry', onPressed: () async {
                                    controller.error = null;
                                    await controller.init();
                                  }))))));
            }
            if (controller.accountId == null) return WelcomeScreen(controller);
            if (controller.game.homeName.isEmpty) {
              return SetupScreen(controller);
            }
            return GameShell(
                key: ValueKey(controller.accountId), controller: controller);
          }));
}

class WelcomeScreen extends StatelessWidget {
  final GameController c;
  const WelcomeScreen(this.c, {super.key});
  Future<void> guest(BuildContext context) async {
    try {
      await c.open(await c.store.guest());
    } catch (e) {
      if (!context.mounted) return;
      toast(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [sky, Color(0xffd9efb8), cream])),
          child: SafeArea(
              child: LayoutBuilder(
                  builder: (context, bounds) => SingleChildScrollView(
                      padding: const EdgeInsets.all(22),
                      child: ConstrainedBox(
                          constraints:
                              BoxConstraints(minHeight: bounds.maxHeight - 44),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Logo(size: 43),
                                const SizedBox(height: 7),
                                const Text('Your home. Your little world.',
                                    style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: forest)),
                                const SizedBox(height: 22),
                                const Art('welcome',
                                    height: 360,
                                    width: double.infinity,
                                    radius: 30),
                                const SizedBox(height: 18),
                                Text('Make real life a little more magical.',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                    textAlign: TextAlign.center),
                                const SizedBox(height: 6),
                                const Text(
                                    'Care for your home, earn rewards and build your dream space.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: muted)),
                                const SizedBox(height: 22),
                                GameButton('Start your journey',
                                    icon: Icons.play_arrow_rounded,
                                    color: gold,
                                    onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => AuthScreen(c,
                                                register: true)))),
                                const SizedBox(height: 10),
                                GameButton('Continue playing',
                                    icon: Icons.login_rounded,
                                    onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => AuthScreen(c)))),
                                TextButton(
                                    onPressed: () => guest(context),
                                    child: const Text('Play offline as a guest',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: forest))),
                                const Text(
                                    'Local-first • No internet needed for gameplay',
                                    style:
                                        TextStyle(color: muted, fontSize: 12))
                              ])))))));
}

class AuthScreen extends StatefulWidget {
  final GameController c;
  final bool register;
  const AuthScreen(this.c, {this.register = false, super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _key = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  late bool register = widget.register;
  bool busy = false, hide = true;
  String? error;
  @override
  void dispose() {
    for (final x in [name, email, password, confirm]) {
      x.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !_key.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final id = register
          ? await widget.c.store.register(name.text, email.text, password.text)
          : await widget.c.store.login(email.text, password.text);
      await widget.c.open(id);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) setState(() => error = errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(backgroundColor: cream, title: const Logo(size: 25)),
      body: ScreenBody([
        const Art('login', height: 155, width: double.infinity),
        PageTitle(
            register ? 'Create account' : 'Welcome back!',
            register
                ? 'Start your HomeVerse journey'
                : 'Continue your home journey',
            icon: Icons.person_rounded),
        GameCard(
            child: Form(
                key: _key,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text('Log in')),
                            ButtonSegment(value: true, label: Text('Register'))
                          ],
                          selected: {
                            register
                          },
                          onSelectionChanged: busy
                              ? null
                              : (v) => setState(() {
                                    register = v.first;
                                    error = null;
                                  })),
                      const SizedBox(height: 18),
                      if (register) ...[
                        TextFormField(
                            controller: name,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                                labelText: 'Display name',
                                prefixIcon: Icon(Icons.person)),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Enter your name'
                                : null),
                        const SizedBox(height: 12)
                      ],
                      TextFormField(
                          controller: email,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          decoration: const InputDecoration(
                              labelText: 'Email address',
                              prefixIcon: Icon(Icons.mail_outline)),
                          validator: (v) => v == null || !v.contains('@')
                              ? 'Enter a valid email'
                              : null),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: password,
                          obscureText: hide,
                          decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                  onPressed: () => setState(() => hide = !hide),
                                  icon: Icon(hide
                                      ? Icons.visibility
                                      : Icons.visibility_off))),
                          validator: (v) => v == null || v.length < 8
                              ? 'At least 8 characters'
                              : null),
                      if (register) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                            controller: confirm,
                            obscureText: hide,
                            decoration: const InputDecoration(
                                labelText: 'Confirm password'),
                            validator: (v) => v != password.text
                                ? 'Passwords do not match'
                                : null)
                      ],
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        Text(error!,
                            style: const TextStyle(
                                color: coral, fontWeight: FontWeight.w700))
                      ],
                      const SizedBox(height: 16),
                      GameButton(
                          busy
                              ? 'Please wait…'
                              : register
                                  ? 'Create account'
                                  : 'Log in',
                          icon: Icons.arrow_forward,
                          color: gold,
                          onPressed: busy ? null : submit),
                      const SizedBox(height: 12),
                      const Text(
                          'Accounts are stored on this device only. There is no online sign-in or password recovery in this version.',
                          style: TextStyle(color: muted, fontSize: 12),
                          textAlign: TextAlign.center)
                    ])))
      ]));
}

class SetupScreen extends StatefulWidget {
  final GameController c;
  const SetupScreen(this.c, {super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final name = TextEditingController(text: 'My cozy home');
  String type = 'House';
  final selected = <String>{'Bedroom', 'Living room', 'Kitchen', 'Bathroom'};
  int step = 0;
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> create() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.c.change(
          (g) => g.createHome(name.text.trim(), type, selected.toList()),
          reward: true);
    } catch (e) {
      if (!mounted) return;
      toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25), actions: [
        TextButton(
            onPressed: busy ? null : () => widget.c.logout(),
            child: const Text('Sign out'))
      ]),
      body: ScreenBody([
        PageTitle(
            step == 0 ? 'Let’s build your home!' : 'Choose your rooms',
            step == 0
                ? 'Step 1 of 2 • Personalize your home'
                : 'Step 2 of 2 • Match your real home',
            icon: Icons.cottage),
        Progress((step + 1) / 2),
        if (step == 0) ...[
          const Art('house',
              height: 235, width: double.infinity, fit: BoxFit.contain),
          GameCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('House name',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                const SizedBox(height: 8),
                TextField(
                    controller: name,
                    maxLength: 40,
                    decoration:
                        const InputDecoration(hintText: 'My cozy home')),
                const SizedBox(height: 8),
                const Text('Home type',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final t in ['House', 'Apartment', 'Villa', 'Tiny home'])
                    ChoiceChip(
                        label: Text(t),
                        selected: type == t,
                        onSelected: (_) => setState(() => type = t))
                ])
              ])),
          GameButton('Continue to rooms',
              icon: Icons.arrow_forward, color: gold, onPressed: () {
            if (name.text.trim().isEmpty) {
              toast(context, 'Give your home a name');
              return;
            }
            setState(() => step = 1);
          })
        ] else ...[
          VisualRoomPicker(
              selected,
              (r) => setState(() =>
                  selected.contains(r) ? selected.remove(r) : selected.add(r))),
          GameButton('Create my home',
              icon: Icons.check_circle,
              color: gold,
              onPressed: busy || selected.isEmpty ? null : create),
          TextButton(
              onPressed: busy ? null : () => setState(() => step = 0),
              child: const Text('Back'))
        ],
        const GameCard(
            color: Color(0xffe0f4d5),
            child: Text(
                'Starter gift: 250 coins, furniture for every room. You can earn more by completing real-world missions.',
                style: TextStyle(color: forest, fontWeight: FontWeight.w700)))
      ]));
}

class GameShell extends StatefulWidget {
  final GameController controller;
  const GameShell({super.key, required this.controller});
  @override
  State<GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<GameShell> with WidgetsBindingObserver {
  int index = 0;
  GameController get c => widget.controller;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      c.game.refreshAlerts();
      c.persist().catchError((Object e) {
        debugPrint('$e');
      });
      setState(() {});
    }
  }

  void tab(int i) => setState(() => index = i);
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final g = c.game;
        return Scaffold(
            backgroundColor: cream,
            appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: cream,
                titleSpacing: 12,
                title: const Logo(size: 23),
                actions: [
                  Container(
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                          color: gold, borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        const Icon(Icons.stars_rounded,
                            color: forest, size: 18),
                        const SizedBox(width: 3),
                        Text('${g.coins}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, color: forest))
                      ])),
                  Container(
                      margin: const EdgeInsets.only(right: 2),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 6),
                      decoration: BoxDecoration(
                          color: const Color(0xffe5cffc),
                          borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        const Icon(Icons.diamond_rounded,
                            color: purple, size: 17),
                        const SizedBox(width: 3),
                        Text('${g.gems}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, color: purple))
                      ])),
                  IconButton(
                      tooltip: 'Notifications',
                      onPressed: () =>
                          openPage(context, NotificationsScreen(c)),
                      icon: Badge(
                          isLabelVisible: g.unread > 0,
                          label: Text('${g.unread}'),
                          child: const Icon(Icons.notifications_rounded,
                              color: forest)))
                ]),
            body: IndexedStack(index: index, children: [
              HomeScreen(c, onTab: tab),
              HabitDashboard(c),
              BuilderScreen(c),
              InventoryScreen(c),
              ProfileScreen(c)
            ]),
            bottomNavigationBar: SafeArea(
                top: false,
                child: Container(
                    margin: const EdgeInsets.fromLTRB(9, 3, 9, 7),
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [green, forest]),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                              color: forest.withValues(alpha: .25),
                              blurRadius: 12,
                              offset: const Offset(0, 3))
                        ]),
                    child: Row(children: [
                      for (final (i, icon, label) in [
                        (0, Icons.home_rounded, 'Home'),
                        (1, Icons.task_alt_rounded, 'Missions'),
                        (2, Icons.construction_rounded, 'Build'),
                        (3, Icons.inventory_2_rounded, 'Inventory'),
                        (4, Icons.person_rounded, 'Profile')
                      ])
                        Expanded(
                            child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () => tab(i),
                                    child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        decoration: BoxDecoration(
                                            color: index == i
                                                ? gold
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(18)),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(icon,
                                                  color: index == i
                                                      ? forest
                                                      : Colors.white,
                                                  size: 25),
                                              const SizedBox(height: 3),
                                              FittedBox(
                                                  child: Text(label,
                                                      style: TextStyle(
                                                          color: index == i
                                                              ? forest
                                                              : Colors.white,
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w800)))
                                            ])))))
                    ]))));
      });
}

void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
