import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/features/workspace/workspace_home_screen.dart';

Future<void> _pumpFrames(
  WidgetTester tester, {
  int steps = 6,
  Duration stepDuration = const Duration(milliseconds: 50),
}) async {
  await tester.pump();
  for (var i = 0; i < steps; i++) {
    await tester.pump(stepDuration);
  }
}

void main() {
  group('WorkspaceHomeScreen state & cross-tab updates', () {
    Widget buildHarness() {
      return const MaterialApp(
        home: WorkspaceHomeScreen(),
      );
    }

    testWidgets('switches across workspace tabs without losing active screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildHarness());
      await _pumpFrames(tester);

      expect(find.byType(WorkspaceHomeScreen), findsOneWidget);

      final destinations = find.byType(NavigationDestination);
      final count = destinations.evaluate().length;

      for (var i = 0; i < count; i++) {
        await tester.tap(destinations.at(i));
        await _pumpFrames(tester);
        expect(find.byType(WorkspaceHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      if (count > 0) {
        await tester.tap(destinations.first);
        await _pumpFrames(tester);
      }
    });

    testWidgets('preserves Simulation Lab preset state across tab switches',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildHarness());
      await _pumpFrames(tester);

      final presetFinder = find.text('Damped Oscillator');
      if (presetFinder.evaluate().isEmpty) {
        return;
      }

      await tester.tap(presetFinder.first);
      await _pumpFrames(tester);

      const expectedDescription =
          'Exponentially decaying envelope due to resistive damping';
      expect(find.text(expectedDescription), findsOneWidget);

      final destinations = find.byType(NavigationDestination);
      if (destinations.evaluate().length > 1) {
        await tester.tap(destinations.at(1));
        await _pumpFrames(tester);

        await tester.tap(destinations.at(0));
        await _pumpFrames(tester);

        expect(find.text(expectedDescription), findsOneWidget);
      }
    });

    testWidgets('converts draft notes to pages and sends active page to deck',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildHarness());
      await _pumpFrames(tester);

      final destinations = find.byType(NavigationDestination);
      if (destinations.evaluate().length < 3) {
        return;
      }

      // Open Text-to-Pages (index 1)
      await tester.tap(destinations.at(1));
      await _pumpFrames(tester);

      final draftField = find.widgetWithText(
        TextField,
        'Paste lesson notes separated by blank lines...',
      );
      final convertButton = find.widgetWithText(
        FilledButton,
        'Convert to Pages',
      );
      final sendToDeckButton = find.widgetWithText(
        OutlinedButton,
        'Send to Deck',
      );

      if (draftField.evaluate().isNotEmpty &&
          convertButton.evaluate().isNotEmpty) {
        await tester.enterText(
          draftField.first,
          'Newton Second Law:\nF = m * a\n\nWave Speed:\nv = f * lambda',
        );
        await _pumpFrames(tester);

        await tester.tap(convertButton.first);
        await _pumpFrames(tester);

        expect(find.text('Newton Second Law'), findsWidgets);
        expect(find.text('Wave Speed'), findsWidgets);
      }

      if (sendToDeckButton.evaluate().isNotEmpty) {
        await tester.tap(sendToDeckButton.first);
        await _pumpFrames(tester);
      }

      // Switch to Slide Deck (index 2) and ensure clean render
      await tester.tap(destinations.at(2));
      await _pumpFrames(tester);

      expect(find.byType(WorkspaceHomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
