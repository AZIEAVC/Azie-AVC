import 'dart:math' as math;

enum VisualTopic {
  inclinedPlane,
  projectile,
  oscillation,
  genericStatement,
}

class ForceArrowSpec {
  final String label;
  final double magnitude;
  final double angleRad; // Canvas angle: 0 = right, pi/2 = down
  final String kind; // gravity, normal, parallel, friction, velocity

  const ForceArrowSpec({
    required this.label,
    required this.magnitude,
    required this.angleRad,
    required this.kind,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'label': label,
        'magnitude': magnitude,
        'angleRad': angleRad,
        'kind': kind,
      };
}

class ProblemVisualSpec {
  final String prompt;
  final VisualTopic topic;
  final double massKg;
  final double angleDeg;
  final double frictionMu;
  final double initialSpeed;
  final double gravity;
  final List<ForceArrowSpec> arrows;
  final List<String> videoCues;
  final String summaryEquation;

  const ProblemVisualSpec({
    required this.prompt,
    required this.topic,
    required this.massKg,
    required this.angleDeg,
    required this.frictionMu,
    required this.initialSpeed,
    required this.gravity,
    required this.arrows,
    required this.videoCues,
    required this.summaryEquation,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'prompt': prompt,
        'topic': topic.name,
        'massKg': massKg,
        'angleDeg': angleDeg,
        'frictionMu': frictionMu,
        'initialSpeed': initialSpeed,
        'gravity': gravity,
        'summaryEquation': summaryEquation,
        'arrows': arrows.map((a) => a.toJson()).toList(),
        'videoCues': videoCues,
      };
}

class ProblemVisualizerEngine {
  static double? _extractNumber(RegExp pattern, String text) {
    final match = pattern.firstMatch(text);
    if (match == null) return null;
    return double.tryParse(match.group(1) ?? '');
  }

  static ProblemVisualSpec parsePrompt(String rawPrompt) {
    final prompt = rawPrompt.trim().isEmpty
        ? 'A 5 kg block slides down a 30 degree incline with friction 0.2'
        : rawPrompt.trim();
    final lower = prompt.toLowerCase();

    final mass = _extractNumber(
          RegExp(r'(\d+(?:\.\d+)?)\s*(?:kg|kilogram)', caseSensitive: false),
          lower,
        ) ??
        5.0;
    final angle = _extractNumber(
          RegExp(
            r'(\d+(?:\.\d+)?)\s*(?:°|deg|degree|degrees)',
            caseSensitive: false,
          ),
          lower,
        ) ??
        30.0;
    final mu = _extractNumber(
          RegExp(
            r'(?:mu|friction(?:\s+coefficient)?|coef(?:ficient)?)\s*(?:of|=|:|\s)?\s*(\d+(?:\.\d+)?)',
            caseSensitive: false,
          ),
          lower,
        ) ??
        0.2;
    final speed = _extractNumber(
          RegExp(
            r'(\d+(?:\.\d+)?)\s*(?:m/s|m\s*s\^-1|speed|velocity)',
            caseSensitive: false,
          ),
          lower,
        ) ??
        4.0;

    const g = 9.81;

    if (lower.contains('incline') ||
        lower.contains('ramp') ||
        lower.contains('slope') ||
        lower.contains('friction')) {
      final theta = angle * math.pi / 180.0;
      final weight = mass * g;
      final normal = weight * math.cos(theta);
      final parallel = weight * math.sin(theta);
      final friction = mu * normal;
      final netAccel = (parallel - friction) / mass;

      // In canvas coords: slope goes down-right by theta.
      final slopeDownAngle = theta;
      final normalOutAngle = theta - math.pi / 2.0;
      final frictionUpAngle = theta + math.pi;

      return ProblemVisualSpec(
        prompt: prompt,
        topic: VisualTopic.inclinedPlane,
        massKg: mass,
        angleDeg: angle,
        frictionMu: mu,
        initialSpeed: speed,
        gravity: g,
        arrows: <ForceArrowSpec>[
          ForceArrowSpec(
            label: 'mg (${weight.toStringAsFixed(1)} N)',
            magnitude: weight,
            angleRad: math.pi / 2.0,
            kind: 'gravity',
          ),
          ForceArrowSpec(
            label: 'mg sinθ (${parallel.toStringAsFixed(1)} N)',
            magnitude: parallel,
            angleRad: slopeDownAngle,
            kind: 'parallel',
          ),
          ForceArrowSpec(
            label: 'N (${normal.toStringAsFixed(1)} N)',
            magnitude: normal,
            angleRad: normalOutAngle,
            kind: 'normal',
          ),
          ForceArrowSpec(
            label: 'f = μN (${friction.toStringAsFixed(1)} N)',
            magnitude: friction,
            angleRad: frictionUpAngle,
            kind: 'friction',
          ),
        ],
        videoCues: <String>[
          'Frame 1: Draw incline at ${angle.toStringAsFixed(0)}° and place ${mass.toStringAsFixed(1)} kg mass.',
          'Frame 2: Resolve weight mg = ${weight.toStringAsFixed(1)} N into parallel and normal components.',
          'Frame 3: Add opposing friction f = ${friction.toStringAsFixed(1)} N and animate net acceleration a = ${netAccel.toStringAsFixed(2)} m/s².',
        ],
        summaryEquation:
            'a = g(sinθ - μcosθ) = ${netAccel.toStringAsFixed(2)} m/s²',
      );
    }

    if (lower.contains('projectile') ||
        lower.contains('launch') ||
        lower.contains('trajectory')) {
      return ProblemVisualSpec(
        prompt: prompt,
        topic: VisualTopic.projectile,
        massKg: mass,
        angleDeg: angle,
        frictionMu: 0,
        initialSpeed: speed,
        gravity: g,
        arrows: <ForceArrowSpec>[
          ForceArrowSpec(
            label: 'v₀ (${speed.toStringAsFixed(1)} m/s)',
            magnitude: speed * 10,
            angleRad: -(angle * math.pi / 180.0),
            kind: 'velocity',
          ),
          ForceArrowSpec(
            label: 'mg (${(mass * g).toStringAsFixed(1)} N)',
            magnitude: mass * g,
            angleRad: math.pi / 2.0,
            kind: 'gravity',
          ),
        ],
        videoCues: <String>[
          'Frame 1: Launch vector v₀ at ${angle.toStringAsFixed(0)}°.',
          'Frame 2: Hold horizontal velocity constant while gravity accelerates vertically.',
          'Frame 3: Trace parabolic range and apex.',
        ],
        summaryEquation: 'R = (v₀² sin 2θ) / g',
      );
    }

    if (lower.contains('wave') ||
        lower.contains('pendulum') ||
        lower.contains('oscillat') ||
        lower.contains('spring')) {
      return ProblemVisualSpec(
        prompt: prompt,
        topic: VisualTopic.oscillation,
        massKg: mass,
        angleDeg: angle,
        frictionMu: mu,
        initialSpeed: speed,
        gravity: g,
        arrows: <ForceArrowSpec>[
          ForceArrowSpec(
            label: 'Restoring F = -kx',
            magnitude: mass * g * 0.7,
            angleRad: math.pi,
            kind: 'friction',
          ),
          ForceArrowSpec(
            label: 'Velocity v(t)',
            magnitude: speed * 9,
            angleRad: 0,
            kind: 'velocity',
          ),
        ],
        videoCues: <String>[
          'Frame 1: Mark equilibrium position x = 0.',
          'Frame 2: Show restoring force pointing back toward center.',
          'Frame 3: Animate harmonic displacement and phase arrows.',
        ],
        summaryEquation: 'x(t) = A cos(ωt + φ)',
      );
    }

    return ProblemVisualSpec(
      prompt: prompt,
      topic: VisualTopic.genericStatement,
      massKg: mass,
      angleDeg: angle,
      frictionMu: mu,
      initialSpeed: speed,
      gravity: g,
      arrows: <ForceArrowSpec>[
        ForceArrowSpec(
          label: 'Concept Flow →',
          magnitude: 55,
          angleRad: 0,
          kind: 'velocity',
        ),
        ForceArrowSpec(
          label: 'Coupled Effect ↓',
          magnitude: 45,
          angleRad: math.pi / 2.0,
          kind: 'parallel',
        ),
      ],
      videoCues: <String>[
        'Frame 1: Highlight key entities from statement.',
        'Frame 2: Connect cause → mechanism → observable outcome.',
        'Frame 3: Export storyboard to Slide Deck or AV Stage.',
      ],
      summaryEquation: 'Statement Storyboard Ready',
    );
  }
}
