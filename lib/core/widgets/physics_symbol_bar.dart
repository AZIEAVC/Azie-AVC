import 'package:flutter/material.dart';

class PhysicsSymbolBar extends StatelessWidget {
  final TextEditingController controller;
  final List<String> symbols;
  final VoidCallback? onInserted;

  static const List<String> defaultSymbols = [
    'Δ',
    'θ',
    'λ',
    'μ',
    'ω',
    'α',
    'β',
    'π',
    'Ω',
    '→',
    '²',
    '³',
    '√',
    '×',
    '·',
  ];

  const PhysicsSymbolBar({
    super.key,
    required this.controller,
    this.symbols = defaultSymbols,
    this.onInserted,
  });

  void _insertSymbol(BuildContext context, String symbol) {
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

    final updatedText = text.replaceRange(safeStart, safeEnd, symbol);
    final nextOffset = safeStart + symbol.length;

    controller.value = TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(offset: nextOffset),
    );

    onInserted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        itemCount: symbols.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final symbol = symbols[index];
          return ActionChip(
            label: Text(
              symbol,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            visualDensity: VisualDensity.compact,
            onPressed: () => _insertSymbol(context, symbol),
          );
        },
      ),
    );
  }
}
