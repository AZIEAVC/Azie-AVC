import 'dart:convert';

import 'package:azie_avc/data/azie_backup_service.dart';
import 'package:azie_avc/data/azie_stamp_receipt.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:azie_avc/data/workspace_store_receipt_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson round-trips AzieStampReceipt fields', () {
    final original = AzieStampReceipt(
      receiptId: 'RCPT-2026-1218-01',
      position: StampPosition.lower,
      paid: true,
      directionIndicator: 'DOWN',
      issuedAtUtc: DateTime.utc(2026, 12, 18, 18, 18, 0),
      archiveSha256: 'ABCDEF1234',
    );

    final restored = AzieStampReceipt.fromJson(original.toJson());
    expect(restored.receiptId, 'RCPT-2026-1218-01');
    expect(restored.position, StampPosition.lower);
    expect(restored.paid, true);
    expect(restored.directionIndicator, 'DOWN');
    expect(restored.archiveSha256, 'abcdef1234');
  });

  test('attaches verified receipt to WorkspaceStore export and rejects tampering',
      () async {
    final store = WorkspaceStore(workspaceId: 'bd-sbs-receipt');
    store.updateModule(
      'simulation_lab',
      <String, dynamic>{'activePreset': 'shm_pendulum'},
    );

    const passphrase = 'AzieReceiptVault#2026';
    final exported = await WorkspaceStoreReceiptHelper.exportWithReceipt(
      store: store,
      passphrase: passphrase,
      receiptId: 'RCPT-SHM-01',
      position: StampPosition.upper,
      issuedAtUtc: DateTime.utc(2026, 12, 18, 18, 18, 0),
    );

    final serialized = exported.toJsonString();
    final parsed = VerifiedWorkspaceExport.fromJsonString(serialized);

    final target = WorkspaceStore(workspaceId: 'bd-sbs-receipt');
    await target.restoreEncryptedArchive(
      archivePayload: parsed.archivePayload,
      passphrase: passphrase,
    );
    expect(
      target.snapshotModules()['simulation_lab']?['activePreset'],
      'shm_pendulum',
    );

    final map = jsonDecode(serialized) as Map<String, dynamic>;
    map['archivePayload'] = '${map['archivePayload']}tampered';
    expect(
      () => VerifiedWorkspaceExport.fromJsonString(jsonEncode(map)),
      throwsA(isA<AzieBackupException>()),
    );
  });
}
