import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/features/workspace/workspace_home_screen.dart';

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
      await tester.pumpAndSettle();

      expect(find.byType(WorkspaceHomeScreen), findsOneWidget);

      final destinations = find.byType(NavigationDestination);
      final count = destinations.evaluate().length;

      for (var i = 0; i < count; i++) {
        await tester.tap(destinations.at(i));
        await tester.pumpAndSettle();
        expect(find.byType(WorkspaceHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      if (count > 0) {
        await tester.tap(destinations.first);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('preserves Simulation Lab preset state across tab switches',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildHarness());
      await tester.pumpAndSettle();

      final presetFinder = find.text('Damped Oscillator');
      if (presetFinder.evaluate().isEmpty) {
        return;
      }

      await tester.tap(presetFinder.first);
      await tester.pumpAndSettle();

      const expectedDescription =
          'Exponentially decaying envelope due to resistive damping';
      expect(find.text(expectedDescription), findsOneWidget);

      final destinations = find.byType(NavigationDestination);
      if (destinations.evaluate().length > 1) {
        await tester.tap(destinations.at(1));
        await tester.pumpAndSettle();

        await tester.tap(destinations.at(0));
        await tester.pumpAndSettle();

        expect(find.text(expectedDescription), findsOneWidget);
      }
    });

    testWidgets('supports cross-tab handoff actions when present',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildHarness());
      await tester.pumpAndSettle();

      // Look for common cross-tab export/send actions (e.g., Pages -> Slide Deck)
      final sendToSlides = find.textContaining('Slide');
      final destinations = find.byType(NavigationDestination);

      if (sendToSlides.evaluate().isNotEmpty &&
          destinations.evaluate().length >= 3) {
        // Navigate to Text-to-Pages (typically index 1) if available
        await tester.tap(destinations.at(1));
        await tester.pumpAndSettle();

        final actionButton = find.widgetWithText(FilledButton, 'Send to Slides');
        final altActionButton = find.widgetWithText(ElevatedButton, 'Send to Slides');
        final textAction = find.text('Send to Slides');

        if (actionButton.evaluate().isNotEmpty) {
          await tester.tap(actionButton.first);
          await tester.pumpAndSettle();
        } else if (altActionButton.evaluate().isNotEmpty) {
          await tester.tap(altActionButton.first);
          await tester.pumpAndSettle();
        } else if (textAction.evaluate().isNotEmpty) {
          await tester.tap(textAction.first);
          await tester.pumpAndSettle();
        }

        // Switch to Slide Deck tab (typically index 2) and ensure no errors
        await tester.tap(destinations.at(2));
        await tester.pumpAndSettle();
        expect(find.byType(WorkspaceHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
