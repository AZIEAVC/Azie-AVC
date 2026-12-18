import 'dart:math' as math;

enum PhysicsTopic {
  kinematics('Kinematics'),
  dynamics('Dynamics & Incline'),
  oscillations('Damped Oscillator'),
  waves('Standing & Traveling Waves');

  final String label;
  const PhysicsTopic(this.label);
}

class PhysicsPreset {
  final String id;
  final String name;
  final PhysicsTopic topic;
  final String summary;
  final Map<String, double> parameters;
  final String formulaHint;

  const PhysicsPreset({
    required this.id,
    required this.name,
    required this.topic,
    required this.summary,
    required this.parameters,
    required this.formulaHint,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'topic': topic.name,
        'summary': summary,
        'parameters': Map<String, double>.from(parameters),
        'formulaHint': formulaHint,
      };
}

class SimulationReadout {
  final double timeSeconds;
  final double primaryValue;
  final String primaryUnit;
  final double secondaryValue;
  final String secondaryUnit;
  final double energyValue;
  final String energyUnit;

  const SimulationReadout({
    required this.timeSeconds,
    required this.primaryValue,
    required this.primaryUnit,
    required this.secondaryValue,
    required this.secondaryUnit,
    required this.energyValue,
    required this.energyUnit,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'timeSeconds': timeSeconds,
        'primaryValue': primaryValue,
        'primaryUnit': primaryUnit,
        'secondaryValue': secondaryValue,
        'secondaryUnit': secondaryUnit,
        'energyValue': energyValue,
        'energyUnit': energyUnit,
      };
}

class PhysicsSimulationState {
  final String presetId;
  final PhysicsTopic topic;
  final Map<String, double> parameters;
  final double timeSeconds;
  final bool isRunning;
  final double timeStepSeconds;

  const PhysicsSimulationState({
    required this.presetId,
    required this.topic,
    required this.parameters,
    this.timeSeconds = 0.0,
    this.isRunning = false,
    this.timeStepSeconds = 0.05,
  });

  factory PhysicsSimulationState.fromPreset(PhysicsPreset preset) {
    return PhysicsSimulationState(
      presetId: preset.id,
      topic: preset.topic,
      parameters: Map<String, double>.from(preset.parameters),
      timeSeconds: 0.0,
      isRunning: false,
      timeStepSeconds: 0.05,
    );
  }

  PhysicsSimulationState copyWith({
    String? presetId,
    PhysicsTopic? topic,
    Map<String, double>? parameters,
    double? timeSeconds,
    bool? isRunning,
    double? timeStepSeconds,
  }) {
    return PhysicsSimulationState(
      presetId: presetId ?? this.presetId,
      topic: topic ?? this.topic,
      parameters: parameters ?? Map<String, double>.from(this.parameters),
      timeSeconds: timeSeconds ?? this.timeSeconds,
      isRunning: isRunning ?? this.isRunning,
      timeStepSeconds: timeStepSeconds ?? this.timeStepSeconds,
    );
  }

  PhysicsSimulationState step({double? dt}) {
    final delta = (dt ?? timeStepSeconds).clamp(0.001, 0.5).toDouble();
    return copyWith(timeSeconds: timeSeconds + delta);
  }

  PhysicsSimulationState resetTime() {
    return copyWith(timeSeconds: 0.0, isRunning: false);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'presetId': presetId,
        'topic': topic.name,
        'parameters': Map<String, double>.from(parameters),
        'timeSeconds': timeSeconds,
        'isRunning': isRunning,
        'timeStepSeconds': timeStepSeconds,
      };

  factory PhysicsSimulationState.fromJson(Map<dynamic, dynamic> json) {
    final presetsById = {
      for (final p in PhysicsSimulationLabCatalog.presets) p.id: p,
    };
    final fallbackPreset = PhysicsSimulationLabCatalog.presets.first;
    final rawPresetId = json['presetId']?.toString() ?? fallbackPreset.id;
    final matchedPreset = presetsById[rawPresetId] ?? fallbackPreset;

    final rawTopic = json['topic']?.toString();
    final matchedTopic = PhysicsTopic.values.firstWhere(
      (t) => t.name == rawTopic,
      orElse: () => matchedPreset.topic,
    );

    final parsedParams = <String, double>{...matchedPreset.parameters};
    final rawParams = json['parameters'];
    if (rawParams is Map) {
      for (final entry in rawParams.entries) {
        final v = entry.value;
        if (v is num && v.isFinite) {
          parsedParams[entry.key.toString()] = v.toDouble();
        }
      }
    }

    final rawTime = json['timeSeconds'];
    final time = (rawTime is num && rawTime.isFinite && rawTime >= 0)
        ? rawTime.toDouble()
        : 0.0;

    final rawDt = json['timeStepSeconds'];
    final dt = (rawDt is num && rawDt.isFinite && rawDt > 0)
        ? rawDt.clamp(0.001, 0.5).toDouble()
        : 0.05;

    return PhysicsSimulationState(
      presetId: matchedPreset.id,
      topic: matchedTopic,
      parameters: parsedParams,
      timeSeconds: time,
      isRunning: json['isRunning'] == true,
      timeStepSeconds: dt,
    );
  }
}

class PhysicsSimulationLabCatalog {
  const PhysicsSimulationLabCatalog._();

  static const List<PhysicsPreset> presets = <PhysicsPreset>[
    PhysicsPreset(
      id: 'kin_uniform_accel',
      name: 'Constant Acceleration Track',
      topic: PhysicsTopic.kinematics,
      summary: 'Cart starting with initial speed u under constant acceleration a.',
      parameters: <String, double>{
        'u_ms': 2.0,
        'a_ms2': 1.5,
        'mass_kg': 1.2,
      },
      formulaHint: 's = u*t + 0.5*a*t^2 ; v = u + a*t',
    ),
    PhysicsPreset(
      id: 'dyn_inclined_plane',
      name: 'Frictionless & Rough Incline',
      topic: PhysicsTopic.dynamics,
      summary: 'Block sliding down an incline at angle theta with kinetic friction mu_k.',
      parameters: <String, double>{
        'mass_kg': 2.0,
        'angle_deg': 30.0,
        'mu_k': 0.15,
        'g_ms2': 9.81,
      },
      formulaHint: 'a = g*(sin(theta) - mu_k*cos(theta))',
    ),
    PhysicsPreset(
      id: 'osc_spring_mass',
      name: 'Damped Spring-Mass Oscillator',
      topic: PhysicsTopic.oscillations,
      summary: 'Mass-spring motion with amplitude A, angular frequency omega, and damping zeta.',
      parameters: <String, double>{
        'amplitude_m': 0.25,
        'omega_rads': 4.0,
        'damping_ratio': 0.12,
        'mass_kg': 0.5,
      },
      formulaHint: 'x(t) = A*exp(-zeta*omega*t)*cos(omega*t)',
    ),
    PhysicsPreset(
      id: 'wave_string_harmonic',
      name: 'Transverse String Wave',
      topic: PhysicsTopic.waves,
      summary: 'Wave propagation along a tensioned string with frequency f and wavelength lambda.',
      parameters: <String, double>{
        'frequency_hz': 2.5,
        'wavelength_m': 0.8,
        'amplitude_m': 0.12,
      },
      formulaHint: 'v = f * lambda ; y(x,t) = A*sin(k*x - omega*t)',
    ),
  ];
}

class PhysicsSimulationCalculator {
  const PhysicsSimulationCalculator._();

  static SimulationReadout computeReadout(PhysicsSimulationState state) {
    final t = math.max(0.0, state.timeSeconds);
    final p = state.parameters;

    switch (state.topic) {
      case PhysicsTopic.kinematics:
        final u = p['u_ms'] ?? 0.0;
        final a = p['a_ms2'] ?? 0.0;
        final m = math.max(0.01, p['mass_kg'] ?? 1.0);
        final displacement = u * t + 0.5 * a * t * t;
        final velocity = u + a * t;
        final kineticEnergy = 0.5 * m * velocity * velocity;
        return SimulationReadout(
          timeSeconds: t,
          primaryValue: displacement,
          primaryUnit: 'm',
          secondaryValue: velocity,
          secondaryUnit: 'm/s',
          energyValue: kineticEnergy,
          energyUnit: 'J',
        );

      case PhysicsTopic.dynamics:
        final m = math.max(0.01, p['mass_kg'] ?? 1.0);
        final deg = p['angle_deg'] ?? 0.0;
        final muK = math.max(0.0, p['mu_k'] ?? 0.0);
        final g = p['g_ms2'] ?? 9.81;
        final rad = deg * math.pi / 180.0;
        final netAccel = math.max(0.0, g * (math.sin(rad) - muK * math.cos(rad)));
        final distance = 0.5 * netAccel * t * t;
        final speed = netAccel * t;
        final workDone = m * netAccel * distance;
        return SimulationReadout(
          timeSeconds: t,
          primaryValue: distance,
          primaryUnit: 'm',
          secondaryValue: speed,
          secondaryUnit: 'm/s',
          energyValue: workDone,
          energyUnit: 'J',
        );

      case PhysicsTopic.oscillations:
        final amp = p['amplitude_m'] ?? 0.1;
        final omega = math.max(0.01, p['omega_rads'] ?? 2.0);
        final zeta = math.max(0.0, p['damping_ratio'] ?? 0.0);
        final m = math.max(0.01, p['mass_kg'] ?? 1.0);
        final envelope = amp * math.exp(-zeta * omega * t);
        final position = envelope * math.cos(omega * t);
        final velocity = -envelope * (zeta * omega * math.cos(omega * t) + omega * math.sin(omega * t));
        final kSpring = m * omega * omega;
        final mechEnergy = 0.5 * kSpring * position * position + 0.5 * m * velocity * velocity;
        return SimulationReadout(
          timeSeconds: t,
          primaryValue: position,
          primaryUnit: 'm',
          secondaryValue: velocity,
          secondaryUnit: 'm/s',
          energyValue: mechEnergy,
          energyUnit: 'J',
        );

      case PhysicsTopic.waves:
        final freq = math.max(0.0, p['frequency_hz'] ?? 1.0);
        final wavelength = math.max(0.001, p['wavelength_m'] ?? 1.0);
        final amp = p['amplitude_m'] ?? 0.1;
        final speed = freq * wavelength;
        final omega = 2.0 * math.pi * freq;
        final displacementAtOrigin = -amp * math.sin(omega * t);
        final peakPowerProxy = 0.5 * amp * amp * omega * omega;
        return SimulationReadout(
          timeSeconds: t,
          primaryValue: displacementAtOrigin,
          primaryUnit: 'm',
          secondaryValue: speed,
          secondaryUnit: 'm/s',
          energyValue: peakPowerProxy,
          energyUnit: 'rel-W',
        );
    }
  }
}
