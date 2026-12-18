import 'package:azie_avc/data/physics_simulation_lab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhysicsSimulationLab', () {
    test('loads presets and advances kinematics calculations deterministically', () {
      final preset = PhysicsSimulationLabCatalog.presets.first;
      var state = PhysicsSimulationState.fromPreset(preset);

      for (var i = 0; i < 20; i++) {
        state = state.step(dt: 0.1);
      }

      expect(state.timeSeconds, closeTo(2.0, 1e-9));
      final readout = PhysicsSimulationCalculator.computeReadout(state);
      expect(readout.primaryValue, closeTo(7.0, 1e-9));
      expect(readout.secondaryValue, closeTo(5.0, 1e-9));
      expect(readout.primaryUnit, 'm');
      expect(readout.secondaryUnit, 'm/s');
    });

    test('computes damped oscillator decay and round-trips state via JSON', () {
      final oscPreset = PhysicsSimulationLabCatalog.presets[2];
      final initial = PhysicsSimulationState.fromPreset(oscPreset).copyWith(
        timeSeconds: 1.0,
        isRunning: true,
      );

      final encoded = initial.toJson();
      final decoded = PhysicsSimulationState.fromJson(encoded);

      expect(decoded.presetId, oscPreset.id);
      expect(decoded.topic, PhysicsTopic.oscillations);
      expect(decoded.timeSeconds, closeTo(1.0, 1e-9));
      expect(decoded.isRunning, isTrue);

      final r0 = PhysicsSimulationCalculator.computeReadout(
        PhysicsSimulationState.fromPreset(oscPreset),
      );
      final rLater = PhysicsSimulationCalculator.computeReadout(decoded);
      expect(rLater.energyValue, lessThan(r0.energyValue));
    });

    test('computes wave speed v = f * lambda', () {
      final wavePreset = PhysicsSimulationLabCatalog.presets[3];
      final state = PhysicsSimulationState.fromPreset(wavePreset);
      final readout = PhysicsSimulationCalculator.computeReadout(state);
      expect(readout.secondaryValue, closeTo(2.0, 1e-9));
    });
  });
}
