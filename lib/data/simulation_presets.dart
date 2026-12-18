import 'dart:math' as math;

class SimulationParameterSpec {
  final String key;
  final String label;
  final String unit;
  final double min;
  final double max;
  final double defaultValue;

  const SimulationParameterSpec({
    required this.key,
    required this.label,
    required this.unit,
    required this.min,
    required this.max,
    required this.defaultValue,
  });
}

class SimulationPreset {
  final String id;
  final String title;
  final String amharicTitle;
  final String gradeBand;
  final String formulaSummary;
  final List<SimulationParameterSpec> parameters;

  const SimulationPreset({
    required this.id,
    required this.title,
    required this.amharicTitle,
    required this.gradeBand,
    required this.formulaSummary,
    required this.parameters,
  });

  Map<String, double> defaultValues() => <String, double>{
        for (final p in parameters) p.key: p.defaultValue,
      };

  Map<String, dynamic> toModulePatch({Map<String, double>? overrides}) {
    final values = defaultValues();
    if (overrides != null) {
      for (final entry in overrides.entries) {
        if (values.containsKey(entry.key)) {
          values[entry.key] = entry.value;
        }
      }
    }
    return <String, dynamic>{
      'activePreset': id,
      'gravityMs2': values['gravity'] ?? 9.81,
      'parameters': values,
    };
  }
}

class SimulationPresetCatalog {
  static const List<SimulationPreset> all = <SimulationPreset>[
    SimulationPreset(
      id: 'projectile_motion',
      title: 'Projectile Motion',
      amharicTitle: 'የውርወራ እንቅስቃሴ',
      gradeBand: 'Grade 10–11',
      formulaSummary: 'R = (v0^2 * sin(2*theta)) / g',
      parameters: <SimulationParameterSpec>[
        SimulationParameterSpec(key: 'v0', label: 'Launch Speed', unit: 'm/s', min: 1, max: 100, defaultValue: 24),
        SimulationParameterSpec(key: 'angleDeg', label: 'Launch Angle', unit: 'deg', min: 5, max: 85, defaultValue: 45),
        SimulationParameterSpec(key: 'gravity', label: 'Gravity', unit: 'm/s^2', min: 1.6, max: 25, defaultValue: 9.81),
      ],
    ),
    SimulationPreset(
      id: 'shm_pendulum',
      title: 'Simple Pendulum (SHM)',
      amharicTitle: 'ቀላል ፔንዱለም',
      gradeBand: 'Grade 11–12',
      formulaSummary: 'T = 2*pi*sqrt(L / g)',
      parameters: <SimulationParameterSpec>[
        SimulationParameterSpec(key: 'lengthM', label: 'String Length', unit: 'm', min: 0.1, max: 5.0, defaultValue: 1.2),
        SimulationParameterSpec(key: 'amplitudeDeg', label: 'Max Angle', unit: 'deg', min: 2, max: 20, defaultValue: 10),
        SimulationParameterSpec(key: 'gravity', label: 'Gravity', unit: 'm/s^2', min: 1.6, max: 25, defaultValue: 9.81),
      ],
    ),
    SimulationPreset(
      id: 'inclined_plane',
      title: 'Inclined Plane & Friction',
      amharicTitle: 'ያጋደለ ወለል እና ሰበቃ',
      gradeBand: 'Grade 10–11',
      formulaSummary: 'a = g*(sin(theta) - mu*cos(theta))',
      parameters: <SimulationParameterSpec>[
        SimulationParameterSpec(key: 'massKg', label: 'Block Mass', unit: 'kg', min: 0.5, max: 50, defaultValue: 5.0),
        SimulationParameterSpec(key: 'inclineDeg', label: 'Incline Angle', unit: 'deg', min: 0, max: 60, defaultValue: 30),
        SimulationParameterSpec(key: 'muKinetic', label: 'Kinetic Friction', unit: '', min: 0, max: 0.9, defaultValue: 0.15),
        SimulationParameterSpec(key: 'gravity', label: 'Gravity', unit: 'm/s^2', min: 1.6, max: 25, defaultValue: 9.81),
      ],
    ),
    SimulationPreset(
      id: 'standing_waves',
      title: 'Standing Waves on String',
      amharicTitle: 'የቆሙ ሞገዶች በገመድ ላይ',
      gradeBand: 'Grade 11–12',
      formulaSummary: 'f_n = (n / (2*L)) * sqrt(T / mu)',
      parameters: <SimulationParameterSpec>[
        SimulationParameterSpec(key: 'harmonicN', label: 'Harmonic n', unit: '', min: 1, max: 8, defaultValue: 2),
        SimulationParameterSpec(key: 'lengthM', label: 'String Length', unit: 'm', min: 0.5, max: 4.0, defaultValue: 1.5),
        SimulationParameterSpec(key: 'tensionN', label: 'Tension', unit: 'N', min: 5, max: 200, defaultValue: 60),
      ],
    ),
    SimulationPreset(
      id: 'snell_refraction',
      title: 'Snell Refraction & TIR',
      amharicTitle: 'የብርሃን መስበር (ስኔል)',
      gradeBand: 'Grade 11–12',
      formulaSummary: 'n1*sin(theta1) = n2*sin(theta2)',
      parameters: <SimulationParameterSpec>[
        SimulationParameterSpec(key: 'incidenceDeg', label: 'Incident Angle', unit: 'deg', min: 0, max: 89, defaultValue: 35),
        SimulationParameterSpec(key: 'n1', label: 'Index n1', unit: '', min: 1.0, max: 2.5, defaultValue: 1.0),
        SimulationParameterSpec(key: 'n2', label: 'Index n2', unit: '', min: 1.0, max: 2.5, defaultValue: 1.5),
      ],
    ),
  ];

  static SimulationPreset byId(String id) {
    return all.firstWhere(
      (preset) => preset.id == id,
      orElse: () => all.first,
    );
  }

  static double projectileRangeMeters({
    required double v0,
    required double angleDeg,
    required double gravity,
  }) {
    final rad = angleDeg * math.pi / 180.0;
    return (v0 * v0 * math.sin(2 * rad)) / gravity;
  }

  static double pendulumPeriodSeconds({
    required double lengthM,
    required double gravity,
  }) {
    return 2 * math.pi * math.sqrt(lengthM / gravity);
  }
}
