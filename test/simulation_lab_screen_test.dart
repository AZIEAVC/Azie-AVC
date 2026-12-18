import 'package:azie_avc/data/workspace_store.dart';
import 'package:azie_avc/screens/simulation_lab_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders SimulationLabScreen with live projectile and pendulum readouts',
      (WidgetTester tester) async {
    final store = WorkspaceStore(workspaceId: 'bd-sbs-lab');

    await tester.pumpWidget(
      MaterialApp(
        home: SimulationLabScreen(store: store),
      ),
    );

    expect(find.textContaining('Projectile Motion'), findsWidgets);
    expect(find.text('Projectile Range (R)'), findsOneWidget);
    expect(find.text('Pendulum Period (T)'), findsOneWidget);

    await tester.tap(find.textContaining('Simple Pendulum (SHM)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Simple Pendulum (SHM)'), findsWidgets);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(store.snapshotModules()['simulation_lab']?['activePreset'], 'shm_pendulum');
  });
}
