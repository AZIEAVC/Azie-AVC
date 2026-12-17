import '../../core/widgets/physics_formula_presets.dart';
import 'dart:math' as math;
import 'package:azie_avc/core/widgets/physics_formula_editor.dart';
import 'package:flutter/material.dart';

class SimulationPreset {
  final String id;
  final String label;
  final String subtitle;
  final double amplitude;
  final double frequency;
  final double damping;
  final double phaseOffset;
  final double secondaryWaveWeight;
  final double scrubFraction;

  const SimulationPreset({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.amplitude,
    required this.frequency,
    required this.damping,
    this.phaseOffset = 0.0,
    this.secondaryWaveWeight = 0.0,
    this.scrubFraction = 1.0,
  });

  static const List<SimulationPreset> defaults = [
    SimulationPreset(
      id: 'steady_harmonic',
      label: 'Steady Harmonic',
      subtitle: 'Undamped sinusoidal oscillation with constant energy',
      amplitude: 22.0,
      frequency: 1.5,
      damping: 0.0,
      phaseOffset: 0.0,
      secondaryWaveWeight: 0.0,
      scrubFraction: 1.0,
    ),
    SimulationPreset(
      id: 'damped_oscillator',
      label: 'Damped Oscillator',
      subtitle: 'Exponentially decaying envelope due to resistive damping',
      amplitude: 28.0,
      frequency: 2.0,
      damping: 0.28,
      phaseOffset: 0.2,
      secondaryWaveWeight: 0.0,
      scrubFraction: 1.0,
    ),
    SimulationPreset(
      id: 'pendulum_wave',
      label: 'Pendulum Wave',
      subtitle: 'Coupled multi-frequency wave interference pattern',
      amplitude: 24.0,
      frequency: 1.35,
      damping: 0.05,
      phaseOffset: 0.65,
      secondaryWaveWeight: 0.45,
      scrubFraction: 1.0,
    ),
  ];

  static SimulationPreset byId(String id) {
    return defaults.firstWhere(
      (p) => p.id == id,
      orElse: () => defaults.first,
    );
  }
}

class SimulationLabView extends StatefulWidget {
  final String title;
  final Map<String, dynamic>? initialState;
  final ValueChanged<Map<String, dynamic>>? onStateChanged;

  const SimulationLabView({
    super.key,
    this.title = 'Simulation Lab — Trend Analysis',
    this.initialState,
    this.onStateChanged,
  });

  @override
  State<SimulationLabView> createState() => _SimulationLabViewState();
}

class _SimulationLabViewState extends State<SimulationLabView> {
  String _presetId = 'steady_harmonic';
  double _amplitude = 22.0;
  double _frequency = 1.5;
  double _damping = 0.0;
  double _phaseOffset = 0.0;
  double _secondaryWaveWeight = 0.0;
  double _scrubFraction = 1.0;
  late final TextEditingController _formulaController;

  @override
  void initState() {
    super.initState();
    final state = widget.initialState;
    String initialFormula = '';
    if (state != null) {
      _presetId = (state['presetId'] as String?) ?? 'steady_harmonic';
      final fallback = SimulationPreset.byId(_presetId);

      _amplitude =
          ((state['amplitude'] as num?)?.toDouble() ?? fallback.amplitude)
              .clamp(2.0, 40.0);
      _frequency =
          ((state['frequency'] as num?)?.toDouble() ?? fallback.frequency)
              .clamp(0.2, 5.0);
      _damping = ((state['damping'] as num?)?.toDouble() ?? fallback.damping)
          .clamp(0.0, 0.8);
      _phaseOffset =
          ((state['phaseOffset'] as num?)?.toDouble() ?? fallback.phaseOffset)
              .clamp(0.0, math.pi * 2);
      _secondaryWaveWeight =
          ((state['secondaryWaveWeight'] as num?)?.toDouble() ??
                  fallback.secondaryWaveWeight)
              .clamp(0.0, 1.0);
      _scrubFraction = ((state['scrubFraction'] as num?)?.toDouble() ??
              fallback.scrubFraction)
          .clamp(0.1, 1.0);
      initialFormula = (state['formula'] as String?) ?? '';
    }
    _formulaController = TextEditingController(text: initialFormula);
    _formulaController.addListener(_emitState);
  }

  @override
  void dispose() {
    _formulaController.removeListener(_emitState);
    _formulaController.dispose();
    super.dispose();
  }

  void _applyPreset(SimulationPreset preset) {
    setState(() {
      _presetId = preset.id;
      _amplitude = preset.amplitude;
      _frequency = preset.frequency;
      _damping = preset.damping;
      _phaseOffset = preset.phaseOffset;
      _secondaryWaveWeight = preset.secondaryWaveWeight;
      _scrubFraction = preset.scrubFraction;
    });
    _emitState();
  }

  void _emitState() {
    widget.onStateChanged?.call(<String, dynamic>{
      'presetId': _presetId,
      'amplitude': _amplitude,
      'frequency': _frequency,
      'damping': _damping,
      'phaseOffset': _phaseOffset,
      'secondaryWaveWeight': _secondaryWaveWeight,
      'scrubFraction': _scrubFraction,
      'formula': _formulaController.text,
    });
  }

  void _applyFormulaPreset(PhysicsFormulaPreset preset) {
    setState(() {
      if (preset.parameters.containsKey('frequency')) {
        _frequency = preset.parameters['frequency']!.clamp(0.2, 5.0);
      }
      if (preset.parameters.containsKey('amplitude')) {
        _amplitude = preset.parameters['amplitude']!.clamp(2.0, 40.0);
      }
    });
    _emitState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activePreset = SimulationPreset.byId(_presetId);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(widget.title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(activePreset.subtitle, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in SimulationPreset.defaults)
              ChoiceChip(
                label: Text(preset.label),
                selected: _presetId == preset.id,
                onSelected: (_) => _applyPreset(preset),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              height: 190,
              width: double.infinity,
              child: CustomPaint(
                painter: _SimulationWavePainter(
                  amplitude: _amplitude,
                  frequency: _frequency,
                  damping: _damping,
                  phaseOffset: _phaseOffset,
                  secondaryWaveWeight: _secondaryWaveWeight,
                  scrubFraction: _scrubFraction,
                  lineColor: theme.colorScheme.primary,
                  axisColor: theme.colorScheme.outline,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Parameters', style: theme.textTheme.titleMedium),
                Text('Amplitude: ${_amplitude.toStringAsFixed(1)}'),
                Slider(
                  value: _amplitude,
                  min: 2.0,
                  max: 40.0,
                  onChanged: (v) {
                    setState(() => _amplitude = v);
                    _emitState();
                  },
                ),
                Text('Frequency: ${_frequency.toStringAsFixed(2)} Hz'),
                Slider(
                  value: _frequency,
                  min: 0.2,
                  max: 5.0,
                  onChanged: (v) {
                    setState(() => _frequency = v);
                    _emitState();
                  },
                ),
                Text('Damping: ${_damping.toStringAsFixed(2)}'),
                Slider(
                  value: _damping,
                  min: 0.0,
                  max: 0.8,
                  onChanged: (v) {
                    setState(() => _damping = v);
                    _emitState();
                  },
                ),
                Text('Time Window: ${(_scrubFraction * 100).round()}%'),
                Slider(
                  value: _scrubFraction,
                  min: 0.1,
                  max: 1.0,
                  onChanged: (v) {
                    setState(() => _scrubFraction = v);
                    _emitState();
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Formula & Unit Notes', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                PhysicsFormulaEditor(
            onSimulateFormula: _applyFormulaPreset,
                  controller: _formulaController,
                  hintText: 'Enter wave or oscillator formula...',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SimulationWavePainter extends CustomPainter {
  final double amplitude;
  final double frequency;
  final double damping;
  final double phaseOffset;
  final double secondaryWaveWeight;
  final double scrubFraction;
  final Color lineColor;
  final Color axisColor;

  const _SimulationWavePainter({
    required this.amplitude,
    required this.frequency,
    required this.damping,
    required this.phaseOffset,
    required this.secondaryWaveWeight,
    required this.scrubFraction,
    required this.lineColor,
    required this.axisColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    canvas.drawLine(
      Offset(0, midY),
      Offset(size.width, midY),
      Paint()
        ..color = axisColor.withValues(alpha: 0.5)
        ..strokeWidth = 1.2,
    );

    final activeWidth = (size.width * scrubFraction).clamp(2.0, size.width);
    final points = <Offset>[];
    const steps = 120;
    for (var i = 0; i <= steps; i++) {
      final tNorm = i / steps;
      final x = tNorm * activeWidth;
      final t = tNorm * 4.0;
      final envelope = math.exp(-damping * t);
      final primary = math.sin(2 * math.pi * frequency * t + phaseOffset);
      final secondary =
          secondaryWaveWeight * math.sin(4 * math.pi * frequency * t);
      final yOffset = amplitude * envelope * (primary + secondary) * 1.4;
      points.add(Offset(x, (midY - yOffset).clamp(8.0, size.height - 8.0)));
    }

    if (points.length >= 2) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SimulationWavePainter oldDelegate) => true;
}
