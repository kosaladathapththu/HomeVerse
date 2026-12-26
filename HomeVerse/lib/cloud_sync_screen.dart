import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'backup.dart';
import 'cloud_sync.dart';
import 'game.dart';
import 'services.dart';
import 'theme.dart';

class CloudSyncScreen extends StatefulWidget {
  final GameController c;
  const CloudSyncScreen(this.c, {super.key});

  @override
  State<CloudSyncScreen> createState() => _CloudSyncScreenState();
}

class _CloudSyncScreenState extends State<CloudSyncScreen> {
  final endpoint = TextEditingController();
  final key = TextEditingController();
  bool agreed = false;

  @override
  void dispose() {
    endpoint.dispose();
    key.dispose();
    super.dispose();
  }

  Future<void> connect() async {
    try {
      final request = widget.c.connectCloud(endpoint.text, key.text);
      key.clear();
      await request;
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> resolve(CloudSession session, CloudResolution choice) async {
    final upload = choice == CloudResolution.usePhone;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(upload ? 'Use this phone’s progress?' : 'Use server progress?'),
        content: Text(upload
            ? 'This uploads the entire phone save to your chosen server. An existing server save will be replaced. Other connected phones may then receive it.'
            : 'This replaces this phone’s game progress with the server copy. Saves are not merged. Local notification settings and matching appliance photos are kept. Keep a private backup first.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm replacement')),
        ],
      ),
    );
    if (confirmed == true && mounted && identical(widget.c.cloud, session)) {
      await widget.c.checkCloud(resolution: choice);
    }
  }

  Widget version(String title, GameState game) => GameCard(
    color: skyCard,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: forest)),
      Text(game.homeName.isEmpty ? game.name : game.homeName),
      Text('Level ${game.level} · ${game.xp} XP · ${game.coins} coins'),
      Text('${game.rooms.length} rooms · ${game.placements.length} decorations'),
      Text('${game.habits.history.length} home confirmations · ${game.calendar.series.length} calendar entries'),
    ]),
  );

  Widget action(String label, VoidCallback? callback,
          {IconData icon = Icons.sync_rounded, Color color = green}) =>
      SizedBox(height: 60, child: GameButton(label, icon: icon, color: color,
          onPressed: callback));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.c,
    builder: (context, _) {
      final session = widget.c.cloud;
      final pending = session?.pending;
      final backup = pending?.backup;
      return Scaffold(
        appBar: AppBar(title: const Text('Device synchronization')),
        body: SafeArea(child: ScreenBody([
          const PageTitle('One home, two phones', 'Optional private synchronization',
              icon: Icons.sync_rounded, color: purple),
          const GameCard(color: mintCard, child: Text(
              'HomeVerse works offline. With a configured HTTPS server, linked phones can exchange saved progress while the app is open. No account passwords or appliance photos are sent. Your routines and calendar contain personal data; only connect a server you trust.')),
          if (kIsWeb)
            const GameCard(child: Text('This initial sync version supports Android and iOS only.'))
          else if (session == null) ...[
            GameCard(color: lavenderCard, child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SectionTitle('Connect your server'),
                TextField(controller: endpoint, keyboardType: TextInputType.url,
                    autocorrect: false, decoration: const InputDecoration(
                        labelText: 'HTTPS sync URL',
                        hintText: 'https://your-server.example/v1/save')),
                const SizedBox(height: 12),
                TextField(controller: key, obscureText: true, autocorrect: false,
                    enableSuggestions: false, decoration: const InputDecoration(
                        labelText: 'Private sync key (64 hex characters)')),
                CheckboxListTile(
                    contentPadding: EdgeInsets.zero, value: agreed,
                    title: const Text('I trust this server and agree to send my progress.'),
                    onChanged: (v) => setState(() => agreed = v ?? false)),
                action('Connect & check', agreed ? connect : null),
              ])),
            const Text('The connection key stays in memory for this app session. Reconnect after restarting or signing out. The same server URL and key link a second phone.',
                style: TextStyle(color: muted, fontSize: 12)),
          ] else ...[
            GameCard(color: pending == null ? mintCard : sunCard,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(session.status, style: const TextStyle(fontSize: 18,
                    color: forest, fontWeight: FontWeight.w900)),
                if (session.lastSync != null)
                  Text('Last synced: ${MaterialLocalizations.of(context).formatShortDate(session.lastSync!)} ${TimeOfDay.fromDateTime(session.lastSync!).format(context)}'),
                if (session.busy) const Padding(
                    padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator()),
                const SizedBox(height: 10),
                action('Check now', session.busy ? null : () => widget.c.checkCloud()),
              ])),
            if (pending != null) ...[
              const Text('Compare these versions. Nothing is overwritten until you choose.'),
              version('This phone', widget.c.game),
              if (backup != null)
                version('Server · revision ${pending.revision}', BackupCodec.decode(backup))
              else
                const GameCard(child: Text('No server save yet.')),
              action(backup == null ? 'Upload this phone' : 'Keep phone version',
                  session.busy ? null : () => resolve(session, CloudResolution.usePhone),
                  color: gold, icon: Icons.cloud_upload_rounded),
              if (backup != null)
                action('Use server version', session.busy ? null :
                    () => resolve(session, CloudResolution.useServer),
                    icon: Icons.cloud_download_rounded),
            ],
            OutlinedButton.icon(onPressed: () => widget.c.disconnectCloud(),
                icon: const Icon(Icons.link_off_rounded), label: const Text('Disconnect')),
            const Text('Automatic checks run about every 30 seconds while HomeVerse is open. If both devices change, synchronization pauses for your decision. Disconnecting does not delete the server copy.',
                style: TextStyle(color: muted, fontSize: 12)),
          ],
        ])),
      );
    });
}
