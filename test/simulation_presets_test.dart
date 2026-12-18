import 'package:azie_avc/data/simulation_presets.dart';
import 'package:azie_avc/data/workspace_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog contains 5 physics presets with valid defaults', () {
    expect(SimulationPresetCatalog.all.length, 5);
    for (final preset in SimulationPresetCatalog.all) {
      final defaults = preset.defaultValues();
      expect(defaults.isNotEmpty, true);
      for (final spec in preset.parameters) {
        expect(spec.defaultValue >= spec.min && spec.defaultValue <= spec.max, true);
      }
    }
  });

  test('computes projectile range and pendulum period accurately', () {
    final range = SimulationPresetCatalog.projectileRangeMeters(
      v0: 20,
      angleDeg: 45,
      gravity: 10,
    );
    expect(range, closeTo(40.0, 1e-6));

    final period = SimulationPresetCatalog.pendulumPeriodSeconds(
      lengthM: 1.0,
      gravity: 9.81,
    );
    expect(period, closeTo(2.006, 0.01));
  });

  test('applies preset patch into WorkspaceStore simulation_lab module', () {
    final store = WorkspaceStore(workspaceId: 'bd-sbs-physics');
    final preset = SimulationPresetCatalog.byId('inclined_plane');
    store.updateModule(
      'simulation_lab',
      preset.toModulePatch(overrides: <String, double>{'inclineDeg': 25}),
    );

    final lab = store.snapshotModules()['simulation_lab']!;
    expect(lab['activePreset'], 'inclined_plane');
    expect((lab['parameters'] as Map)['inclineDeg'], 25);
  });
}
