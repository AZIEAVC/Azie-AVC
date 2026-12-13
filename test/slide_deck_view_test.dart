import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/features/slides/slide_deck_view.dart';

void main() {
  testWidgets('SlideDeckView navigates slides and toggles speaker notes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SlideDeckView(offlineMode: true),
        ),
      ),
    );

    expect(find.text('Standalone Shell & Data Boundaries'), findsOneWidget);
    expect(find.textContaining('Offline Cached'), findsOneWidget);
    expect(find.textContaining('Notes:'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Consent, Recording & Live Participation'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide speaker notes'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Notes:'), findsNothing);
  });
}
