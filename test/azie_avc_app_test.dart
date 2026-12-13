import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/main.dart';

void main() {
  testWidgets('AzieAvcApp switches between Workspace and Slide Deck tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AzieAvcApp());

    expect(find.text('Azie AVC Workspace Shell'), findsOneWidget);

    await tester.tap(find.text('Slide Deck'));
    await tester.pumpAndSettle();

    expect(find.text('Standalone Shell & Data Boundaries'), findsOneWidget);

    await tester.tap(find.text('Workspace'));
    await tester.pumpAndSettle();

    expect(find.text('Azie AVC Workspace Shell'), findsOneWidget);
  });
}
