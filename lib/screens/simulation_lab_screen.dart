import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/simulation_presets.dart';
import '../data/workspace_store.dart';

class SimulationLabScreen extends StatefulWidget {
  final WorkspaceStore store;
  final VoidCallback? onSaved;

  const SimulationLabScreen({
    super.key,
    required this.store,
    this.onSaved,
  });

  @override
  State<SimulationLabScreen> createState() => _SimulationLabScreenState();
}

class _SimulationLabScreenState extends State<SimulationLabScreen> {
  late SimulationPreset _activePreset;
  late Map<String, double> _values;
  String? _saveFeedback;

  @override
  void initState() {
    super.initState();
    final module = widget.store.snapshotModules()['simulation_lab'] ??
        const <String, dynamic>{};
    final savedId = module['activePreset'] as String? ?? 'projectile_motion';
    _activePreset = SimulationPresetCatalog.byId(savedId);
    _values = _activePreset.defaultValues();

    final savedParams = module['parameters'];
    if (savedParams is Map) {
      for (final key in _values.keys.toList()) {
        final raw = savedParams[key];
        if (raw is num) {
          _values[key] = raw.toDouble().clamp(
                _parameterSpec(key).min,
                _parameterSpec(key).max,
              );
        }
      }
    }
  }

  SimulationParameterSpec _parameterSpec(String key) {
    return _activePreset.parameters.firstWhere((p) => p.key == key);
  }

  void _selectPreset(SimulationPreset preset) {
    setState(() {
      _activePreset = preset;
      _values = preset.defaultValues();
      _saveFeedback = null;
    });
  }

  void _saveToWorkspace() {
    widget.store.updateModule(
      'simulation_lab',
      _activePreset.toModulePatch(overrides: _values),
    );
    widget.onSaved?.call();
    setState(() {
      _saveFeedback =
          'Saved ${_activePreset.title} (${_activePreset.amharicTitle}) to WorkspaceStore.';
    });
  }

  double get _gravity => _values['gravity'] ?? 9.81;

  double get _projectileRange {
    final v0 = _values['v0'] ?? 24.0;
    final angleDeg = _values['angleDeg'] ?? 45.0;
    return SimulationPresetCatalog.projectileRangeMeters(
      v0: v0,
      angleDeg: angleDeg,
      gravity: _gravity,
    );
  }

  double get _projectileFlightTime {
    final v0 = _values['v0'] ?? 24.0;
    final angleRad = (_values['angleDeg'] ?? 45.0) * math.pi / 180.0;
    return (2.0 * v0 * math.sin(angleRad)) / _gravity;
  }

  double get _pendulumPeriod {
    final lengthM = _values['lengthM'] ?? 1.2;
    return SimulationPresetCatalog.pendulumPeriodSeconds(
      lengthM: lengthM,
      gravity: _gravity,
    );
  }

  double get _pendulumFrequency {
    final period = _pendulumPeriod;
    return period == 0 ? 0 : 1.0 / period;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulation Lab • የሲሙሌሽን ላብ'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Reset preset defaults',
            onPressed: () => _selectPreset(_activePreset),
            icon: const Icon(Icons.restart_alt),
          ),
          FilledButton.icon(
            onPressed: _saveToWorkspace,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: SimulationPresetCatalog.all.map((preset) {
                final selected = preset.id == _activePreset.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: selected,
                    label: Text('${preset.title} (${preset.gradeBand})'),
                    onSelected: (_) => _selectPreset(preset),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${_activePreset.title} — ${_activePreset.amharicTitle}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Formula: ${_activePreset.formulaSummary}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: CustomPaint(
                        painter: _PresetPreviewPainter(
                          presetId: _activePreset.id,
                          values: _values,
                          accentColor: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildReadoutsCard(theme),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Parameters', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ..._activePreset.parameters.map((spec) {
                    final current = _values[spec.key] ?? spec.defaultValue;
                    final unitSuffix = spec.unit.isEmpty ? '' : ' ${spec.unit}';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(spec.label),
                            Text(
                              '${current.toStringAsFixed(2)}$unitSuffix',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        Slider(
                          value: current.clamp(spec.min, spec.max),
                          min: spec.min,
                          max: spec.max,
                          onChanged: (next) {
                            setState(() {
                              _values[spec.key] = next;
                              _saveFeedback = null;
                            });
                          },
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
          if (_saveFeedback != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              _saveFeedback!,
              style: TextStyle(
                color: Colors.green.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReadoutsCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          children: <Widget>[
            _MetricTile(
              label: 'Projectile Range (R)',
              value: '${_projectileRange.toStringAsFixed(2)} m',
            ),
            _MetricTile(
              label: 'Flight Time (t)',
              value: '${_projectileFlightTime.toStringAsFixed(2)} s',
            ),
            _MetricTile(
              label: 'Pendulum Period (T)',
              value: '${_pendulumPeriod.toStringAsFixed(3)} s',
            ),
            _MetricTile(
              label: 'Pendulum Freq (f)',
              value: '${_pendulumFrequency.toStringAsFixed(3)} Hz',
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;

  const _MetricTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

class _PresetPreviewPainter extends CustomPainter {
  final String presetId;
  final Map<String, double> values;
  final Color accentColor;

  const _PresetPreviewPainter({
    required this.presetId,
    required this.values,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final baselineY = size.height - 24;
    final groundPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.35)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(12, baselineY), Offset(size.width - 12, baselineY), groundPaint);

    final curvePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    if (presetId == 'shm_pendulum') {
      final pivot = Offset(size.width / 2, 18);
      final lengthPx = ((values['lengthM'] ?? 1.2) / 5.0) * (size.height - 56) + 32;
      final ampRad = (values['amplitudeDeg'] ?? 10.0) * math.pi / 180.0;
      final bob = Offset(
        pivot.dx + lengthPx * math.sin(ampRad),
        pivot.dy + lengthPx * math.cos(ampRad),
      );
      canvas.drawLine(pivot, bob, curvePaint);
      canvas.drawCircle(bob, 10, Paint()..color = accentColor);
      return;
    }

    final v0 = values['v0'] ?? 24.0;
    final angleRad = (values['angleDeg'] ?? 45.0) * math.pi / 180.0;
    final g = (values['gravity'] ?? 9.81).clamp(1.6, 25.0);
    final flightTime = (2.0 * v0 * math.sin(angleRad)) / g;
    final rangeM = math.max(1.0, v0 * math.cos(angleRad) * flightTime);
    final maxHM = math.max(1.0, (v0 * v0 * math.pow(math.sin(angleRad), 2)) / (2 * g));

    final path = Path();
    const steps = 40;
    for (int i = 0; i <= steps; i++) {
      final t = flightTime * (i / steps);
      final xM = v0 * math.cos(angleRad) * t;
      final yM = v0 * math.sin(angleRad) * t - 0.5 * g * t * t;
      final px = 18 + (xM / rangeM) * (size.width - 36);
      final py = baselineY - (yM / maxHM) * (baselineY - 24);
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(path, curvePaint);
  }

  @override
  bool shouldRepaint(covariant _PresetPreviewPainter oldDelegate) {
    return oldDelegate.presetId != presetId ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.values.toString() != values.toString();
  }
}
