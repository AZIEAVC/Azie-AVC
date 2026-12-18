import 'dart:io';

import 'package:azie_avc/data/azie_backup_file_service.dart';
import 'package:azie_avc/data/azie_backup_service.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('WorkspaceStore blocks unsafe text patches and restores safe archives', () async {
    final store = WorkspaceStore(workspaceId: 'bd-sbs-safe');

    expect(
      () => store.updateModule(
        'av_stage',
        <String, dynamic>{'script': '<script>alert(1)</script>'},
      ),
      throwsA(isA<AzieBackupException>()),
    );

    store.updateModule(
      'text_to_pages',
      <String, dynamic>{'documentTitle': 'Kinematics Notes'},
    );
    const pass = 'AzieGuard#2026';
    final archive = await store.exportEncryptedArchive(pass);

    final target = WorkspaceStore(workspaceId: 'bd-sbs-safe');
    await target.restoreEncryptedArchive(
      archivePayload: archive,
      passphrase: pass,
    );
    expect(
      target.snapshotModules()['text_to_pages']?['documentTitle'],
      'Kinematics Notes',
    );
  });

  test('AzieBackupFileService blocks executable-prefixed .azie files on open and share', () async {
    final dir = await Directory.systemTemp.createTemp('azie_wire_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    final service = AzieBackupFileService(
      baseDirectory: dir,
      shareHandler: (file, {subject, text}) async {},
    );
    final badFile = File('${dir.path}/trojan.azie');
    await badFile.writeAsBytes(<int>[0x4D, 0x5A, 0x90, 0x00]);

    await expectLater(
      () => service.openBackupFile(file: badFile, passphrase: 'AnyPassphrase#1'),
      throwsA(isA<AzieBackupException>()),
    );
    await expectLater(
      () => service.shareBackupFile(badFile),
      throwsA(isA<AzieBackupException>()),
    );
  });
}
