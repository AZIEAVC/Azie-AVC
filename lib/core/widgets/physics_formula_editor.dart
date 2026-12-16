import 'package:flutter/material.dart';
import 'package:azie_avc/core/widgets/physics_constant_chips.dart';
import 'package:azie_avc/core/widgets/physics_symbol_bar.dart';

class PhysicsFormulaEditor extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final int maxLines;

  const PhysicsFormulaEditor({
    super.key,
    this.controller,
    this.hintText = 'Write a formula or physics problem...',
    this.maxLines = 3,
  });

  @override
  State<PhysicsFormulaEditor> createState() => _PhysicsFormulaEditorState();
}

class _PhysicsFormulaEditorState extends State<PhysicsFormulaEditor> {
  late final TextEditingController _controller;
  late final bool _ownsController;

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
