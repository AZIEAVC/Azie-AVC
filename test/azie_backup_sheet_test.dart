import 'dart:io';

import 'package:azie_avc/data/azie_backup_file_service.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:azie_avc/widgets/azie_backup_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('saves, shares, and restores an .azie file from AzieBackupSheet',
      (WidgetTester tester) async {
    final tempDir = await Directory.systemTemp.createTemp('azie_sheet_test_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    File? sharedFile;
    final fileService = AzieBackupFileService(
      baseDirectory: Directory('${tempDir.path}/backups'),
      shareHandler: (file, {subject, text}) async {
        sharedFile = file;
      },
    );

    final store = WorkspaceStore(workspaceId: 'bd-sbs-sheet');
    store.updateModule('slide_deck', <String, dynamic>{'deckTitle': 'Waves & Optics'});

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
      'AzieSheet#2026',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Optional File Name (e.g. kinematics_v1)'),
      'waves_deck',
    );

    await tester.tap(find.text('Save .azie'));
    await tester.pumpAndSettle();

    expect(find.text('Saved waves_deck.azie'), findsOneWidget);

    await tester.tap(find.byTooltip('Share selected .azie file'));
    await tester.pumpAndSettle();

    expect(sharedFile?.path.endsWith('waves_deck.azie'), true);

    store.updateModule('slide_deck', <String, dynamic>{'deckTitle': 'Changed'});
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();

    expect(store.snapshotModules()['slide_deck']?['deckTitle'], 'Waves & Optics');
  });
}
