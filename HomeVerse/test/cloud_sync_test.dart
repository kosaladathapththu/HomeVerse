import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/cloud_sync.dart';
import 'package:homeverse/game.dart';

void main() {
  test('initial link needs confirmation unless snapshots are identical', () {
    expect(planCloudSync(null, 'local', const CloudReplica(0, null)),
        CloudStep.conflict);
    expect(planCloudSync(null, 'local', const CloudReplica(1, 'remote')),
        CloudStep.conflict);
    expect(planCloudSync(null, 'same', const CloudReplica(1, 'same')),
        CloudStep.equal);
  });

  test('only one-sided edits auto sync; simultaneous edits pause', () {
    const base = CloudReplica(3, 'base');
    expect(planCloudSync(base, 'new local', base), CloudStep.upload);
    expect(planCloudSync(base, 'base', const CloudReplica(4, 'new remote')),
        CloudStep.download);
    expect(planCloudSync(base, 'new local', const CloudReplica(4, 'new remote')),
        CloudStep.conflict);
    expect(planCloudSync(base, 'same', const CloudReplica(4, 'same')),
        CloudStep.equal);
    expect(planCloudSync(base, 'base', const CloudReplica(2, 'base')),
        CloudStep.conflict);
    expect(planCloudSync(base, 'base', const CloudReplica(3, 'replaced')),
        CloudStep.conflict);
  });

  test('device settings, alerts and appliance photos stay out of sync data', () {
    final g = GameState()..createHome('Home', 'House', ['Bedroom']);
    g.addAppliance({'name': 'Lamp', 'type': 'Other', 'room': g.activeRoom,
        'photo': '/private/photo.jpg'});
    final first = cloudSnapshot(g);
    g.notifications = !g.notifications;
    g.sound = !g.sound;
    g.haptics = !g.haptics;
    g.addAlert('Local reminder', 'Private alert');
    g.appliances.single['photo'] = '/private/another.jpg';
    expect(cloudSnapshot(g), first);
    expect(first, isNot(contains('/private/')));
    expect(first, isNot(contains('Private alert')));
    final remote = GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
    remote.coins += 20;
    final result = cloudReplacement(cloudSnapshot(remote), g);
    expect(result.coins, remote.coins);
    expect(result.notifications, g.notifications);
    expect(result.sound, g.sound);
    expect(result.haptics, g.haptics);
    expect(result.appliances.single['photo'], '/private/another.jpg');
    expect(cloudSnapshot(result), cloudSnapshot(remote));
  });

  test('server responses reject damaged snapshots and invalid revisions', () {
    expect(() => CloudReplica.parse({'revision': -1, 'backup': null}),
        throwsFormatException);
    expect(() => CloudReplica.parse({'revision': 1, 'backup': null}),
        throwsFormatException);
    expect(() => CloudReplica.parse({'revision': 1, 'backup': 'invalid'}),
        throwsFormatException);
    final save = cloudSnapshot(GameState());
    expect(CloudReplica.parse({'revision': 2, 'backup': save}).backup, save);
  });
}
