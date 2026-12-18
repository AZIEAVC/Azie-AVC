import 'dart:io';

import 'package:azie_avc/data/azie_backup_file_service.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:azie_avc/widgets/azie_backup_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'displays verified AzieStampReceiptCard after save and detects payload edits',
      (WidgetTester tester) async {
    final tempDir = await Directory.systemTemp.createTemp('azie_sheet_rcpt_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final fileService = AzieBackupFileService(
      baseDirectory: Directory('${tempDir.path}/backups'),
    );
    final store = WorkspaceStore(workspaceId: 'bd-sbs-rcpt');
    store.updateModule('slide_deck', <String, dynamic>{'deckTitle': 'Optics'});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AzieBackupSheet(
            store: store,
            fileService: fileService,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Vault Passphrase (min 8 chars)'),
      'AzieReceipt#2026',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Optional File Name (e.g. kinematics_v1)'),
      'optics_verified',
    );

    await tester.tap(find.text('Save .azie'));
    await tester.pumpAndSettle();

    expect(find.text('SHA-256 Verified'), findsOneWidget);
    expect(find.textContaining('የራስጌ ማህተም'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Fallback / Preview .azie JSON Envelope'),
      '{"tampered":true}',
    );
    await tester.pumpAndSettle();

    expect(find.text('Hash Mismatch / Tampered'), findsOneWidget);
  });
}
