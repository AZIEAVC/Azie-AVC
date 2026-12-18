import 'dart:io';

import 'package:azie_avc/data/workspace_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('updates modules, persists local JSON, and round-trips .azie archive', () async {
    final store = WorkspaceStore(workspaceId: 'bd-sbs-01');
    store.updateModule('simulation_lab', <String, dynamic>{'activePreset': 'shm_pendulum'});
    store.updateModule('av_stage', <String, dynamic>{'script': 'Intro to waves'});

    final tempDir = await Directory.systemTemp.createTemp('azie_store_test_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final localFile = File('${tempDir.path}/workspace.json');
    await store.saveLocalJson(localFile);

    final reloaded = WorkspaceStore(workspaceId: 'bd-sbs-01');
    await reloaded.loadLocalJson(localFile);
    expect(reloaded.snapshotModules()['simulation_lab']?['activePreset'], 'shm_pendulum');

    const pass = 'AzieStore#2026!';
    final archive = await reloaded.exportEncryptedArchive(pass);

    final restored = WorkspaceStore(workspaceId: 'bd-sbs-01');
    await restored.restoreEncryptedArchive(archivePayload: archive, passphrase: pass);
    expect(restored.snapshotModules()['av_stage']?['script'], 'Intro to waves');
  });
}
