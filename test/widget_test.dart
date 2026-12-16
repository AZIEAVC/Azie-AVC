import 'dart:io';

import 'package:azie_avc/core/persistence/workspace_store.dart';
import 'package:azie_avc/features/av_stage/av_stage_view.dart';
import 'package:azie_avc/features/interactive_canvas/interactive_canvas_view.dart';
import 'package:azie_avc/features/simulation_lab/simulation_lab_view.dart';
import 'package:azie_avc/features/slide_deck/slide_deck_view.dart';
import 'package:azie_avc/features/text_to_pages/text_to_pages_view.dart';
import 'package:azie_avc/features/workspace/workspace_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<WorkspaceStore> _createTempStore() async {
  final dir = await Directory.systemTemp.createTemp('azie_avc_test_');
  return WorkspaceStore(
    customPath: '${dir.path}${Platform.pathSeparator}workspace.json',
  );
}

void main() {
  testWidgets('TextToPagesView renders and converts draft into study pages',
      (WidgetTester tester) async {
    Map<String, dynamic> latestState = {};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TextToPagesView(
            onStateChanged: (state) => latestState = state,
          ),
        ),
      ),
    );

    expect(find.text('Lesson Text → Study Pages'), findsOneWidget);
    await tester.tap(find.text('Convert to Pages'));
    await tester.pump();

    expect(latestState['pages'], isNotNull);
  });

  testWidgets('SlideDeckView adds a slide and emits updated state',
      (WidgetTester tester) async {
    Map<String, dynamic> latestState = {};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SlideDeckView(
            onStateChanged: (state) => latestState = state,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add Slide'));
    await tester.pump();

    expect((latestState['slides'] as List?)?.length, 2);
  });

  testWidgets('InteractiveCanvasView renders toolbar and clears/emits state',
      (WidgetTester tester) async {
    Map<String, dynamic> latestState = {};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InteractiveCanvasView(
            onStateChanged: (state) => latestState = state,
          ),
        ),
      ),
    );

    expect(find.textContaining('Interactive Canvas'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear Canvas'));
    await tester.pump();
    expect(latestState['strokes'], isEmpty);
  });

  testWidgets('SimulationLabView switches preset and emits updated state',
      (WidgetTester tester) async {
    Map<String, dynamic> latestState = {};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SimulationLabView(
            onStateChanged: (state) => latestState = state,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Damped Oscillator'));
    await tester.pump();
    expect(latestState['presetId'], 'damped_oscillator');
  });

  testWidgets('AvStageView renders title and participant add button',
      (WidgetTester tester) async {
    Map<String, dynamic> latestState = {};
    await tester.pumpWidget(
      MaterialApp(
        home: AvStageView(
          onStateChanged: (state) => latestState = state,
        ),
      ),
    );

    expect(find.textContaining('AV Stage'), findsOneWidget);
    expect(find.byTooltip('Add Participant or Remote Feed'), findsOneWidget);
    expect(latestState, isEmpty);
  });

  testWidgets('WorkspaceStore exports and imports valid JSON cleanly',
      (WidgetTester tester) async {
    final store = await _createTempStore();
    await store.updateModuleState('simulation_lab', {
      'presetId': 'damped_oscillator',
      'amplitude': 24.5,
    });

    final exported = await store.exportWorkspaceJson();
    expect(exported, contains('damped_oscillator'));

    await store.saveWorkspace(WorkspaceStore.defaultWorkspace());
    final restored = await store.importWorkspaceJson(exported);
    final sim = restored['modules']['simulation_lab'] as Map;
    expect(sim['presetId'], 'damped_oscillator');
    expect(sim['amplitude'], 24.5);

    expect(
      () => store.importWorkspaceJson('not valid json'),
      throwsFormatException,
    );
  });

  testWidgets('WorkspaceHomeScreen renders workspace and switches tabs',
      (WidgetTester tester) async {
    final store = await _createTempStore();
    await tester.pumpWidget(
      MaterialApp(
        home: WorkspaceHomeScreen(workspaceStore: store),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Inspect or Reset workspace.json'), findsOneWidget);

    await tester.tap(find.text('Stage'));
    await tester.pumpAndSettle();
    expect(find.textContaining('AV Stage'), findsOneWidget);
  });
}
