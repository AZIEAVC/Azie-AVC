import 'dart:io';

import 'package:azie_avc/data/av_stage_governance.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:azie_avc/screens/workspace_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late WorkspaceStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('azie_avc_gov_test_');
    store = WorkspaceStore(workspaceDir: tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> pumpWorkspace(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: WorkspaceHomeScreen(store: store),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'exports .azie backup, rejects wrong passphrase, toggles high contrast, and gates student role',
    (WidgetTester tester) async {
      await pumpWorkspace(tester);

      // 1. Export encrypted .azie backup as Faculty and verify feedback.
      expect(find.byTooltip('Export .azie Backup'), findsOneWidget);
      await tester.tap(find.byTooltip('Export .azie Backup'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'lab-passphrase-2026');
      await tester.tap(find.widgetWithText(FilledButton, 'Export'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Exported encrypted archive to'),
        findsOneWidget,
      );
      expect(
        await File('${tempDir.path}/workspace_backup.azie').exists(),
        isTrue,
      );

      // 2. Attempt restore with a wrong passphrase and verify rejection snackbar.
      await tester.tap(find.byTooltip('Restore .azie Backup'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'wrong-passphrase');
      await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Restore rejected:'), findsOneWidget);

      // 3. Switch to AV Stage and enable High Contrast theme.
      await tester.tap(find.text('AV Stage'));
      await tester.pumpAndSettle();

      final highContrastSwitch = find.widgetWithText(SwitchListTile, 'High Contrast');
      await tester.tap(highContrastSwitch);
      await tester.pumpAndSettle();

      final workspaceTheme = tester.widget<Theme>(
        find.ancestor(
          of: find.byType(Scaffold),
          matching: find.byType(Theme),
        ).first,
      );
      expect(workspaceTheme.data.brightness, Brightness.dark);

      // 4. Switch Active Role from Faculty to Student and verify gating.
      await tester.tap(find.byType(DropdownButtonFormField<WorkspaceRole>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Student').last);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Export .azie Backup'), findsNothing);

      await tester.tap(find.text('Text-to-Pages'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(FilledButton, 'Send to Slides'), findsNothing);
    },
  );
}
