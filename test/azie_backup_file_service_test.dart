import 'dart:io';

import 'package:azie_avc/data/azie_backup_file_service.dart';
import 'package:azie_avc/data/azie_backup_service.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saves, lists, opens, and shares .azie backup offline', () async {
    final tempDir = await Directory.systemTemp.createTemp('azie_file_svc_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    File? sharedFile;
    final service = AzieBackupFileService(
      baseDirectory: Directory('${tempDir.path}/backups'),
      shareHandler: (file, {subject, text}) async {
        sharedFile = file;
      },
    );

    final store = WorkspaceStore(workspaceId: 'bd-sbs-physics');
    store.updateModule('text_to_pages', <String, dynamic>{'documentTitle': 'Optics Lab'});

    const passphrase = 'AzieFileVault#2026';
    final saved = await service.saveEncryptedBackup(
      store: store,
      passphrase: passphrase,
      customFileName: 'optics lab 01',
    );

    expect(saved.path.endsWith('optics_lab_01.azie'), true);
    expect(await saved.exists(), true);

    final listed = await service.listBackups();
    expect(listed.length, 1);

    final snapshot = await service.openBackupFile(
      file: saved,
      passphrase: passphrase,
    );
    expect(snapshot.workspaceId, 'bd-sbs-physics');
    expect(snapshot.modules['text_to_pages']?['documentTitle'], 'Optics Lab');

    await service.shareBackupFile(saved);
    expect(sharedFile?.path, saved.path);
  });

  test('throws AzieBackupException when sharing missing file or missing handler', () async {
    final tempDir = await Directory.systemTemp.createTemp('azie_file_err_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final noShare = AzieBackupFileService(baseDirectory: tempDir);
    final missing = File('${tempDir.path}/missing.azie');

    await expectLater(
      () => noShare.shareBackupFile(missing),
      throwsA(isA<AzieBackupException>()),
    );
  });
}
