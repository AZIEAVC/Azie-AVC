import 'package:azie_avc/data/azie_stamp_receipt.dart';
import 'package:azie_avc/widgets/azie_stamp_receipt_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders verified receipt, bilingual labels, and signatory',
      (WidgetTester tester) async {
    final receipt = AzieStampReceipt(
      receiptId: 'RCPT-2026-1218-UPPER',
      position: StampPosition.upper,
      paid: true,
      directionIndicator: 'UP',
      issuedAtUtc: DateTime.utc(2026, 12, 18, 17, 54, 0),
      archiveSha256: 'abc123def456',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AzieStampReceiptCard(
            receipt: receipt,
            currentArchiveSha256: 'ABC123DEF456',
          ),
        ),
      ),
    );

    expect(find.textContaining('የራስጌ ማህተም'), findsOneWidget);
    expect(find.text('SHA-256 Verified'), findsOneWidget);
    expect(find.text('Azanaw Eskeziaw Alemneh'), findsOneWidget);
    expect(find.text('አዛናው እስከዚያው አለምነህ'), findsOneWidget);
  });

  testWidgets('shows mismatch state when archive hash differs',
      (WidgetTester tester) async {
    final receipt = AzieStampReceipt(
      receiptId: 'RCPT-2026-1218-LOWER',
      position: StampPosition.lower,
      paid: true,
      directionIndicator: 'DOWN',
      issuedAtUtc: DateTime.utc(2026, 12, 18, 18, 18, 0),
      archiveSha256: 'abc123def456',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AzieStampReceiptCard(
            receipt: receipt,
            currentArchiveSha256: 'different_hash',
          ),
        ),
      ),
    );

    expect(find.text('Hash Mismatch / Tampered'), findsOneWidget);
  });
}
