import 'package:azie_avc/core/widgets/physics_formula_presets.dart';
import 'package:azie_avc/features/simulation_lab/simulation_lab_view.dart';
import 'package:azie_avc/features/text_to_pages/text_to_pages_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PhysicsFormulaPresets inserts formula and triggers Simulate This',
      (WidgetTester tester) async {
    final controller = TextEditingController();
    PhysicsFormulaPreset? simulated;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PhysicsFormulaPresets(
              controller: controller,
              onSimulatePreset: (preset) => simulated = preset,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('formula_preset_wave_speed')));
    await tester.pumpAndSettle();

    expect(controller.text, contains('v = f · λ'));
    expect(find.byKey(const ValueKey('simulate_this_formula_btn')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('simulate_this_formula_btn')));
    await tester.pumpAndSettle();

    expect(simulated, isNotNull);
    expect(simulated!.id, 'wave_speed');
  });

  testWidgets('SimulationLabView and TextToPagesView render cleanly on 360x800 phone',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SimulationLabView())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SimulationLabView), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TextToPagesView())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextToPagesView), findsOneWidget);
  });
}
