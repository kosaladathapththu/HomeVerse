import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'game.dart';
import 'habits.dart';
import 'services.dart';
import 'theme.dart';
import 'main.dart' show openPage;

class ApplianceImage extends StatelessWidget {
  final Map<String, dynamic> a;
  final double? width, height;
  const ApplianceImage(this.a, {this.width, this.height, super.key});
  @override
  Widget build(BuildContext context) {
    final photo = a['photo']?.toString() ?? '';
    final fallback =
        Art(applianceArt[a['type']] ?? 'login', width: width, height: height);
    if (photo.isEmpty) return fallback;
    if (photo.startsWith('data:image/jpeg;base64,')) {
      try {
        return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
                base64Decode(photo.substring('data:image/jpeg;base64,'.length)),
                width: width,
                height: height,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback));
      } catch (_) {
        return fallback;
      }
    }
    if (kIsWeb) return fallback;
    return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(File(photo),
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback));
  }
}

class InventoryScreen extends StatefulWidget {
  final GameController c;
  const InventoryScreen(this.c, {super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String filter = 'All', query = '';
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.c,
      builder: (context, _) {
        final c = widget.c, g = c.game;
        final items = g.appliances.where((a) {
          final due = g.isDue(a);
          return (filter == 'All' ||
                  (filter == 'Due' && due) ||
                  (filter == 'Good' && !due)) &&
              '${a['name']} ${a['type']} ${g.roomName(a['room'].toString())}'
                  .toLowerCase()
                  .contains(query.toLowerCase());
        }).toList();
        return ScreenBody([
          const PageTitle(
              'My appliances', 'Maintain and organize your real appliances',
              icon: Icons.local_laundry_service_rounded, color: purple),
          const Art('login',
              height: 140, width: double.infinity, radius: 24, framed: true),
          Stats([
            ('${g.appliances.length}', 'Total', Icons.devices_rounded, purple),
            ('${g.dueCount}', 'Due', Icons.warning_amber_rounded, coral),
            (
              '${g.applianceHealth}%',
              'Service score',
              Icons.favorite_rounded,
              green
            )
          ]),
          TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded, color: forest),
                  hintText: 'Search appliances')),
          Wrap(spacing: 8, children: [
            for (final t in ['All', 'Due', 'Good'])
              ChoiceChip(
                  label: Text(t),
                  selected: filter == t,
                  onSelected: (_) => setState(() => filter = t))
          ]),
          if (items.isEmpty)
            EmptyState(
                g.appliances.isEmpty
                    ? 'Your inventory is empty'
                    : 'No matching appliances',
                g.appliances.isEmpty
                    ? 'Add your first appliance to start tracking its maintenance.'
                    : 'Try a different filter or search.',
                icon: Icons.devices_other_rounded),
          for (final a in items) ApplianceTile(c, a),
          GameButton('Add new appliance',
              icon: Icons.add_circle_rounded,
              color: purple,
              onPressed: () => openPage(context, ApplianceForm(c)))
        ]);
      });
}

class ApplianceTile extends StatelessWidget {
  final GameController c;
  final Map<String, dynamic> a;
  const ApplianceTile(this.c, this.a, {super.key});
  @override
  Widget build(BuildContext context) {
    final due = c.game.isDue(a);
    return GameCard(
        onTap: () => openPage(context, ApplianceDetail(c, a['id'].toString())),
        padding: const EdgeInsets.all(10),
        borderColor: due ? coral.withValues(alpha: .45) : cardBorder,
        child: Row(children: [
          Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder, width: 1.4)),
              child: ApplianceImage(a, width: 82, height: 74)),
          const SizedBox(width: 11),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(a['name'].toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text('${c.game.roomName(a['room'].toString())} • ${a['type']}',
                    style: const TextStyle(
                        color: muted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  Tag(due ? 'DUE' : 'GOOD',
                      color: due ? coral : green, solid: due),
                  Text('Next: ${textDate(a['nextService']?.toString() ?? '')}',
                      style: TextStyle(
                          color: due ? coralDeep : muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800))
                ])
              ])),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, color: forest)
        ]));
  }
}

class ApplianceForm extends StatefulWidget {
  final GameController c;
  final String? roomId, editId;
  const ApplianceForm(this.c, {this.roomId, this.editId, super.key});
  @override
  State<ApplianceForm> createState() => _ApplianceFormState();
}

class _ApplianceFormState extends State<ApplianceForm> {
  final key = GlobalKey<FormState>();
  late TextEditingController name, brand, interval;
  late String type, room, purchase, warranty, next, photo;
  bool busy = false;
  Map<String, dynamic>? existing;
  @override
  void initState() {
    super.initState();
    final g = widget.c.game;
    for (final a in g.appliances) {
      if (a['id'] == widget.editId) existing = a;
    }
    final a = existing;
    type = a?['type']?.toString() ?? 'Air conditioner';
    room = a?['room']?.toString() ?? widget.roomId ?? g.activeRoom;
    purchase = a?['purchase']?.toString() ?? dayKey();
    warranty = a?['warranty']?.toString() ?? '';
    next = a?['nextService']?.toString() ??
        dayKey(DateTime.now().add(const Duration(days: 180)));
    photo = a?['photo']?.toString() ?? '';
    name = TextEditingController(text: a?['name']?.toString() ?? '');
    brand = TextEditingController(text: a?['brand']?.toString() ?? '');
    interval = TextEditingController(text: '${a?['interval'] ?? 180}');
  }

  @override
  void dispose() {
    name.dispose();
    brand.dispose();
    interval.dispose();
    super.dispose();
  }

  Future<void> pickDate(String current, ValueChanged<String> onChange,
      {bool past = false}) async {
    final now = DateTime.now(),
        first = DateTime(1990),
        last = DateTime(now.year + 30);
    final initial = DateTime.tryParse(current) ?? now;
    final max = past ? dateOnly(now) : last;
    final d = await showDatePicker(
        context: context,
        initialDate: initial.isBefore(first)
            ? first
            : initial.isAfter(max)
                ? max
                : initial,
        firstDate: first,
        lastDate: max);
    if (d != null && mounted) setState(() => onChange(dayKey(d)));
  }

  Future<void> choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Take a photo'),
                  onTap: () => Navigator.pop(ctx, ImageSource.camera)),
              ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Select from gallery'),
                  onTap: () => Navigator.pop(ctx, ImageSource.gallery))
            ])));
    if (source == null) return;
    try {
      final path = await widget.c.photo(source);
      if (mounted && path != null) setState(() => photo = path);
    } catch (e) {
      if (!mounted) return;
      toast(context, errorText(e));
    }
  }

  Future<void> save() async {
    if (busy || !key.currentState!.validate()) return;
    if (room.isEmpty) {
      toast(context, 'Choose a room first');
      return;
    }
    setState(() => busy = true);
    try {
      final data = {
        'name': name.text.trim(),
        'type': type,
        'room': room,
        'brand': brand.text.trim(),
        'purchase': purchase,
        'warranty': warranty,
        'nextService': next,
        'interval': int.parse(interval.text),
        'photo': photo
      };
      await widget.c.change((g) {
        if (existing == null) {
          g.addAppliance(data);
        } else {
          g.editAppliance(widget.editId!, data);
        }
      }, sync: true);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget dateField(String label, String value, VoidCallback tap) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.calendar_month_rounded, color: green),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(textDate(value)),
      trailing: const Icon(Icons.chevron_right),
      onTap: tap);
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: ScreenBody([
        PageTitle(existing == null ? 'Add appliance' : 'Edit appliance',
            'Save real-world details and reminders',
            icon: Icons.add_to_photos_rounded),
        GameCard(
            child: Form(
                key: key,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ApplianceImage({'type': type, 'photo': photo},
                          height: 150, width: double.infinity),
                      const SizedBox(height: 9),
                      GameButton(photo.isEmpty ? 'Add photo' : 'Change photo',
                          icon: Icons.camera_alt_rounded,
                          compact: true,
                          onPressed: choosePhoto),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                          initialValue: type,
                          decoration: const InputDecoration(
                              labelText: 'Appliance type'),
                          items: applianceArt.keys
                              .map((t) =>
                                  DropdownMenuItem(value: t, child: Text(t)))
                              .toList(),
                          onChanged: (v) => setState(() => type = v!)),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: name,
                          decoration: const InputDecoration(
                              labelText: 'Appliance name'),
                          maxLength: 60,
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Enter a name'
                              : null),
                      TextFormField(
                          controller: brand,
                          decoration: const InputDecoration(
                              labelText: 'Brand / model (optional)'),
                          maxLength: 80),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<String>(
                          initialValue: room.isEmpty ? null : room,
                          decoration: const InputDecoration(labelText: 'Room'),
                          items: widget.c.game.rooms
                              .map((r) => DropdownMenuItem(
                                  value: r['id'].toString(),
                                  child: Text(r['name'].toString())))
                              .toList(),
                          onChanged: (v) => setState(() => room = v!),
                          validator: (v) => v == null ? 'Select a room' : null),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: interval,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Service interval (days)'),
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            return n == null || n < 1 || n > 3650
                                ? 'Enter 1 to 3650 days'
                                : null;
                          }),
                      dateField(
                          'Purchase date',
                          purchase,
                          () => pickDate(purchase, (v) => purchase = v,
                              past: true)),
                      dateField('Warranty expiry (optional)', warranty,
                          () => pickDate(warranty, (v) => warranty = v)),
                      if (warranty.isNotEmpty)
                        TextButton(
                            onPressed: () => setState(() => warranty = ''),
                            child: const Text('Remove warranty date')),
                      dateField('Next service', next,
                          () => pickDate(next, (v) => next = v)),
                      const SizedBox(height: 12),
                      GameButton(busy ? 'Saving…' : 'Save appliance',
                          icon: Icons.save_rounded,
                          color: gold,
                          onPressed: busy ? null : save)
                    ])))
      ]));
}

class ApplianceDetail extends StatelessWidget {
  final GameController c;
  final String id;
  const ApplianceDetail(this.c, this.id, {super.key});
  Future<void> logService(BuildContext context, Map<String, dynamic> a) async {
    final note = TextEditingController();
    final value = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Record completed service'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text(
                      'Confirm a real service has been completed by you or a qualified technician.'),
                  const SizedBox(height: 12),
                  TextField(
                      controller: note,
                      maxLines: 3,
                      maxLength: 250,
                      decoration: const InputDecoration(
                          labelText: 'Service notes (optional)'))
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, note.text.trim()),
                      child: const Text('Confirm'))
                ]));
    note.dispose();
    if (value == null) return;
    try {
      await c.change(
          (g) => g.service(id, value.isEmpty ? 'Service completed' : value),
          reward: true,
          sync: true);
      if (!context.mounted) return;
      toast(context, 'Service recorded! +60 XP and +30 coins');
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
            final matches = c.game.appliances.where((a) => a['id'] == id);
            if (matches.isEmpty) {
              return const Center(child: Text('Appliance not found'));
            }
            final a = matches.first, due = c.game.isDue(a);
            final warranty = DateTime.tryParse(a['warranty']?.toString() ?? '');
            final active = warranty != null &&
                !warranty.isBefore(dateOnly(DateTime.now()));
            return ScreenBody([
              PageTitle(a['name'].toString(),
                  '${c.game.roomName(a['room'].toString())} • ${a['type']}',
                  icon: Icons.devices_rounded, color: purple),
              Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: cardBorder, width: 2),
                      boxShadow: [
                        BoxShadow(
                            color: forest.withValues(alpha: .15),
                            offset: const Offset(0, 5))
                      ]),
                  child: Stack(children: [
                    ApplianceImage(a, height: 195, width: double.infinity),
                    Positioned(
                        right: 10,
                        top: 10,
                        child: Tag(due ? 'SERVICE DUE' : 'UP TO DATE',
                            color: due ? coral : green,
                            icon: due
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_rounded,
                            solid: true))
                  ])),
              GameCard(
                  child: Column(children: [
                Row(children: [
                  Expanded(
                      child: Text(due ? 'Service due' : 'Service up to date',
                          style: Theme.of(context).textTheme.titleLarge)),
                  Tag(due ? 'Due' : 'Good',
                      color: due ? coral : green,
                      icon: due ? Icons.warning_amber : Icons.check_circle)
                ]),
                const SizedBox(height: 8),
                Text(
                    'Next service: ${textDate(a['nextService']?.toString() ?? '')}',
                    style: TextStyle(
                        color: due ? coral : forest,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                const Text(
                    'Maintenance status is based on dates you enter, not a physical diagnosis.',
                    style: TextStyle(color: muted, fontSize: 12))
              ])),
              Stats([
                (
                  active
                      ? 'Active'
                      : warranty == null
                          ? 'None'
                          : 'Expired',
                  'Warranty',
                  Icons.verified_user_rounded,
                  green
                ),
                (
                  '${asInt(a['interval'], 180)} d',
                  'Interval',
                  Icons.event_repeat_rounded,
                  purple
                ),
                (
                  '${maps(a['history']).length}',
                  'Services',
                  Icons.build_circle_rounded,
                  coral
                )
              ]),
              GameCard(
                  child: Column(children: [
                for (final e in [
                  ('Brand / model', a['brand']?.toString() ?? ''),
                  ('Purchased', a['purchase']?.toString() ?? ''),
                  ('Warranty until', a['warranty']?.toString() ?? ''),
                  ('Last serviced', a['lastService']?.toString() ?? '')
                ])
                  ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(e.$1,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      trailing: Text(textDate(e.$2),
                          style: const TextStyle(color: muted)))
              ])),
              GameButton('Add maintenance to my responsibilities',
                  icon: Icons.event_available, onPressed: () async {
                try {
                  await c.change((g) {
                    final taskId = 'maintenance-$id-${a['nextService']}';
                    if (g.habits.definitions.any((r) => r.id == taskId)) return;
                    g.habits.definitions.add(Responsibility(
                        id: taskId,
                        name: 'Arrange maintenance for ${a['name']}',
                        description:
                            'Arrange appropriate care or a qualified service. Record completed work in the appliance service history.',
                        room: a['room'].toString(),
                        object: 'equipment',
                        category: 'Maintenance',
                        start: a['nextService']?.toString() ?? dayKey(),
                        recurrence: 'Weekly',
                        reminder: true));
                  }, sync: true);
                  if (context.mounted) {
                    toast(context,
                        'Maintenance responsibility added. Edit its schedule in Missions.');
                  }
                } catch (e) {
                  if (context.mounted) toast(context, errorText(e));
                }
              }),
              GameButton('Mark service completed',
                  icon: Icons.check_circle_rounded,
                  onPressed: () => logService(context, a)),
              Row(children: [
                Expanded(
                    child: GameButton('Edit details',
                        icon: Icons.edit_rounded,
                        color: purple,
                        compact: true,
                        onPressed: () =>
                            openPage(context, ApplianceForm(c, editId: id)))),
                const SizedBox(width: 10),
                Expanded(
                    child: GameButton('Service history',
                        icon: Icons.history_rounded,
                        color: gold,
                        compact: true,
                        onPressed: () =>
                            openPage(context, ServiceHistory(c, id))))
              ]),
              TextButton.icon(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                                title: const Text('Remove appliance?'),
                                content: const Text(
                                    'Its service history will also be removed. This cannot be undone.'),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Cancel')),
                                  TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Remove'))
                                ]));
                    if (ok == true) {
                      await c.change(
                          (g) => g.appliances.removeWhere((x) => x['id'] == id),
                          sync: true);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.delete_outline, color: coral),
                  label: const Text('Remove appliance',
                      style: TextStyle(color: coral)))
            ]);
          }));
}

class ServiceHistory extends StatelessWidget {
  final GameController c;
  final String id;
  const ServiceHistory(this.c, this.id, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Logo(size: 25)),
      body: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final a = c.game.appliances.where((a) => a['id'] == id).toList();
            final h =
                a.isEmpty ? <Map<String, dynamic>>[] : maps(a.first['history']);
            return ScreenBody([
              const PageTitle(
                  'Service history', 'Your appliance maintenance timeline',
                  icon: Icons.history_rounded),
              if (h.isEmpty)
                const EmptyState('No services recorded',
                    'Record completed maintenance from the appliance details screen.',
                    icon: Icons.build_circle_rounded),
              for (final e in h)
                GameCard(
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const CircleAvatar(
                          backgroundColor: Color(0xffd8efc5),
                          child:
                              Icon(Icons.check_circle_rounded, color: green)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(e['date'].toString(),
                                style: Theme.of(context).textTheme.titleMedium),
                            const Text('Service completed',
                                style: TextStyle(
                                    color: green, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text(e['notes'].toString())
                          ]))
                    ]))
            ]);
          }));
}
