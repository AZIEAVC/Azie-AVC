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
    tempDir = await Directory.systemTemp.createTemp('azie_avc_slide_test_');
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
    'edits and deletes slides with persistence and hides actions for Student role',
    (WidgetTester tester) async {
      await pumpWorkspace(tester, store);

      // 1. Send the first page from Text-to-Pages to Slide Deck.
      await tester.tap(find.text('Text-to-Pages'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Send to Slides').first);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Edit Slide'), findsOneWidget);
      expect(find.byTooltip('Delete Slide'), findsOneWidget);

      // 2. Edit the slide title, body, and formula.
      await tester.tap(find.byTooltip('Edit Slide'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(3));

      await tester.enterText(fields.at(0), 'Kinematics Revised');
      await tester.enterText(fields.at(1), 'Constant acceleration motion summary.');
      await tester.enterText(fields.at(2), 'v = u + a * t');

      await tester.tap(find.widgetWithText(FilledButton, 'Save Slide'));
      await tester.pumpAndSettle();

      expect(find.text('Slide 1: Kinematics Revised'), findsOneWidget);
      expect(find.textContaining('v = u + a * t'), findsOneWidget);

      // Confirm edit persisted to workspace.json.
      final editedSnapshot = await WorkspaceStore(workspaceDir: tempDir).loadWorkspaceJson();
      expect(editedSnapshot.slides.length, 1);
      expect(editedSnapshot.slides.single['title'], 'Kinematics Revised');
      final editedVisual = editedSnapshot.slides.single['visualBlock'] as Map<dynamic, dynamic>;
      expect(editedVisual['formula'], 'v = u + a * t');

      // 3. Switch to Student role and verify Edit/Delete buttons are hidden.
      await tester.tap(find.text('AV Stage'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<WorkspaceRole>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Student').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Slide Deck'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Edit Slide'), findsNothing);
      expect(find.byTooltip('Delete Slide'), findsNothing);

      // 4. Switch back to Faculty, delete the slide, and verify persistence.
      await tester.tap(find.text('AV Stage'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<WorkspaceRole>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Faculty').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Slide Deck'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete Slide'));
      await tester.pumpAndSettle();

      expect(
        find.text('No slides yet. Send a page from Text-to-Pages.'),
        findsOneWidget,
      );

      final deletedSnapshot = await WorkspaceStore(workspaceDir: tempDir).loadWorkspaceJson();
      expect(deletedSnapshot.slides, isEmpty);
    },
  );
}
