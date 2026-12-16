import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/core/widgets/physics_symbol_bar.dart';

void main() {
  testWidgets(
    'PhysicsSymbolBar inserts symbol at cursor position and advances cursor',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'v = f');
      controller.selection = const TextSelection.collapsed(offset: 2);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                PhysicsSymbolBar(controller: controller),
                TextField(controller: controller),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.widgetWithText(ActionChip, 'λ'));
      await tester.pumpAndSettle();

      expect(controller.text, 'v λ= f');
      expect(controller.selection.baseOffset, 3);
      expect(controller.selection.extentOffset, 3);

      controller.dispose();
    },
  );
}
