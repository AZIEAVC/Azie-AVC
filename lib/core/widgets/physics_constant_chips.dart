import 'package:flutter/material.dart';
import 'package:azie_avc/core/physics/physics_constants.dart';

class PhysicsConstantChips extends StatelessWidget {
  final TextEditingController controller;
  final bool insertFormattedValue;
  final VoidCallback? onInserted;

  const PhysicsConstantChips({
    super.key,
    required this.controller,
    this.insertFormattedValue = true,
    this.onInserted,
  });

  void _insertConstant(PhysicsConstant constant) {
    final insertion = insertFormattedValue ? constant.formatted : constant.symbol;
    final text = controller.text;
    final selection = controller.selection;

    final start = selection.isValid && selection.start >= 0
        ? selection.start
        : text.length;
    final end = selection.isValid && selection.end >= 0
        ? selection.end
        : text.length;

    final safeStart = start.clamp(0, text.length);
    final safeEnd = end.clamp(safeStart, text.length);

    controller.value = TextEditingValue(
      text: text.replaceRange(safeStart, safeEnd, insertion),
      selection: TextSelection.collapsed(offset: safeStart + insertion.length),
    );

    onInserted?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        itemCount: PhysicsConstants.all.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final constant = PhysicsConstants.all[index];
          return ActionChip(
            label: Text('${constant.symbol} (${constant.unit})'),
            tooltip: '${constant.name}: ${constant.formatted}',
            visualDensity: VisualDensity.compact,
            onPressed: () => _insertConstant(constant),
          );
        },
      ),
    );
  }
}
