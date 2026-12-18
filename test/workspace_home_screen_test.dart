import 'dart:io';

import 'package:azie_avc/data/workspace_store.dart';
import 'package:azie_avc/screens/workspace_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late WorkspaceStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('azie_avc_home_test_');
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
    'steps simulation lab time, switches tabs, and hands off page to slide deck',
    (WidgetTester tester) async {
      await pumpWorkspace(tester, store);

      // 1. Verify Simulation Lab initial telemetry and step (+0.2s).
      expect(find.text('t = 0.00 s'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Step (+0.2s)'));
      await tester.pumpAndSettle();
      expect(find.text('t = 0.20 s'), findsOneWidget);

      // 2. Switch to Text-to-Pages and trigger handoff to Slide Deck.
      await tester.tap(find.text('Text-to-Pages'));
      await tester.pumpAndSettle();

      final sendButton = find.widgetWithText(FilledButton, 'Send to Slides').first;
      expect(sendButton, findsOneWidget);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      // Handoff switches to Slide Deck (tab 2) and preserves slide + visualBlock.
      expect(find.textContaining('Slide 1: Uniformly Accelerated Motion'), findsOneWidget);
      expect(find.textContaining('Cart on Track'), findsWidgets);

      // 3. Switch across Interactive Canvas and AV Stage tabs.
      await tester.tap(find.text('Interactive Canvas'));
      await tester.pumpAndSettle();
      expect(find.text('Active Tool: pen'), findsOneWidget);

      await tester.tap(find.text('AV Stage'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cue 1: Launch Simulation Track'), findsOneWidget);

      // 4. Verify persistence in workspace.json across a fresh store instance.
      final reloadedStore = WorkspaceStore(workspaceDir: tempDir);
      final persisted = await reloadedStore.loadWorkspaceJson();
      expect(persisted.activeTabIndex, 4);
      expect(persisted.slides.length, 1);
      expect(persisted.slides.single['title'], 'Uniformly Accelerated Motion');
    },
  );
}
