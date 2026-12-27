import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'backup.dart';
import 'game.dart';
import 'services.dart';
import 'theme.dart';

class BackupScreen extends StatefulWidget {
  final GameController c;
  const BackupScreen(this.c, {super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool busy = false;
  String? incoming;
  GameState? preview;

  GameController get c => widget.c;

  Future<void> copyBackup() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final text = BackupCodec.encode(c.game);
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) toast(context, 'Backup copied. Save it somewhere private.');
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pasteBackup() async {
    if (busy) return;
    setState(() {
      busy = true;
      incoming = null;
      preview = null;
    });
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text;
      if (text == null || text.trim().isEmpty) {
        throw const FormatException('Copy a HomeVerse backup first.');
      }
      final candidate = BackupCodec.decode(text);
      if (!mounted) return;
      setState(() {
        incoming = text;
        preview = candidate;
      });
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> restore() async {
    final text = incoming;
    final owner = c.accountId;
    if (busy || text == null || preview == null || owner == null) return;
    setState(() => busy = true);
    try {
      final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
              title: const Text('Replace local progress?'),
              content: const Text(
                  'This replaces the current profile’s rooms, inventory, '
                  'activities and calendar. It does not merge saves. '
                  'Copy your current backup first if you want to keep it. '
                  'Appliance photos are not restored. Notifications will be off.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialog, false),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () => Navigator.pop(dialog, true),
                    child: const Text('Replace progress')),
              ]));
      if (confirmed != true || !mounted) return;
      await c.restoreBackup(text, expectedAccount: owner);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).popUntil((route) => route.isFirst);
      messenger.showSnackBar(const SnackBar(
          content: Text('Progress restored. Enable reminders in Settings.')));
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final candidate = preview;
    return Scaffold(
        appBar: AppBar(title: const Text('Backup & transfer')),
        body: SafeArea(
            child: ScreenBody([
          const GameCard(
              color: mintCard,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle('Keep your home safe'),
                    Text('Make a portable copy of your HomeVerse progress. '
                        'Transfer it to another phone or keep it for later.'),
                    SizedBox(height: 8),
                    Text('Includes rooms, furniture, XP, collections, routines '
                        'and calendar records. Excludes passwords and photos.',
                        style: TextStyle(color: muted)),
                  ])),
          GameButton('Copy my progress backup',
              icon: Icons.copy_rounded,
              color: gold,
              onPressed: busy ? null : copyBackup),
          const Text('Paste the backup into a private text file or move it '
              'securely to your other phone. It contains personal information '
              'and is not encrypted. Do not share it publicly.',
              style: TextStyle(color: muted)),
          const SectionTitle('Restore progress'),
          GameButton('Paste backup to preview',
              icon: Icons.content_paste_rounded,
              onPressed: busy ? null : pasteBackup),
          if (candidate != null)
            GameCard(
                color: skyCard,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(candidate.name,
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(candidate.homeName.isEmpty
                          ? 'No home created yet'
                          : candidate.homeName),
                      const SizedBox(height: 8),
                      Text('Level ${candidate.level} · ${candidate.xp} XP'),
                      Text('${candidate.coins} coins · ${candidate.gems} gems'),
                      Text('${candidate.rooms.length} rooms · '
                          '${candidate.placements.length} decorations'),
                      Text('${candidate.habits.history.length} confirmed activities · '
                          '${candidate.calendar.series.length} calendar entries'),
                      const SizedBox(height: 12),
                      GameButton('Restore this backup',
                          color: gold,
                          icon: Icons.restore_rounded,
                          onPressed: busy ? null : restore),
                    ])),
          if (busy) const Center(child: CircularProgressIndicator()),
          const Text('This is a manual transfer, not live synchronization. '
              'Your sign-in account stays the same.',
              style: TextStyle(color: muted)),
        ])));
  }
}
