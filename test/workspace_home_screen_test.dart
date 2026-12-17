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

    testWidgets(
      'preserves title, body, and visual block metadata when sending page to Slide Deck',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildHarness());
        await _pumpFrames(tester);

        final destinations = find.byType(NavigationDestination);
        if (destinations.evaluate().length < 3) {
          return;
        }

        // 1. Open Text-to-Pages tab (index 1)
        await tester.tap(destinations.at(1));
        await _pumpFrames(tester);

        const pageTitle = 'Free-Body Forces';
        const bodyFormula = 'F_net = m * a';
        const bodyDetail = 'Normal force balances gravity on a flat track';
        const visualLabel = 'Free-Body Diagram';

        final textFields = find.byType(TextField);
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(0), pageTitle);
          await tester.enterText(textFields.at(1), '$bodyFormula\n$bodyDetail');
          await _pumpFrames(tester);
        } else if (textFields.evaluate().isNotEmpty) {
          await tester.enterText(
            textFields.first,
            '$pageTitle:\n$bodyFormula\n$bodyDetail',
          );
          await _pumpFrames(tester);
        }

        final convertButton = find.widgetWithText(FilledButton, 'Convert to Pages');
        if (convertButton.evaluate().isNotEmpty) {
          await tester.tap(convertButton.first);
          await _pumpFrames(tester);
        }

        // Select a visual block / diagram chip if present on Text-to-Pages
        final visualChip = find.textContaining(visualLabel);
        if (visualChip.evaluate().isNotEmpty) {
          await tester.tap(visualChip.first);
          await _pumpFrames(tester);
        }

        // 2. Send active page to Slide Deck
        final sendOutlined = find.widgetWithText(OutlinedButton, 'Send to Deck');
        final sendFilled = find.widgetWithText(FilledButton, 'Send to Deck');
        final sendText = find.text('Send to Deck');

        if (sendOutlined.evaluate().isNotEmpty) {
          await tester.tap(sendOutlined.first);
          await _pumpFrames(tester);
        } else if (sendFilled.evaluate().isNotEmpty) {
          await tester.tap(sendFilled.first);
          await _pumpFrames(tester);
        } else if (sendText.evaluate().isNotEmpty) {
          await tester.tap(sendText.first);
          await _pumpFrames(tester);
        }

        // 3. Switch to Slide Deck tab (index 2) and verify title, body & visual metadata
        await tester.tap(destinations.at(2));
        await _pumpFrames(tester);

        expect(find.byType(WorkspaceHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(find.textContaining(pageTitle), findsWidgets);
        expect(find.textContaining(bodyFormula), findsWidgets);

        final hasVisualTag = find.textContaining('Visual Block').evaluate().isNotEmpty;
        final hasVisualLabel = find.textContaining(visualLabel).evaluate().isNotEmpty;
        expect(
          hasVisualTag || hasVisualLabel,
          isTrue,
          reason: 'Expected visual block metadata or diagram label on the transferred slide',
        );
      },
    );
  });
}
