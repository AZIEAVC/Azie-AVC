import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/core/persistence/workspace_store.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('azie_store_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('encrypted save and load round-trip persists module state as .azie envelope', () async {
    final storePath = '${tempDir.path}/workspace_enc.json';
    final store = WorkspaceStore(customPath: storePath, passphrase: 'bahirdar-sec-2026');

    final initial = await store.loadWorkspace();
    expect(initial['projectName'], 'Azie AVC');

    await store.updateModuleState('simulation_lab', {'amplitude': 24.5, 'frequency': 2.1});
    final rawDisk = await File(storePath).readAsString();
    final decodedDisk = jsonDecode(rawDisk) as Map;
    expect(decodedDisk['format'], WorkspaceStore.azieFormat);
    expect(decodedDisk['ciphertext'], isA<String>());

    final reloaded = await store.loadWorkspace();
    final sim = reloaded['modules']['simulation_lab'] as Map;
    expect(sim['amplitude'], 24.5);
    expect(sim['frequency'], 2.1);
  });

  test('.azie backup export, file write, and restore round-trip across stores', () async {
    final sourceStore = WorkspaceStore(
      customPath: '${tempDir.path}/source.json',
      passphrase: 'backup-key-alpha',
    );
    await sourceStore.updateModuleState('text_to_pages', {
      'sourceText': 'Kinematics and damped harmonic motion notes.',
      'currentPage': 2,
    });

    final backupFile = File('${tempDir.path}/snapshot.azie');
    await sourceStore.writeAzieBackupFile(backupFile, passphrase: 'backup-key-alpha');
    expect(await backupFile.exists(), isTrue);

    final targetStore = WorkspaceStore(
      customPath: '${tempDir.path}/restored.json',
      passphrase: 'backup-key-alpha',
    );
    final restored = await targetStore.restoreFromAzieBackupFile(
      backupFile,
      passphrase: 'backup-key-alpha',
    );
    final pages = restored['modules']['text_to_pages'] as Map;
    expect(pages['sourceText'], 'Kinematics and damped harmonic motion notes.');
    expect(pages['currentPage'], 2);
  });

  test('rejects wrong passphrase and tampered .azie envelope', () async {
    final store = WorkspaceStore(
      customPath: '${tempDir.path}/guarded.json',
      passphrase: 'correct-passphrase',
    );
    await store.updateModuleState('slide_deck', {'currentSlide': 3});
    final envelopeJson = await store.exportAzieBackup(passphrase: 'correct-passphrase');

    expect(
      () => store.decryptFromAzieEnvelope(envelopeJson, passphrase: 'wrong-passphrase'),
      throwsA(isA<FormatException>()),
    );

    final envelopeMap = jsonDecode(envelopeJson) as Map<String, dynamic>;
    envelopeMap['ciphertext'] = 'AAAA' + (envelopeMap['ciphertext'] as String).substring(4);
    final tamperedJson = jsonEncode(envelopeMap);

    expect(
      () => store.decryptFromAzieEnvelope(tamperedJson, passphrase: 'correct-passphrase'),
      throwsA(isA<FormatException>()),
    );
  });
}
