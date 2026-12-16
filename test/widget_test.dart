import 'dart:math' as math;

import 'package:azie_avc/core/physics/unit_converter.dart';
import 'package:azie_avc/core/widgets/physics_constant_chips.dart';
import 'package:azie_avc/core/widgets/physics_formula_editor.dart';
import 'package:azie_avc/core/widgets/physics_symbol_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:azie_avc/core/widgets/physics_unit_converter_bar.dart';

void main() {
  group('PhysicsUnitConverter', () {
    test('converts velocity, energy, angle, and temperature accurately', () {
      expect(
        PhysicsUnitConverter.metersPerSecondToKmPerHour(10),
        closeTo(36.0, 1e-9),
      );
      expect(
        PhysicsUnitConverter.kmPerHourToMetersPerSecond(72),
        closeTo(20.0, 1e-9),
      );
      expect(
        PhysicsUnitConverter.electronVoltsToJoules(1),
        closeTo(1.602176634e-19, 1e-28),
      );
      expect(
        PhysicsUnitConverter.joulesToElectronVolts(1.602176634e-19),
        closeTo(1.0, 1e-9),
      );
      expect(
        PhysicsUnitConverter.degreesToRadians(180),
        closeTo(math.pi, 1e-9),
      );
      expect(
        PhysicsUnitConverter.radiansToDegrees(math.pi / 2),
        closeTo(90.0, 1e-9),
      );
      expect(
        PhysicsUnitConverter.celsiusToKelvin(25),
        closeTo(298.15, 1e-9),
      );
      expect(
        PhysicsUnitConverter.kelvinToCelsius(273.15),
        closeTo(0.0, 1e-9),
      );
    });
  });

  group('Physics widgets', () {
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

    testWidgets(
      'PhysicsConstantChips inserts formatted constant into controller',
      (WidgetTester tester) async {
        final controller = TextEditingController(text: 'F = m * ');
        controller.selection =
            TextSelection.collapsed(offset: controller.text.length);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PhysicsConstantChips(controller: controller),
            ),
          ),
        );

        await tester.tap(find.widgetWithText(ActionChip, 'g (m/s²)'));
        await tester.pumpAndSettle();

        expect(controller.text, 'F = m * g = 9.81 m/s²');
        controller.dispose();
      },
    );

    testWidgets(
      'PhysicsFormulaEditor supports inserting symbols into its text field',
      (WidgetTester tester) async {
        final controller = TextEditingController();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PhysicsFormulaEditor(controller: controller),
            ),
          ),
        );

        await tester.tap(find.widgetWithText(ActionChip, 'Δ'));
        await tester.pumpAndSettle();

        expect(controller.text, 'Δ');
        controller.dispose();
      },
    );

    testWidgets(
      'PhysicsUnitConverterBar converts input and inserts into controller',
      (WidgetTester tester) async {
        final target = TextEditingController(text: 'v = ');
        target.selection = const TextSelection.collapsed(offset: 4);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  PhysicsUnitConverterBar(targetController: target),
                  TextField(controller: target),
                ],
              ),
            ),
          ),
        );

        await tester.enterText(find.byType(TextField).first, '10');
        await tester.pumpAndSettle();

        expect(find.text('= 36 km/h'), findsOneWidget);

        await tester.tap(find.widgetWithText(FilledButton, 'Insert'));
        await tester.pumpAndSettle();

        expect(target.text, 'v = 36 km/h');
        target.dispose();
      },
    );

    testWidgets(
      'PhysicsFormulaEditor inserts converted value from unit converter bar',
      (WidgetTester tester) async {
        final controller = TextEditingController(text: 'v = ');
        controller.selection = const TextSelection.collapsed(offset: 4);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PhysicsFormulaEditor(controller: controller),
            ),
          ),
        );

        await tester.enterText(find.byType(TextField).first, '10');
        await tester.pumpAndSettle();

        expect(find.text('= 36 km/h'), findsOneWidget);

        await tester.tap(find.widgetWithText(FilledButton, 'Insert'));
        await tester.pumpAndSettle();

        expect(controller.text, 'v = 36 km/h');
        controller.dispose();
      },
    );
  });
}
