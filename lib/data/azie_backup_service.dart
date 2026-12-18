import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class AzieBackupException implements Exception {
  final String message;
  const AzieBackupException(this.message);

  @override
  String toString() => 'AzieBackupException: $message';
}

class AzieWorkspaceSnapshot {
  static const int currentSchemaVersion = 1;
  static const List<String> requiredModules = <String>[
    'simulation_lab',
    'text_to_pages',
    'slide_deck',
    'interactive_canvas',
    'av_stage',
  ];

  final int schemaVersion;
  final DateTime exportedAtUtc;
  final String workspaceId;
  final Map<String, Map<String, dynamic>> modules;

  AzieWorkspaceSnapshot({
    this.schemaVersion = currentSchemaVersion,
    DateTime? exportedAtUtc,
    required this.workspaceId,
    required this.modules,
  }) : exportedAtUtc = (exportedAtUtc ?? DateTime.now().toUtc()).toUtc();

  Map<String, dynamic> toJson() {
    for (final key in requiredModules) {
      if (!modules.containsKey(key)) {
        throw AzieBackupException('Missing required module state: $key');
      }
    }
    return <String, dynamic>{
      'format': 'azie.backup',
      'schemaVersion': schemaVersion,
      'exportedAtUtc': exportedAtUtc.toIso8601String(),
      'workspaceId': workspaceId,
      'modules': <String, dynamic>{
        for (final key in requiredModules) key: modules[key] ?? <String, dynamic>{},
      },
    };
  }

  factory AzieWorkspaceSnapshot.fromJson(Map<String, dynamic> json) {
    if (json['format'] != 'azie.backup') {
      throw const AzieBackupException('Invalid .azie backup format header.');
    }
    final version = json['schemaVersion'];
    if (version is! int || version != currentSchemaVersion) {
      throw AzieBackupException('Unsupported .azie schema version: $version');
    }
    final rawModules = json['modules'];
    if (rawModules is! Map) {
      throw const AzieBackupException('Corrupt modules payload in backup.');
    }
    final parsed = <String, Map<String, dynamic>>{};
    for (final key in requiredModules) {
      final entry = rawModules[key];
      if (entry is! Map) {
        throw AzieBackupException('Missing or invalid module data: $key');
      }
      parsed[key] = Map<String, dynamic>.from(entry);
    }
    final exportedRaw = json['exportedAtUtc'] as String? ?? '';
    final parsedDate = DateTime.tryParse(exportedRaw)?.toUtc() ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return AzieWorkspaceSnapshot(
      schemaVersion: version,
      exportedAtUtc: parsedDate,
      workspaceId: (json['workspaceId'] as String? ?? '').trim(),
      modules: parsed,
    );
  }
}

class AzieBackupService {
  static const String _magic = 'AZIE1';
  static const int _pbkdf2Iterations = 120000;
  static const int _saltLength = 16;

  static final AesGcm _cipher = AesGcm.with256bits();

  static Uint8List _randomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(List<int>.generate(length, (_) => rng.nextInt(256)));
  }

  static Future<SecretKey> _deriveKey(String passphrase, Uint8List salt) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _pbkdf2Iterations,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );
  }

  /// Encodes all 5 workspace modules into an authenticated `.azie` payload string.
  static Future<String> exportBackup({
    required AzieWorkspaceSnapshot snapshot,
    required String passphrase,
  }) async {
    if (passphrase.trim().length < 8) {
      throw const AzieBackupException('Passphrase must be at least 8 characters.');
    }

    final salt = _randomBytes(_saltLength);
    final secretKey = await _deriveKey(passphrase, salt);
    final plainBytes = utf8.encode(jsonEncode(snapshot.toJson()));
    final aad = utf8.encode('$_magic|v${snapshot.schemaVersion}|${snapshot.workspaceId}');

    final secretBox = await _cipher.encrypt(
      plainBytes,
      secretKey: secretKey,
      aad: aad,
    );

    final envelope = <String, dynamic>{
      'magic': _magic,
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': _pbkdf2Iterations,
      'schemaVersion': snapshot.schemaVersion,
      'workspaceId': snapshot.workspaceId,
      'salt': base64Encode(salt),
      'nonce': base64Encode(secretBox.nonce),
      'cipherText': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };

    return jsonEncode(envelope);
  }

  /// Decrypts, authenticates, and validates an `.azie` backup string.
  static Future<AzieWorkspaceSnapshot> importBackup({
    required String payload,
    required String passphrase,
  }) async {
    final Map<String, dynamic> envelope;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) {
        throw const AzieBackupException('Malformed .azie envelope.');
      }
      envelope = decoded;
    } catch (e) {
      if (e is AzieBackupException) rethrow;
      throw const AzieBackupException('Unable to parse .azie backup JSON.');
    }

    if (envelope['magic'] != _magic) {
      throw const AzieBackupException('Unrecognized .azie magic header.');
    }

    final schemaVersion = envelope['schemaVersion'];
    if (schemaVersion is! int || schemaVersion != AzieWorkspaceSnapshot.currentSchemaVersion) {
      throw AzieBackupException('Incompatible .azie schema version: $schemaVersion');
    }

    final workspaceId = (envelope['workspaceId'] as String? ?? '').trim();
    final iterations = envelope['iterations'] as int? ?? _pbkdf2Iterations;
    final salt = Uint8List.fromList(base64Decode(envelope['salt'] as String? ?? ''));
    final nonce = base64Decode(envelope['nonce'] as String? ?? '');
    final cipherText = base64Decode(envelope['cipherText'] as String? ?? '');
    final macBytes = base64Decode(envelope['mac'] as String? ?? '');

    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final secretKey = await pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );

    final aad = utf8.encode('$_magic|v$schemaVersion|$workspaceId');
    final box = SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes));

    final List<int> clearBytes;
    try {
      clearBytes = await _cipher.decrypt(box, secretKey: secretKey, aad: aad);
    } catch (_) {
      throw const AzieBackupException(
        'Decryption failed: wrong passphrase or tampered .azie archive.',
      );
    }

    final Map<String, dynamic> snapshotJson;
    try {
      final decoded = jsonDecode(utf8.decode(clearBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const AzieBackupException('Invalid snapshot structure inside archive.');
      }
      snapshotJson = decoded;
    } catch (e) {
      if (e is AzieBackupException) rethrow;
      throw const AzieBackupException('Corrupt snapshot JSON inside archive.');
    }

    return AzieWorkspaceSnapshot.fromJson(snapshotJson);
  }
}
