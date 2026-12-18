import 'dart:io';

import 'package:azie_avc/data/workspace_store.dart';
import 'package:azie_avc/screens/workspace_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late WorkspaceStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('azie_avc_search_reorder_');
    store = WorkspaceStore(workspaceDir: tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> pumpWorkspace(
    WidgetTester tester,
    WorkspaceStore targetStore,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: WorkspaceHomeScreen(store: targetStore),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'filters pages offline by title or formula and persists Slide Deck reordering',
    (WidgetTester tester) async {
      await pumpWorkspace(tester, store);

      // 1. Open Text-to-Pages and author a page containing a formula.
      await tester.tap(find.text('Text-to-Pages'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'New Page'));
      await tester.pumpAndSettle();

      final dialogFields = find.byType(TextField);
      await tester.enterText(dialogFields.at(0), "Newton's Second Law");
      await tester.enterText(dialogFields.at(1), 'Force equals mass times acceleration.');
      await tester.enterText(dialogFields.at(2), 'Free-Body Diagram');
      await tester.enterText(dialogFields.at(3), 'F = m * a');

      await tester.tap(find.widgetWithText(FilledButton, 'Save Page'));
      await tester.pumpAndSettle();

      // 2. Filter by formula substring.
      final searchField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Filter pages or formulas...',
      );
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'm * a');
      await tester.pumpAndSettle();
      expect(find.text("Newton's Second Law"), findsOneWidget);

      // Confirm non-matching query shows empty state.
      await tester.enterText(searchField, 'quantum-nonexistent');
      await tester.pumpAndSettle();
      expect(find.text('No matching lesson pages found.'), findsOneWidget);

      // Clear search filter.
      await tester.enterText(searchField, '');
      await tester.pumpAndSettle();

      // 3. Send first two pages to Slide Deck.
      final sendButtons = find.widgetWithText(FilledButton, 'Send to Slides');
      expect(sendButtons.evaluate().length, greaterThanOrEqualTo(2));

      await tester.tap(sendButtons.at(0));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Text-to-Pages'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Send to Slides').at(1));
      await tester.pumpAndSettle();

      final initialSnapshot = await WorkspaceStore(workspaceDir: tempDir).loadWorkspaceJson();
      final firstTitle = initialSnapshot.slides[0]['title'] as String;
      final secondTitle = initialSnapshot.slides[1]['title'] as String;
      expect(firstTitle, isNot(equals(secondTitle)));

      // 4. Move Slide 1 down so their order swaps.
      await tester.tap(find.byTooltip('Move Slide Down').first);
      await tester.pumpAndSettle();

      expect(find.text('Slide 1: $secondTitle'), findsOneWidget);
      expect(find.text('Slide 2: $firstTitle'), findsOneWidget);

      // 5. Verify reordered slides persisted to workspace.json across reload.
      final reloadedStore = WorkspaceStore(workspaceDir: tempDir);
      final persisted = await reloadedStore.loadWorkspaceJson();
      expect(persisted.slides[0]['title'], secondTitle);
      expect(persisted.slides[1]['title'], firstTitle);
    },
  );
}
