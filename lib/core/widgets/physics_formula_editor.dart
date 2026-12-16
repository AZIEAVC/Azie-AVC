import 'physics_formula_presets.dart';
import 'package:azie_avc/core/widgets/physics_constant_chips.dart';
import 'package:azie_avc/core/widgets/physics_symbol_bar.dart';
import 'package:azie_avc/core/widgets/physics_unit_converter_bar.dart';
import 'package:flutter/material.dart';

class PhysicsFormulaEditor extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final int maxLines;
  final bool showUnitConverter;
  final bool showFormulaPresets;
  final ValueChanged<PhysicsFormulaPreset>? onSimulateFormula;
  final PhysicsConversionMode initialConversionMode;

  const PhysicsFormulaEditor({
    super.key,
    this.controller,
    this.hintText = 'Enter physics formula...',
    this.maxLines = 3,
    this.showUnitConverter = true,
    this.showFormulaPresets = true,
    this.onSimulateFormula,
    this.initialConversionMode = PhysicsConversionMode.mpsToKph,
  });

  @override
  State<PhysicsFormulaEditor> createState() => _PhysicsFormulaEditorState();
}

class _PhysicsFormulaEditorState extends State<PhysicsFormulaEditor> {
  late TextEditingController _controller;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PhysicsSymbolBar(controller: _controller),
        PhysicsConstantChips(controller: _controller),
        if (widget.showFormulaPresets) ...[
          PhysicsFormulaPresets(
            controller: widget.controller,
            onSimulatePreset: widget.onSimulateFormula,
          ),
          const SizedBox(height: 8),
        ],
        if (widget.showUnitConverter)
          PhysicsUnitConverterBar(
            targetController: _controller,
            initialMode: widget.initialConversionMode,
          ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          maxLines: widget.maxLines,
          decoration: InputDecoration(
            hintText: widget.hintText,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
