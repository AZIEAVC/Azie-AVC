import 'package:flutter/material.dart';

class PhysicsFormulaPreset {
  const PhysicsFormulaPreset({
    required this.id,
    required this.category,
    required this.label,
    required this.formula,
    required this.simulationPreset,
    this.parameters = const <String, double>{},
  });

  final String id;
  final String category;
  final String label;
  final String formula;
  final String simulationPreset;
  final Map<String, double> parameters;
}

const List<PhysicsFormulaPreset> kPhysicsFormulaPresets = <PhysicsFormulaPreset>[
  PhysicsFormulaPreset(
    id: 'newton_second',
    category: 'Mechanics',
    label: 'Newton 2nd Law',
    formula: 'F_net = m · a',
    simulationPreset: 'Uniform Acceleration',
    parameters: <String, double>{'acceleration': 4.5, 'amplitude': 1.2},
  ),
  PhysicsFormulaPreset(
    id: 'kinematics_v',
    category: 'Mechanics',
    label: 'Velocity-Time',
    formula: 'v = v₀ + a · t',
    simulationPreset: 'Uniform Acceleration',
    parameters: <String, double>{'velocity': 6.0, 'acceleration': 2.5},
  ),
  PhysicsFormulaPreset(
    id: 'wave_speed',
    category: 'Waves',
    label: 'Wave Speed',
    formula: 'v = f · λ',
    simulationPreset: 'Transverse Wave',
    parameters: <String, double>{'frequency': 2.5, 'amplitude': 1.5},
  ),
  PhysicsFormulaPreset(
    id: 'shm_period',
    category: 'Waves',
    label: 'SHM Period',
    formula: 'T = 2π √(m / k)',
    simulationPreset: 'Harmonic Oscillator',
    parameters: <String, double>{'frequency': 1.8, 'amplitude': 1.8},
  ),
  PhysicsFormulaPreset(
    id: 'ohms_law',
    category: 'Electricity',
    label: "Ohm's Law",
    formula: 'V = I · R',
    simulationPreset: 'Signal Carrier',
    parameters: <String, double>{'frequency': 3.0, 'amplitude': 1.0},
  ),
  PhysicsFormulaPreset(
    id: 'ideal_gas',
    category: 'Thermo',
    label: 'Ideal Gas Law',
    formula: 'P · V = n · R · T',
    simulationPreset: 'Thermal Oscillation',
    parameters: <String, double>{'frequency': 1.2, 'amplitude': 2.0},
  ),
];

class PhysicsFormulaPresets extends StatefulWidget {
  const PhysicsFormulaPresets({
    super.key,
    required this.controller,
    this.onPresetSelected,
    this.onSimulatePreset,
  });

  final TextEditingController controller;
  final ValueChanged<PhysicsFormulaPreset>? onPresetSelected;
  final ValueChanged<PhysicsFormulaPreset>? onSimulatePreset;

  @override
  State<PhysicsFormulaPresets> createState() => _PhysicsFormulaPresetsState();
}

class _PhysicsFormulaPresetsState extends State<PhysicsFormulaPresets> {
  String _selectedCategory = 'All';
  PhysicsFormulaPreset? _activePreset;

  List<String> get _categories {
    final seen = <String>['All'];
    for (final item in kPhysicsFormulaPresets) {
      if (!seen.contains(item.category)) {
        seen.add(item.category);
      }
    }
    return seen;
  }

  List<PhysicsFormulaPreset> get _filteredPresets {
    if (_selectedCategory == 'All') return kPhysicsFormulaPresets;
    return kPhysicsFormulaPresets
        .where((p) => p.category == _selectedCategory)
        .toList();
  }

  void _insertFormula(PhysicsFormulaPreset preset) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    final insert = preset.formula;
    if (selection.isValid && selection.start >= 0 && selection.end >= 0) {
      final updated = text.replaceRange(selection.start, selection.end, insert);
      widget.controller.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: selection.start + insert.length),
      );
    } else {
      final prefix = text.isEmpty || text.endsWith('\n') ? '' : '\n';
      final updated = '$text$prefix$insert';
      widget.controller.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: updated.length),
      );
    }
    setState(() => _activePreset = preset);
    widget.onPresetSelected?.call(preset);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((cat) {
              final selected = cat == _selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _filteredPresets.map((preset) {
            return ActionChip(
              key: ValueKey('formula_preset_${preset.id}'),
              avatar: const Icon(Icons.functions, size: 16),
              label: Text('${preset.label}: ${preset.formula}'),
              onPressed: () => _insertFormula(preset),
            );
          }).toList(),
        ),
        if (_activePreset != null && widget.onSimulatePreset != null) ...<Widget>[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Ready to simulate: ${_activePreset!.formula} (${_activePreset!.simulationPreset})',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('simulate_this_formula_btn'),
                  onPressed: () => widget.onSimulatePreset!(_activePreset!),
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Simulate This'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
