import 'dart:convert';

import 'package:azie_avc/data/azie_stamp_receipt.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes bilingual upper and lower stamp metadata cleanly', () {
    final issuedAt = DateTime.utc(2026, 12, 18, 17, 54, 0);
    final archiveBytes = utf8.encode('{"format":"azie.backup","workspace":"bd-sbs-01"}');
    final expectedHash = sha256.convert(archiveBytes).toString();

    final upperReceipt = AzieStampReceipt(
      receiptId: 'RCPT-2026-1218-UPPER',
      position: StampPosition.upper,
      paid: true,
      directionIndicator: 'UP',
      issuedAtUtc: issuedAt,
      archiveSha256: expectedHash,
    );

    final jsonMap = upperReceipt.toJson();
    expect(jsonMap['receiptId'], 'RCPT-2026-1218-UPPER');
    expect(jsonMap['position'], 'upper');
    expect(jsonMap['amharicLabel'], 'የራስጌ ማህተም');
    expect(jsonMap['englishLabel'], 'Upper Stamp');
    expect(jsonMap['paid'], true);
    expect(jsonMap['issuedAtUtc'], '2026-12-18T17:54:00.000Z');
    expect(jsonMap['archiveSha256'], expectedHash);

    final signatory = jsonMap['signatory'] as Map<String, dynamic>;
    expect(signatory['nameEn'], 'Azanaw Eskeziaw Alemneh');
    expect(signatory['nameAm'], 'አዛናው እስከዚያው አለምነህ');
    expect(signatory['roleEn'], 'Founder, Owner & General Director');
    expect(signatory['signatureAsset'], 'assets/signatures/founder_signature.png');
  });

  test('verifies matching SHA-256 archive hashes and rejects tampered payloads', () {
    final originalPayload = utf8.encode('azie-archive-v1.0.1-payload');
    final tamperedPayload = utf8.encode('azie-archive-v1.0.1-tampered');

    final originalHash = sha256.convert(originalPayload).toString();
    final tamperedHash = sha256.convert(tamperedPayload).toString();

    final lowerReceipt = AzieStampReceipt(
      receiptId: 'RCPT-2026-1218-LOWER',
      position: StampPosition.lower,
      paid: true,
      directionIndicator: 'DOWN',
      issuedAtUtc: DateTime.utc(2026, 12, 18, 18, 16, 0),
      archiveSha256: originalHash,
    );

    expect(lowerReceipt.matchesArchiveSha256(originalHash.toUpperCase()), isTrue);
    expect(lowerReceipt.matchesArchiveSha256(tamperedHash), isFalse);
    expect(lowerReceipt.matchesArchiveSha256(''), isFalse);
  });
}
