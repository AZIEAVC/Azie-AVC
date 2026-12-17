import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:azie_avc/core/persistence/workspace_store.dart';

class SimulationPreset {
  const SimulationPreset({required this.id, required this.label, required this.amplitude, required this.frequency, required this.damping, required this.timeScale});
  final String id;
  final String label;
  final double amplitude;
  final double frequency;
  final double damping;
  final double timeScale;
}

const List<SimulationPreset> kSimulationPresets = [
  SimulationPreset(id: 'harmonic_oscillator', label: 'Harmonic Oscillator', amplitude: 20.0, frequency: 1.5, damping: 0.02, timeScale: 1.0),
  SimulationPreset(id: 'damped_pendulum', label: 'Damped Pendulum', amplitude: 30.0, frequency: 1.2, damping: 0.18, timeScale: 1.0),
  SimulationPreset(id: 'high_frequency_wave', label: 'High-Freq Wave', amplitude: 15.0, frequency: 4.0, damping: 0.05, timeScale: 0.5),
];

class SimulationLabPanel extends StatefulWidget {
  const SimulationLabPanel({super.key, required this.store, this.moduleKey = 'simulation_lab'});
  final WorkspaceStore store;
  final String moduleKey;
  @override State<SimulationLabPanel> createState() => _SimulationLabPanelState();
}

class _SimulationLabPanelState extends State<SimulationLabPanel> {
  String _preset = 'harmonic_oscillator';
  double _amplitude = 20.0;
  double _frequency = 1.5;
  double _damping = 0.05;
  double _timeScale = 1.0;
  bool _paused = false;
  bool _loading = true;

  @override void initState() { super.initState(); _loadSavedState(); }

  Future<void> _loadSavedState() async {
    final workspace = await widget.store.loadWorkspace();
    final rawModules = workspace['modules'];
    final mod = rawModules is Map ? rawModules[widget.moduleKey] : null;
    if (mod is Map && mounted) {
      setState(() {
        _preset = (mod['preset'] as String?) ?? 'harmonic_oscillator';
        _amplitude = ((mod['amplitude'] as num?) ?? 20.0).toDouble();
        _frequency = ((mod['frequency'] as num?) ?? 1.5).toDouble();
        _damping = ((mod['damping'] as num?) ?? 0.05).toDouble();
        _timeScale = ((mod['timeScale'] as num?) ?? 1.0).toDouble();
        _paused = (mod['paused'] as bool?) ?? false;
        _loading = false;
      });
    } else if (mounted) { setState(() => _loading = false); }
  }

  Future<void> _persist() async {
    final payload = Map<String, dynamic>.from({
      'preset': _preset, 'amplitude': _amplitude, 'frequency': _frequency,
      'damping': _damping, 'timeScale': _timeScale, 'paused': _paused,
    });
    await widget.store.updateModuleState(widget.moduleKey, payload);
  }

  void _applyPreset(SimulationPreset p) {
    setState(() { _preset = p.id; _amplitude = p.amplitude; _frequency = p.frequency; _damping = p.damping; _timeScale = p.timeScale; });
    _persist();
  }

  @override Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final omega = 2 * math.pi * _frequency;
    final period = _frequency > 0 ? 1 / _frequency : 0.0;
    final peakSpeed = _amplitude * omega;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Wrap(spacing: 8, runSpacing: 8, children: kSimulationPresets.map((p) => ChoiceChip(label: Text(p.label), selected: _preset == p.id, onSelected: (_) => _applyPreset(p))).toList()),
      const SizedBox(height: 12),
      SwitchListTile(title: const Text('Pause Simulation'), value: _paused, onChanged: (v) { setState(() => _paused = v); _persist(); }),
      _slider('Amplitude', _amplitude, 1.0, 60.0, (v) => setState(() => _amplitude = v), _persist),
      _slider('Frequency (Hz)', _frequency, 0.1, 8.0, (v) => setState(() => _frequency = v), _persist),
      _slider('Damping', _damping, 0.0, 1.0, (v) => setState(() => _damping = v), _persist),
      _slider('Time Scale', _timeScale, 0.1, 3.0, (v) => setState(() => _timeScale = v), _persist),
      const SizedBox(height: 12),
      Text('w = ${omega.toStringAsFixed(2)} rad/s  |  T = ${period.toStringAsFixed(2)} s  |  vmax = ${peakSpeed.toStringAsFixed(2)}'),
    ]);
  }

  Widget _slider(String label, double val, double min, double max, ValueChanged<double> onChg, VoidCallback onEnd) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('$label: ${val.toStringAsFixed(2)}'),
    Slider(value: val.clamp(min, max), min: min, max: max, onChanged: onChg, onChangeEnd: (_) => onEnd()),
  ]);
}
