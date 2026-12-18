import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'azie_backup_service.dart';
import 'azie_stamp_receipt.dart';
import 'workspace_store.dart';

class VerifiedWorkspaceExport {
  final String archivePayload;
  final String archiveSha256;
  final AzieStampReceipt receipt;

  const VerifiedWorkspaceExport({
    required this.archivePayload,
    required this.archiveSha256,
    required this.receipt,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'format': 'azie.verified_export.v1',
        'archiveSha256': archiveSha256,
        'archivePayload': archivePayload,
        'receipt': receipt.toJson(),
      };

  String toJsonString() => jsonEncode(toJson());

  factory VerifiedWorkspaceExport.fromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const AzieBackupException('Invalid verified export envelope.');
    }
    final payload = decoded['archivePayload'] as String? ?? '';
    final computedHex = sha256.convert(utf8.encode(payload)).toString();
    final receiptMap = decoded['receipt'];
    if (receiptMap is! Map) {
      throw const AzieBackupException('Missing stamp receipt in export.');
    }
    final receipt =
        AzieStampReceipt.fromJson(Map<String, dynamic>.from(receiptMap));
    if (!receipt.matchesArchiveSha256(computedHex)) {
      throw const AzieBackupException(
        'Receipt SHA-256 mismatch: archive may be tampered or corrupted.',
      );
    }
    return VerifiedWorkspaceExport(
      archivePayload: payload,
      archiveSha256: computedHex,
      receipt: receipt,
    );
  }
}

class WorkspaceStoreReceiptHelper {
  static Future<VerifiedWorkspaceExport> exportWithReceipt({
    required WorkspaceStore store,
    required String passphrase,
    required String receiptId,
    StampPosition position = StampPosition.upper,
    bool paid = true,
    String directionIndicator = 'UP',
    DateTime? issuedAtUtc,
  }) async {
    final payload = await store.exportEncryptedArchive(passphrase);
    final digest = sha256.convert(utf8.encode(payload)).toString();
    final receipt = AzieStampReceipt(
      receiptId: receiptId,
      position: position,
      paid: paid,
      directionIndicator: directionIndicator,
      issuedAtUtc: (issuedAtUtc ?? DateTime.now()).toUtc(),
      archiveSha256: digest,
    );
    return VerifiedWorkspaceExport(
      archivePayload: payload,
      archiveSha256: digest,
      receipt: receipt,
    );
  }
}
