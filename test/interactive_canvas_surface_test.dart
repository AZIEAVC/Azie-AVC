import 'dart:io';

import 'package:azie_avc/data/workspace_store.dart';
import 'package:azie_avc/screens/interactive_canvas_surface.dart';
import 'package:azie_avc/screens/workspace_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late WorkspaceStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('azie_avc_canvas_test_');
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
    'draws strokes, supports undo/clear, and persists strokes to workspace.json',
    (WidgetTester tester) async {
      await pumpWorkspace(tester, store);

      // Navigate to Interactive Canvas tab.
      await tester.tap(find.text('Interactive Canvas'));
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveCanvasSurface), findsOneWidget);
      expect(find.text('Strokes: 0'), findsOneWidget);

      final paintTarget = find.descendant(
        of: find.byType(InteractiveCanvasSurface),
        matching: find.byType(CustomPaint),
      ).first;

      // 1. Draw a pen stroke.
      await tester.drag(paintTarget, const Offset(90, 40));
      await tester.pumpAndSettle();
      expect(find.text('Strokes: 1'), findsOneWidget);

      // 2. Switch to formula tool and draw a second stroke.
      await tester.tap(find.widgetWithText(ChoiceChip, 'formula'));
      await tester.pumpAndSettle();
      expect(find.text('Active Tool: formula'), findsOneWidget);

      await tester.drag(paintTarget, const Offset(60, -25));
      await tester.pumpAndSettle();
      expect(find.text('Strokes: 2'), findsOneWidget);

      // Confirm 2 strokes persisted to workspace.json.
      final midSnapshot = await WorkspaceStore(workspaceDir: tempDir).loadWorkspaceJson();
      final midStrokes = midSnapshot.canvas['strokes'] as List<dynamic>;
      expect(midStrokes.length, 2);
      expect(midStrokes.last['tool'], 'formula');

      // 3. Undo the second stroke and verify persistence.
      await tester.tap(find.widgetWithText(OutlinedButton, 'Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Strokes: 1'), findsOneWidget);

      // 4. Remount in a new store instance and verify 1 stroke survived reload.
      final reloadedStore = WorkspaceStore(workspaceDir: tempDir);
      await pumpWorkspace(tester, reloadedStore);
      await tester.tap(find.text('Interactive Canvas'));
      await tester.pumpAndSettle();

      expect(find.text('Strokes: 1'), findsOneWidget);
      expect(find.text('Active Tool: formula'), findsOneWidget);

      // 5. Clear remaining strokes and verify workspace.json empties.
      await tester.tap(find.widgetWithText(OutlinedButton, 'Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Strokes: 0'), findsOneWidget);

      final finalSnapshot = await WorkspaceStore(workspaceDir: tempDir).loadWorkspaceJson();
      final finalStrokes = finalSnapshot.canvas['strokes'] as List<dynamic>;
      expect(finalStrokes, isEmpty);
    },
  );
}
