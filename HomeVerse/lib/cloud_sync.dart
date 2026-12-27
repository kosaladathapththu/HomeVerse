import 'dart:convert';
import 'dart:io';
import 'backup.dart';
import 'game.dart';

class CloudReplica {
  final int revision;
  final String? backup;
  const CloudReplica(this.revision, this.backup);

  bool sameAs(CloudReplica other) =>
      revision == other.revision && backup == other.backup;

  factory CloudReplica.parse(Object? value) {
    if (value is! Map || value['revision'] is! int) {
      throw const FormatException('Invalid server response.');
    }
    final revision = value['revision'] as int;
    final backup = value['backup'];
    if (revision < 0 ||
        (revision == 0 ? backup != null : backup is! String)) {
      throw const FormatException('Invalid server revision.');
    }
    if (backup is String) {
      BackupCodec.decode(backup);
    }
    return CloudReplica(revision, backup as String?);
  }
}

enum CloudStep { equal, upload, download, conflict }
enum CloudResolution { usePhone, useServer }

/// Never decide by wall-clock time. Both devices may be offline or have
/// incorrect clocks. A shared, acknowledged base is needed for automatic edits.
CloudStep planCloudSync(CloudReplica? base, String local, CloudReplica remote) {
  if (base != null &&
      (remote.revision < base.revision ||
          (remote.revision == base.revision && !remote.sameAs(base)))) {
    return CloudStep.conflict;
  }
  if (local == remote.backup) return CloudStep.equal;
  if (base == null || remote.backup == null) return CloudStep.conflict;
  if (remote.backup == base.backup) return CloudStep.upload;
  if (local == base.backup) return CloudStep.download;
  return CloudStep.conflict;
}

String cloudSnapshot(GameState game) => BackupCodec.encode(game, forSync: true);

/// Keep local permission choices, sound and matching appliance photo references.
GameState cloudReplacement(String backup, GameState local) {
  final replacement = BackupCodec.decode(backup);
  replacement.notifications = local.notifications;
  replacement.sound = local.sound;
  replacement.haptics = local.haptics;
  replacement.alerts = local.alerts.map((a) => Map<String, dynamic>.from(a)).toList();
  final photos = {for (final a in local.appliances) a['id']: a};
  for (final a in replacement.appliances) {
    final previous = photos[a['id']];
    if (previous != null && previous['name'] == a['name'] &&
        previous['type'] == a['type']) {
      a['photo'] = previous['photo'] ?? '';
    }
  }
  return replacement;
}

class CloudRace implements Exception {
  const CloudRace();
}

class CloudTransport {
  final Uri endpoint;
  final String _key;
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8);
  static const maxResponseBytes = 5 * 1024 * 1024;

  CloudTransport(String endpoint, String key)
      : endpoint = _validateEndpoint(endpoint),
        _key = _validateKey(key);

  static Uri _validateEndpoint(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty ||
        uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment ||
        !uri.path.endsWith('/v1/save')) {
      throw const FormatException('Use your HTTPS server URL ending in /v1/save.');
    }
    return uri;
  }

  static String _validateKey(String value) {
    final key = value.trim().toLowerCase();
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(key)) {
      throw const FormatException('Enter the 64-character private sync key.');
    }
    return key;
  }

  Future<CloudReplica> fetch() => _request('GET');
  Future<CloudReplica> put(int expectedRevision, String backup) =>
      _request('PUT', {'expectedRevision': expectedRevision, 'backup': backup});

  Future<CloudReplica> _request(String method, [Map<String, Object>? body]) async {
    final request = await _client.openUrl(method, endpoint)
        .timeout(const Duration(seconds: 10));
    request.followRedirects = false;
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_key');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (body != null) {
      final bytes = utf8.encode(jsonEncode(body));
      if (bytes.length > maxResponseBytes) {
        request.abort();
        throw const FormatException('The progress snapshot is too large.');
      }
      request.headers.contentType = ContentType.json;
      request.contentLength = bytes.length;
      request.add(bytes);
    }
    final response = await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode == 409) {
      await response.drain<void>().timeout(const Duration(seconds: 10));
      throw const CloudRace();
    }
    if (response.statusCode != 200) {
      await response.drain<void>().timeout(const Duration(seconds: 10));
      throw StateError(response.statusCode == 401
          ? 'The private sync key was rejected.'
          : 'The sync server is unavailable or rejected the request.');
    }
    final bytes = <int>[];
    await for (final chunk in response.timeout(const Duration(seconds: 15))) {
      if (bytes.length + chunk.length > maxResponseBytes) {
        throw const FormatException('The server response is too large.');
      }
      bytes.addAll(chunk);
    }
    return CloudReplica.parse(jsonDecode(utf8.decode(bytes)));
  }

  void close() => _client.close(force: true);
}

/// Session-only credentials: no password, access key or URL is exported,
/// persisted in the game, or included in the portable backup.
class CloudSession {
  final String owner;
  final CloudTransport transport;
  CloudReplica? base, pending;
  String? localAtConflict;
  bool busy = false;
  String status = 'Checking server…';
  DateTime? lastSync;

  CloudSession(this.owner, this.transport);

  void conflict(String local, CloudReplica remote) {
    localAtConflict = local;
    pending = remote;
    status = remote.backup == null
        ? 'Confirm the first upload.' : 'Two versions need your decision.';
  }

  void acknowledge(CloudReplica remote) {
    base = remote;
    pending = null;
    localAtConflict = null;
    lastSync = DateTime.now();
    status = 'Synced';
  }
}
