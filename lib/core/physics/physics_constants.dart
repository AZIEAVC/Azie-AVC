class PhysicsConstant {
  final String symbol;
  final String name;
  final double value;
  final String unit;

  const PhysicsConstant({
    required this.symbol,
    required this.name,
    required this.value,
    required this.unit,
  });

  String get formatted => '$symbol = $value $unit';
}

class PhysicsConstants {
  PhysicsConstants._();

  static const List<PhysicsConstant> all = [
    PhysicsConstant(
      symbol: 'g',
      name: 'Standard gravity',
      value: 9.81,
      unit: 'm/s²',
    ),
    PhysicsConstant(
      symbol: 'c',
      name: 'Speed of light in vacuum',
      value: 299792458,
      unit: 'm/s',
    ),
    PhysicsConstant(
      symbol: 'h',
      name: 'Planck constant',
      value: 6.62607015e-34,
      unit: 'J·s',
    ),
    PhysicsConstant(
      symbol: 'k',
      name: 'Coulomb constant',
      value: 8.9875517923e9,
      unit: 'N·m²/C²',
    ),
    PhysicsConstant(
      symbol: 'e',
      name: 'Elementary charge',
      value: 1.602176634e-19,
      unit: 'C',
    ),
    PhysicsConstant(
      symbol: 'R',
      name: 'Molar gas constant',
      value: 8.314462618,
      unit: 'J/(mol·K)',
    ),
  ];
}
