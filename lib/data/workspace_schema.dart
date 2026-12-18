import 'dart:convert';

class WorkspaceSchema {
  static const int currentVersion = 1;

  final int version;
  final int activeTabIndex;
  final Map<String, dynamic> simulationLab;
  final List<Map<String, dynamic> pages;
  final List<Map<String, dynamic> slides;
  final Map<String, dynamic> canvas;
  final Map<String, dynamic> avStage;
  final Map<String, dynamic> governance;

  const WorkspaceSchema({
    this.version = currentVersion,
    this.activeTabIndex = 0,
    this.simulationLab = const <String, dynamic>{
      'preset': 'Damped Oscillator',
      'massKg': 1.0,
      'damping': 0.15,
      'frequencyHz': 1.5,
    },
    this.pages = const <Map<String, dynamic><Map<String, dynamic>[]],
    this.slides = const <Map<String, dynamic><Map<String, dynamic>[]],
    this.canvas = const <String, dynamic>{
      'strokes': <Map<String, dynamic><Map<String, dynamic>[]],
      'activeTool': 'pen',
    },
    this.avStage = const <String, dynamic>{
      'cues': <Map<String, dynamic><Map<String, dynamic>[]],
      'isPlaying': false,
    },
    this.governance = const <String, dynamic>{
      'role': 'faculty',
      'highContrast': false,
      'reducedMotion': false,
    },
  });

  WorkspaceSchema copyWith({
    int? version,
    int? activeTabIndex,
    Map<String, dynamic>? simulationLab,
    List<Map<String, dynamic>? pages,
    List<Map<String, dynamic>? slides,
    Map<String, dynamic>? canvas,
    Map<String, dynamic>? avStage,
    Map<String, dynamic>? governance,
  }) {
    return WorkspaceSchema(
      version: version ?? this.version,
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
      simulationLab: simulationLab ?? Map<String, dynamic>.from(this.simulationLab),
      pages: pages ?? _cloneMapList(this.pages),
      slides: slides ?? _cloneMapList(this.slides),
      canvas: canvas ?? Map<String, dynamic>.from(this.canvas),
      avStage: avStage ?? Map<String, dynamic>.from(this.avStage),
      governance: governance ?? Map<String, dynamic>.from(this.governance),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'version': version,
      'activeTabIndex': activeTabIndex,
      'simulationLab': Map<String, dynamic>.from(simulationLab),
      'pages': _cloneMapList(pages),
      'slides': _cloneMapList(slides),
      'canvas': Map<String, dynamic>.from(canvas),
      'avStage': Map<String, dynamic>.from(avStage),
      'governance': Map<String, dynamic>.from(governance),
    };
  }

  String toPrettyJson() {
    return const JsonEncoder.withIndent('  ').convert(toJson());
  }

  factory WorkspaceSchema.fromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('Workspace JSON root must be a JSON object.');
    }
    return WorkspaceSchema.fromMap(decoded);
  }

  factory WorkspaceSchema.fromMap(Map<dynamic, dynamic> map) {
    final rawVersion = map['version'];
    final version = rawVersion is int ? rawVersion : currentVersion;
    if (version < 1 || version > currentVersion) {
      throw FormatException('Unsupported workspace schema version: $version');
    }

    final rawTab = map['activeTabIndex'];
    final activeTabIndex = rawTab is int && rawTab >= 0 ? rawTab : 0;

    return WorkspaceSchema(
      version: version,
      activeTabIndex: activeTabIndex,
      simulationLab: _stringMap(
        map['simulationLab'],
        fallback: const <String, dynamic>{
          'preset': 'Damped Oscillator',
          'massKg': 1.0,
          'damping': 0.15,
          'frequencyHz': 1.5,
        },
      ),
      pages: _mapList(map['pages']),
      slides: _mapList(map['slides']),
      canvas: _stringMap(
        map['canvas'],
        fallback: const <String, dynamic>{
          'strokes': <Map<String, dynamic><Map<String, dynamic>[]],
          'activeTool': 'pen',
        },
      ),
      avStage: _stringMap(
        map['avStage'],
        fallback: const <String, dynamic>{
          'cues': <Map<String, dynamic><Map<String, dynamic>[]],
          'isPlaying': false,
        },
      ),
      governance: _stringMap(
        map['governance'],
        fallback: const <String, dynamic>{
          'role': 'faculty',
          'highContrast': false,
          'reducedMotion': false,
        },
      ),
    );
  }

  static Map<String, dynamic> _stringMap(
    dynamic value, {
    required Map<String, dynamic> fallback,
  }) {
    if (value is! Map) {
      return Map<String, dynamic>.from(fallback);
    }
    return value.map(
      (key, val) => MapEntry<String, dynamic>(key.toString(), _normalizeValue(val)),
    );
  }

  static List<Map<String, dynamic> _mapList(dynamic value) {
    if (value is! List) {
      return <Map<String, dynamic><Map<String, dynamic>[]];
    }
    return value
        .whereType()
        .map(
          (item) => item.map(
            (key, val) => MapEntry<String, dynamic>(key.toString(), _normalizeValue(val)),
          ),
        )
        .toList();
  }

  static List<Map<String, dynamic> _cloneMapList(List<Map<String, dynamic> source) {
    return source
        .map((item) => item.map((k, v) => MapEntry<String, dynamic>(k, _normalizeValue(v))))
        .toList();
  }

  static dynamic _normalizeValue(dynamic value) {
    if (value is Map) {
      return value.map(
        (k, v) => MapEntry<String, dynamic>(k.toString(), _normalizeValue(v)),
      );
    }
    if (value is List) {
      return value.map(_normalizeValue).toList();
    }
    return value;
  }
}
