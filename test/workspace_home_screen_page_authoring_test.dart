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
    tempDir = await Directory.systemTemp.createTemp('azie_avc_page_test_');
    store = WorkspaceStore(workspaceDir: tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> pumpWorkspace(WidgetTester tester, WorkspaceStore targetStore) async {
    await tester.pumpWidget(
      MaterialApp(
        home: WorkspaceHomeScreen(store: targetStore),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'creates a lesson page with formula via dialog, persists it, and hides New Page for Student',
    (WidgetTester tester) async {
      await pumpWorkspace(tester, store);

      // 1. Open Text-to-Pages and tap New Page as Faculty.
      await tester.tap(find.text('Text-to-Pages'));
      await tester.pumpAndSettle();

      final newPageButton = find.widgetWithText(FilledButton, 'New Page');
      expect(newPageButton, findsOneWidget);
      await tester.tap(newPageButton);
      await tester.pumpAndSettle();

      // 2. Fill dialog fields and save.
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(4));

      await tester.enterText(fields.at(0), "Newton's Second Law");
      await tester.enterText(fields.at(1), 'Net force equals mass times acceleration.');
      await tester.enterText(fields.at(2), 'Free-Body Diagram');
      await tester.enterText(fields.at(3), 'F = m * a');

      await tester.tap(find.widgetWithText(FilledButton, 'Save Page'));
      await tester.pumpAndSettle();

      expect(find.text("Newton's Second Law"), findsOneWidget);
      expect(find.text('Visual: Free-Body Diagram'), findsOneWidget);

      // 3. Verify persistence in workspace.json across a fresh store instance.
      final reloadedStore = WorkspaceStore(workspaceDir: tempDir);
      final persisted = await reloadedStore.loadWorkspaceJson();
      final authoredPage = persisted.pages.firstWhere(
        (p) => p['title'] == "Newton's Second Law",
      );
      expect(authoredPage['body'], 'Net force equals mass times acceleration.');
      final visualBlock = authoredPage['visualBlock'] as Map<dynamic, dynamic>;
      expect(visualBlock['label'], 'Free-Body Diagram');
      expect(visualBlock['formula'], 'F = m * a');

      // 4. Switch role to Student on AV Stage and confirm New Page is hidden.
      await tester.tap(find.text('AV Stage'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<WorkspaceRole>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Student').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Text-to-Pages'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(FilledButton, 'New Page'), findsNothing);
    },
  );
}
