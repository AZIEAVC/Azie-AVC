import 'package:azie_avc/core/physics/unit_converter.dart';
import 'package:flutter/material.dart';

enum PhysicsConversionMode {
  mpsToKph('m/s -> km/h', 'km/h'),
  kphToMps('km/h -> m/s', 'm/s'),
  jToEv('J -> eV', 'eV'),
  evToJ('eV -> J', 'J'),
  degToRad('deg -> rad', 'rad'),
  radToDeg('rad -> deg', 'deg'),
  cToK('°C -> K', 'K'),
  kToC('K -> °C', '°C');

  final String label;
  final String outputUnit;

  const PhysicsConversionMode(this.label, this.outputUnit);

  double convert(double input) {
    switch (this) {
      case PhysicsConversionMode.mpsToKph:
        return PhysicsUnitConverter.metersPerSecondToKmPerHour(input);
      case PhysicsConversionMode.kphToMps:
        return PhysicsUnitConverter.kmPerHourToMetersPerSecond(input);
      case PhysicsConversionMode.jToEv:
        return PhysicsUnitConverter.joulesToElectronVolts(input);
      case PhysicsConversionMode.evToJ:
        return PhysicsUnitConverter.electronVoltsToJoules(input);
      case PhysicsConversionMode.degToRad:
        return PhysicsUnitConverter.degreesToRadians(input);
      case PhysicsConversionMode.radToDeg:
        return PhysicsUnitConverter.radiansToDegrees(input);
      case PhysicsConversionMode.cToK:
        return PhysicsUnitConverter.celsiusToKelvin(input);
      case PhysicsConversionMode.kToC:
        return PhysicsUnitConverter.kelvinToCelsius(input);
    }
  }
}

class PhysicsUnitConverterBar extends StatefulWidget {
  final TextEditingController? targetController;
  final PhysicsConversionMode initialMode;

  const PhysicsUnitConverterBar({
    super.key,
    this.targetController,
    this.initialMode = PhysicsConversionMode.mpsToKph,
  });

  @override
  State<PhysicsUnitConverterBar> createState() => _PhysicsUnitConverterBarState();
}

class _PhysicsUnitConverterBarState extends State<PhysicsUnitConverterBar> {
  late PhysicsConversionMode _mode;
  final TextEditingController _inputController = TextEditingController();
  String _resultText = '--';

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _inputController.addListener(_recalculate);
  }

  @override
  void dispose() {
    _inputController.removeListener(_recalculate);
    _inputController.dispose();
    super.dispose();
  }

  void _recalculate() {
    final raw = _inputController.text.trim();
    final parsed = double.tryParse(raw);
    if (parsed == null) {
      setState(() => _resultText = '--');
      return;
    }
    final converted = _mode.convert(parsed);
    final formatted = converted.abs() < 1e-3 || converted.abs() >= 1e5
        ? converted.toStringAsExponential(4)
        : converted.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
    setState(() => _resultText = '$formatted ${_mode.outputUnit}');
  }

  void _insertResult() {
    final target = widget.targetController;
    if (target == null || _resultText == '--') return;
    final text = target.text;
    final selection = target.selection;
    final start = selection.isValid && selection.start >= 0
        ? selection.start
        : text.length;
    final end = selection.isValid && selection.end >= 0
        ? selection.end
        : text.length;
    final safeStart = start.clamp(0, text.length);
    final safeEnd = end.clamp(safeStart, text.length);

    target.value = TextEditingValue(
      text: text.replaceRange(safeStart, safeEnd, _resultText),
      selection: TextSelection.collapsed(offset: safeStart + _resultText.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DropdownButton<PhysicsConversionMode>(
              value: _mode,
              onChanged: (value) {
                if (value == null) return;
                setState(() => _mode = value);
                _recalculate();
              },
              items: PhysicsConversionMode.values
                  .map(
                    (mode) => DropdownMenuItem(
                      value: mode,
                      child: Text(mode.label),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(
              width: 110,
              child: TextField(
                controller: _inputController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: 'Value',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Text(
              '= $_resultText',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (widget.targetController != null)
              FilledButton.tonal(
                onPressed: _resultText == '--' ? null : _insertResult,
                child: const Text('Insert'),
              ),
          ],
        ),
      ),
    );
  }
}
