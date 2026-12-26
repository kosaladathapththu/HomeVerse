import 'day_sky.dart';
import 'reminder_actions.dart';
import 'performance.dart';
import 'calendar_screen.dart';
import 'appliance_screens.dart' show ApplianceDetail;
import 'play.dart';
import 'game.dart';
import 'habits.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'habit_screens.dart';
import 'home_screens.dart';
import 'player_screens.dart';
import 'services.dart';
import 'storage.dart';
import 'theme.dart';
import 'world.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final reminders = ReminderService();
  final controller = GameController(LocalStore(), reminders);
  runApp(HomeVerseApp(controller: controller));
  // Paint the loading page before initializing notification time zones and
  // plugins. Launch notification data is still available before game entry.
  await WidgetsBinding.instance.endOfFrame;
  await reminders.init();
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
          return DecoratedBox(
              decoration: const BoxDecoration(
                  gradient: RadialGradient(
                      center: Alignment(0, -.2),
                      radius: 1.1,
                      colors: [Color(0xff144c3c), Color(0xff0b2921)])),
              child: Center(
                  child: Container(
                      width: w,
                      height: b.maxHeight,
                      decoration: BoxDecoration(boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: .35),
                            blurRadius: 48,
                            spreadRadius: 2)
                      ]),
                      clipBehavior: Clip.antiAlias,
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
              return Scaffold(
                  body: Container(
                      decoration: const BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [sky, Color(0xffd7f1c2), cream])),
                      child: const Center(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                        GentleFloat(distance: 8, child: Logo(size: 42)),
                        SizedBox(height: 12),
                        Tag('Loading your home…',
                            icon: Icons.auto_awesome_rounded, color: forest),
                        SizedBox(height: 22),
                        SizedBox(
                            width: 170,
                            child: Progress(.65, color: gold, height: 12))
                      ]))));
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
            if (controller.accountId == null) {
              return FirstVisit(controller, WelcomeScreen(controller));
            }
            if (controller.game.homeName.isEmpty) {
              return SetupScreen(controller);
            }
            return GameShell(
                key: ValueKey((controller.accountId, controller.saveRevision)),
                controller: controller);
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
                  colors: [
                Color(0xffb5e7ff),
                Color(0xffd8f4be),
                cream,
                creamWarm
              ])),
          child: Stack(children: [
            Positioned(
                top: 38,
                left: -18,
                child: Container(
                    width: 110,
                    height: 46,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .55),
                        borderRadius: BorderRadius.circular(30)))),
            Positioned(
                top: 76,
                right: -12,
                child: Container(
                    width: 126,
                    height: 50,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .48),
                        borderRadius: BorderRadius.circular(30)))),
            Positioned(
                top: 52,
                right: 34,
                child: Icon(Icons.auto_awesome_rounded,
                    color: gold.withValues(alpha: .85), size: 24)),
            Positioned(
                top: 108,
                left: 26,
                child: Icon(Icons.star_rounded,
                    color: Colors.white.withValues(alpha: .8), size: 18)),
            SafeArea(
                child: LayoutBuilder(
                    builder: (context, bounds) => SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                        child: ConstrainedBox(
                            constraints: BoxConstraints(
                                minHeight: bounds.maxHeight - 38),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const GentleFloat(
                                      distance: 6, child: Logo(size: 40)),
                                  const SizedBox(height: 8),
                                  const Tag('Your home. Your little world.',
                                      icon: Icons.favorite_rounded,
                                      color: forest),
                                  const SizedBox(height: 18),
                                  FadeSlideIn(
                                      index: 1,
                                      child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            const Art('homeverse_hero_house',
                                                ext: 'png',
                                                height: 280,
                                                width: double.infinity,
                                                radius: 28,
                                                framed: true),
                                            Positioned(
                                                left: 14,
                                                bottom: -12,
                                                child: Transform.rotate(
                                                    angle: -0.05,
                                                    child: const Tag('COZY SIM',
                                                        icon: Icons
                                                            .cottage_rounded,
                                                        color: gold,
                                                        solid: true))),
                                            Positioned(
                                                right: 14,
                                                top: -10,
                                                child: Transform.rotate(
                                                    angle: 0.06,
                                                    child: const Tag('OFFLINE',
                                                        icon: Icons
                                                            .shield_rounded,
                                                        color: purple,
                                                        solid: true)))
                                          ])),
                                  const SizedBox(height: 26),
                                  Text('Make real life a little more magical.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                      textAlign: TextAlign.center),
                                  const SizedBox(height: 6),
                                  const Text(
                                      'Care for your real home, earn XP & coins, and decorate your dream space.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: muted,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 12),
                                  const Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      alignment: WrapAlignment.center,
                                      children: [
                                        Tag('Habits',
                                            icon: Icons.task_alt_rounded,
                                            color: green),
                                        Tag('Decorate',
                                            icon: Icons.chair_rounded,
                                            color: purple),
                                        Tag('Appliances',
                                            icon: Icons.build_circle_rounded,
                                            color: coral)
                                      ]),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                      width: double.infinity,
                                      child: GameButton('Start your journey',
                                          icon: Icons.play_arrow_rounded,
                                          color: gold,
                                          onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) => AuthScreen(c,
                                                      register: true))))),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                      width: double.infinity,
                                      child: GameButton('Continue playing',
                                          icon: Icons.login_rounded,
                                          onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) =>
                                                      AuthScreen(c))))),
                                  const SizedBox(height: 4),
                                  TextButton.icon(
                                      onPressed: () => guest(context),
                                      icon: const Icon(Icons.explore_rounded,
                                          size: 18),
                                      label: const Text(
                                          'Play offline as a guest',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              color: forest))),
                                  const Text(
                                      'Local-first • No internet needed for gameplay',
                                      style: TextStyle(
                                          color: muted,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600))
                                ])))))
          ])));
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
      appBar: AppBar(title: const Logo(size: 24)),
      body: ScreenBody([
        const Art('login',
            height: 150, width: double.infinity, radius: 24, framed: true),
        PageTitle(
            register ? 'Create account' : 'Welcome back!',
            register
                ? 'Start your HomeVerse journey'
                : 'Continue your home journey',
            icon: register ? Icons.person_add_rounded : Icons.person_rounded,
            color: register ? purple : gold),
        GameCard(
            child: Form(
                key: _key,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              color: creamWarm,
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: cardBorder, width: 1.5)),
                          child: Row(children: [
                            for (final (isReg, label) in [
                              (false, 'Log in'),
                              (true, 'Register')
                            ])
                              Expanded(
                                  child: GestureDetector(
                                      onTap: busy
                                          ? null
                                          : () => setState(() {
                                                register = isReg;
                                                error = null;
                                              }),
                                      child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 160),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          decoration: BoxDecoration(
                                              color: register == isReg
                                                  ? forest
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              boxShadow: register == isReg
                                                  ? const [
                                                      BoxShadow(
                                                          color: forestDeep,
                                                          offset: Offset(0, 2))
                                                    ]
                                                  : null),
                                          child: Text(label,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  color: register == isReg
                                                      ? Colors.white
                                                      : forest)))))
                          ])),
                      const SizedBox(height: 16),
                      if (register) ...[
                        TextFormField(
                            controller: name,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                                labelText: 'Display name',
                                prefixIcon:
                                    Icon(Icons.person_rounded, color: green)),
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
                              prefixIcon:
                                  Icon(Icons.mail_rounded, color: green)),
                          validator: (v) => v == null || !v.contains('@')
                              ? 'Enter a valid email'
                              : null),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: password,
                          obscureText: hide,
                          decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon:
                                  const Icon(Icons.lock_rounded, color: green),
                              suffixIcon: IconButton(
                                  onPressed: () => setState(() => hide = !hide),
                                  icon: Icon(
                                      hide
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded,
                                      color: forest))),
                          validator: (v) => v == null || v.length < 8
                              ? 'At least 8 characters'
                              : null),
                      if (register) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                            controller: confirm,
                            obscureText: hide,
                            decoration: const InputDecoration(
                                labelText: 'Confirm password',
                                prefixIcon: Icon(Icons.verified_user_rounded,
                                    color: green)),
                            validator: (v) => v != password.text
                                ? 'Passwords do not match'
                                : null)
                      ],
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                                color: coral.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: coral.withValues(alpha: .4))),
                            child: Row(children: [
                              const Icon(Icons.error_rounded,
                                  color: coral, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(error!,
                                      style: const TextStyle(
                                          color: coralDeep,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13)))
                            ]))
                      ],
                      const SizedBox(height: 16),
                      GameButton(
                          busy
                              ? 'Please wait…'
                              : register
                                  ? 'Create account'
                                  : 'Log in',
                          icon: Icons.arrow_forward_rounded,
                          color: gold,
                          onPressed: busy ? null : submit),
                      const SizedBox(height: 12),
                      const Text(
                          'Accounts are stored on this device only. There is no online sign-in or password recovery in this version.',
                          style: TextStyle(
                              color: muted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600),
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
    final nav = Navigator.of(context);
    final controller = widget.c;
    try {
      await widget.c.change((g) {
        g.createHome(name.text.trim(), type, selected.toList());
        final bedroom =
            g.rooms.where((r) => r['type'] == 'Bedroom').firstOrNull;
        if (bedroom != null &&
            (widget.c.demoBedDay == dayKey() || widget.c.laterBed)) {
          final task = roomSuggestions(bedroom).first;
          g.habits.definitions.add(task);
          if (widget.c.demoBedDay == dayKey()) {
            g.habits.complete(g, task, DateTime.now());
          }
          if (widget.c.laterBed) task.reminder = true;
        }
        g.furnishNewHome();
      }, sync: true, reward: true);
      controller.demoBedDay = null;
      controller.laterBed = false;
      if (nav.mounted) {
        nav.push(
            MaterialPageRoute(builder: (_) => ResponsibilitySetup(controller)));
      }
    } catch (e) {
      if (!mounted) return;
      toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 24), actions: [
        TextButton.icon(
            onPressed: busy ? null : () => widget.c.logout(),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign out'))
      ]),
      body: ScreenBody([
        Row(children: [
          Tag('STEP ${step + 1} OF 2',
              icon: Icons.flag_rounded, color: purple, solid: true),
          const SizedBox(width: 10),
          Expanded(child: Progress((step + 1) / 2, color: gold, height: 14))
        ]),
        PageTitle(
            step == 0 ? 'Let’s build your home!' : 'Choose your rooms',
            step == 0
                ? 'Personalize your cozy space'
                : 'Tap rooms that match your real home',
            icon: Icons.cottage_rounded,
            color: step == 0 ? gold : green),
        if (step == 0) ...[
          const GentleFloat(
              distance: 5,
              duration: Duration(milliseconds: 3400),
              child: Art('homeverse_hero_house',
                  ext: 'png',
                  height: 245,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  radius: 28,
                  framed: true)),
          GameCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('House name',
                    style:
                        TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 8),
                TextField(
                    controller: name,
                    maxLength: 40,
                    decoration: const InputDecoration(
                        hintText: 'My cozy home',
                        prefixIcon: Icon(Icons.home_rounded, color: green))),
                const SizedBox(height: 8),
                const Text('Home type',
                    style:
                        TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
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
              icon: Icons.arrow_forward_rounded, color: gold, onPressed: () {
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
              icon: Icons.check_circle_rounded,
              color: gold,
              onPressed: busy || selected.isEmpty ? null : create),
          TextButton.icon(
              onPressed: busy ? null : () => setState(() => step = 0),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Back'))
        ],
        const GameCard(
            color: mintCard,
            child: Row(children: [
              IconMedallion(Icons.redeem_rounded,
                  color: gold, iconColor: forestDeep, size: 42),
              SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Starter gift waiting!',
                        style: TextStyle(
                            color: forest,
                            fontWeight: FontWeight.w900,
                            fontSize: 14)),
                    Text(
                        '250 coins + starter furniture for every room you choose.',
                        style: TextStyle(
                            color: forest,
                            fontSize: 12,
                            fontWeight: FontWeight.w600))
                  ]))
            ]))
      ]));
}

void openReminder(BuildContext context, GameController c, String key) {
  final g = c.game;
  final now = DateTime.now();
  if (key.startsWith('service-')) {
    final id = key.substring(8);
    if (g.appliances.any((a) => a['id'] == id)) {
      openPage(context, ApplianceDetail(c, id));
      return;
    }
  } else if (key.startsWith('calendar-') || key.startsWith('attendance-')) {
    final parts = key.substring(key.indexOf('-') + 1).split(':');
    final date = DateTime.tryParse(parts.first);
    final target = parts.skip(1).join(':');
    if (date != null &&
        g.calendar.agenda(date, now).any((o) => o.key == target)) {
      openPage(context, CalendarScreen(c, initialDate: date, focusKey: target));
      return;
    }
  } else if (key.startsWith('habit-')) {
    final task = g.habits
        .scheduled(g, now)
        .where((r) => 'habit-${g.habits.key(r, now)}' == key)
        .firstOrNull;
    if (task != null) {
      objectDetails(context, c, task);
      return;
    }
  } else if (key.startsWith('daily-${dayKey(now)}-')) {
    final name = GameState.dailyGroups.keys
        .where((n) => key.startsWith('daily-${dayKey(now)}-$n'))
        .firstOrNull;
    if (name != null) {
      openPage(
          context,
          Scaffold(
              appBar: AppBar(title: Text(name)),
              body: HabitDashboard(c, initialRoutine: name)));
      return;
    }
  }
  toast(context, 'This reminder is no longer current.');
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
    c.reminders.tapped.addListener(handleReminder);
    handleReminder();
  }

  void handleReminder() {
    final payload = c.reminders.tapped.value;
    if (payload == null) return;
    c.reminders.tapped.value = null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || payload.owner != c.accountId) return;
      if (payload.action == reviewReminderAction) {
        openReminder(context, c, payload.key);
        return;
      }
      try {
        DateTime? later;
        await c.change((g) {
          later = snoozeReminder(g, payload, c.accountId, DateTime.now());
        }, sync: true);
        if (!mounted || payload.owner != c.accountId) return;
        toast(
            context,
            later == null
                ? 'This reminder cannot be delayed now. Check Today.'
                : 'Reminder moved to ${TimeOfDay.fromDateTime(later!).format(context)}.');
      } catch (e) {
        if (mounted) toast(context, errorText(e));
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    c.reminders.tapped.removeListener(handleReminder);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      c.change((_) {}, sync: true).catchError((Object e) {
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
                backgroundColor:
                    index < 3 ? DaySky(DateTime.now()).toolbar : cream,
                systemOverlayStyle: index < 3
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark,
                surfaceTintColor: Colors.transparent,
                titleSpacing: 12,
                toolbarHeight: 62,
                title: Logo(size: 22, bright: index < 3),
                actions: [
                  CurrencyPill(
                      value: '${g.coins}',
                      icon: Icons.monetization_on_rounded,
                      color: gold,
                      iconColor: forestDeep,
                      textColor: forestDeep,
                      onTap: () => openPage(context, FurnitureShop(c))),
                  const SizedBox(width: 6),
                  CurrencyPill(
                      value: '${g.gems}',
                      icon: Icons.diamond_rounded,
                      color: const Color(0xffdfc4fb),
                      iconColor: purpleDeep,
                      textColor: purpleDeep),
                  const SizedBox(width: 6),
                  Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                          onTap: () =>
                              openPage(context, NotificationsScreen(c)),
                          child: Semantics(
                              button: true,
                              label: 'Notifications',
                              child: Tooltip(
                                  message: 'Notifications',
                                  child:
                                      Stack(clipBehavior: Clip.none, children: [
                                    Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                                color: cardBorder, width: 1.6),
                                            boxShadow: [
                                              BoxShadow(
                                                  color: forest.withValues(
                                                      alpha: .16),
                                                  offset: const Offset(0, 2.5))
                                            ]),
                                        child: const Icon(
                                            Icons.notifications_rounded,
                                            color: forest,
                                            size: 21)),
                                    if (g.unread > 0)
                                      Positioned(
                                          right: -4,
                                          top: -5,
                                          child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5,
                                                      vertical: 1.5),
                                              decoration: BoxDecoration(
                                                  color: coral,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                      color: Colors.white,
                                                      width: 1.4)),
                                              child: Text('${g.unread}',
                                                  style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w900))))
                                  ])))))
                ]),
            body: LazyTabStack(index: index, builders: [
              (_) => HomeScreen(c, onTab: tab),
              (_) => HabitDashboard(c),
              (_) => BuilderScreen(c),
              (_) => HabitRewards(c, embedded: true),
              (_) => ProfileScreen(c),
            ]),
            bottomNavigationBar: SafeArea(
                top: false,
                child: Container(
                    margin: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [green, forest]),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: .28),
                            width: 1.6),
                        boxShadow: const [
                          BoxShadow(
                              color: forestDeep,
                              offset: Offset(0, 4.5),
                              blurRadius: 0),
                          BoxShadow(
                              color: Color(0x3307533e),
                              blurRadius: 14,
                              offset: Offset(0, 8))
                        ]),
                    child: Row(children: [
                      for (final (i, icon, label) in [
                        (0, Icons.home_rounded, 'Home'),
                        (1, Icons.task_alt_rounded, 'Today'),
                        (2, Icons.construction_rounded, 'Build'),
                        (3, Icons.auto_awesome_rounded, 'Collection'),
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
                                            const Duration(milliseconds: 190),
                                        curve: Curves.easeOutBack,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 7, horizontal: 2),
                                        decoration: BoxDecoration(
                                            gradient: index == i
                                                ? const LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                        Color(0xffffe27e),
                                                        gold
                                                      ])
                                                : null,
                                            borderRadius:
                                                BorderRadius.circular(19),
                                            border: index == i
                                                ? Border.all(
                                                    color: Colors.white
                                                        .withValues(alpha: .85),
                                                    width: 1.4)
                                                : null,
                                            boxShadow: index == i
                                                ? const [
                                                    BoxShadow(
                                                        color: goldDeep,
                                                        offset: Offset(0, 2.5))
                                                  ]
                                                : null),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(icon,
                                                  color: index == i
                                                      ? forestDeep
                                                      : Colors.white.withValues(
                                                          alpha: .92),
                                                  size: index == i ? 24 : 22),
                                              const SizedBox(height: 2),
                                              FittedBox(
                                                  child: Text(label,
                                                      style: TextStyle(
                                                          color: index == i
                                                              ? forestDeep
                                                              : Colors.white
                                                                  .withValues(
                                                                      alpha:
                                                                          .92),
                                                          fontSize: 10.5,
                                                          fontWeight:
                                                              FontWeight.w900)))
                                            ])))))
                    ]))));
      });
}

void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
