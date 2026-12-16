import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/features/text_to_pages/text_to_pages_view.dart';

void main() {
  testWidgets('TextToPagesView renders and converts draft into study pages',
      (WidgetTester tester) async {
    <Map<String, dynamic>> latestState = {};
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
}
