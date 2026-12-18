import 'dart:convert';

import 'package:azie_avc/data/azie_backup_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const passphrase = 'AzieVault#2026!Secure';

  AzieWorkspaceSnapshot sampleSnapshot() {
    return AzieWorkspaceSnapshot(
      workspaceId: 'bahir-dar-sbs-physics',
      exportedAtUtc: DateTime.utc(2026, 12, 18, 20, 31, 0),
      modules: <String, Map<String, dynamic>>{
        'simulation_lab': <String, dynamic>{'preset': 'projectile_motion', 'gravity': 9.81},
        'text_to_pages': <String, dynamic>{'title': 'Kinematics Notes', 'pages': 4},
        'slide_deck': <String, dynamic>{'slides': 12, 'theme': 'royal_blue'},
        'interactive_canvas': <String, dynamic>{'strokes': 38, 'hasFreeBodyDiagram': true},
        'av_stage': <String, dynamic>{'clips': 2, 'durationSec': 185},
      },
    );
  }

  test('round-trips all five workspace modules through encrypted .azie backup', () async {
    final original = sampleSnapshot();
    final archive = await AzieBackupService.exportBackup(
      snapshot: original,
      passphrase: passphrase,
    );

    final restored = await AzieBackupService.importBackup(
      payload: archive,
      passphrase: passphrase,
    );

    expect(restored.workspaceId, original.workspaceId);
    expect(restored.schemaVersion, AzieWorkspaceSnapshot.currentSchemaVersion);
    expect(restored.modules.keys.toSet(), AzieWorkspaceSnapshot.requiredModules.toSet());
    expect(restored.modules['simulation_lab']?['preset'], 'projectile_motion');
    expect(restored.modules['av_stage']?['durationSec'], 185);
  });

  test('rejects wrong passphrase and tampered ciphertext', () async {
    final archive = await AzieBackupService.exportBackup(
      snapshot: sampleSnapshot(),
      passphrase: passphrase,
    );

    await expectLater(
      () => AzieBackupService.importBackup(
        payload: archive,
        passphrase: 'WrongPassphrase!123',
      ),
      throwsA(isA<AzieBackupException>()),
    );

    final envelope = jsonDecode(archive) as Map<String, dynamic>;
    final cipher = base64Decode(envelope['cipherText'] as String);
    cipher[cipher.length - 1] ^= 0xFF;
    envelope['cipherText'] = base64Encode(cipher);

    await expectLater(
      () => AzieBackupService.importBackup(
        payload: jsonEncode(envelope),
        passphrase: passphrase,
      ),
      throwsA(isA<AzieBackupException>()),
    );
  });

  test('rejects snapshot missing any of the five core modules', () {
    final incomplete = AzieWorkspaceSnapshot(
      workspaceId: 'incomplete-ws',
      modules: <String, Map<String, dynamic>>{
        'simulation_lab': <String, dynamic>{},
        'text_to_pages': <String, dynamic>{},
        'slide_deck': <String, dynamic>{},
        'interactive_canvas': <String, dynamic>{},
      },
    );

    expect(() => incomplete.toJson(), throwsA(isA<AzieBackupException>()));
  });
}
