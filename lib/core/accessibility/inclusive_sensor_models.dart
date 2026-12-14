enum AffordabilityTier {
  communityFree,
  scholarStandard,
  institutionPro,
}

enum AcousticWritingMode {
  standardVisual,
  phoneticEarcons,
  pitchCodedChars,
  switchAndVoiceGuided,
}

class RemoteSensorReading {
  final String sensorId;
  final String label;
  final double value;
  final String unit;
  final DateTime timestamp;
  final bool isSimulatedFallback;

  const RemoteSensorReading({
    required this.sensorId,
    required this.label,
    required this.value,
    required this.unit,
    required this.timestamp,
    this.isSimulatedFallback = false,
  });

  Map<String, dynamic> toMap() => {
        'sensorId': sensorId,
        'label': label,
        'value': value,
        'unit': unit,
        'timestamp': timestamp.toIso8601String(),
        'isSimulatedFallback': isSimulatedFallback,
      };
}

class AccessibilityAndSensorConfig {
  final AffordabilityTier tier;
  final String sourceLanguage;
  final String targetLanguage;
  final bool wordToSoundEnabled;
  final bool soundToWordEnabled;
  final double speechRate;
  final AcousticWritingMode acousticWritingMode;
  final bool remoteSensorsEnabled;
  final String activeSensorSource;

  const AccessibilityAndSensorConfig({
    this.tier = AffordabilityTier.communityFree,
    this.sourceLanguage = 'en',
    this.targetLanguage = 'am',
    this.wordToSoundEnabled = true,
    this.soundToWordEnabled = true,
    this.speechRate = 1.0,
    this.acousticWritingMode = AcousticWritingMode.standardVisual,
    this.remoteSensorsEnabled = false,
    this.activeSensorSource = 'local_replay',
  });

  bool get allowsLargeAvStage => tier != AffordabilityTier.communityFree;
  bool get allowsLiveSensorBridge => tier != AffordabilityTier.communityFree;

  AccessibilityAndSensorConfig copyWith({
    AffordabilityTier? tier,
    String? sourceLanguage,
    String? targetLanguage,
    bool? wordToSoundEnabled,
    bool? soundToWordEnabled,
    double? speechRate,
    AcousticWritingMode? acousticWritingMode,
    bool? remoteSensorsEnabled,
    String? activeSensorSource,
  }) {
    return AccessibilityAndSensorConfig(
      tier: tier ?? this.tier,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      wordToSoundEnabled: wordToSoundEnabled ?? this.wordToSoundEnabled,
      soundToWordEnabled: soundToWordEnabled ?? this.soundToWordEnabled,
      speechRate: speechRate ?? this.speechRate,
      acousticWritingMode: acousticWritingMode ?? this.acousticWritingMode,
      remoteSensorsEnabled: remoteSensorsEnabled ?? this.remoteSensorsEnabled,
      activeSensorSource: activeSensorSource ?? this.activeSensorSource,
    );
  }

  factory AccessibilityAndSensorConfig.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return const AccessibilityAndSensorConfig();

    final tierName =
        (map['tier'] as String?) ?? AffordabilityTier.communityFree.name;
    final modeName = (map['acousticWritingMode'] as String?) ??
        AcousticWritingMode.standardVisual.name;

    return AccessibilityAndSensorConfig(
      tier: AffordabilityTier.values.firstWhere(
        (t) => t.name == tierName,
        orElse: () => AffordabilityTier.communityFree,
      ),
      sourceLanguage: (map['sourceLanguage'] as String?) ?? 'en',
      targetLanguage: (map['targetLanguage'] as String?) ?? 'am',
      wordToSoundEnabled: (map['wordToSoundEnabled'] as bool?) ?? true,
      soundToWordEnabled: (map['soundToWordEnabled'] as bool?) ?? true,
      speechRate:
          ((map['speechRate'] as num?)?.toDouble() ?? 1.0).clamp(0.5, 2.0),
      acousticWritingMode: AcousticWritingMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => AcousticWritingMode.standardVisual,
      ),
      remoteSensorsEnabled: (map['remoteSensorsEnabled'] as bool?) ?? false,
      activeSensorSource:
          (map['activeSensorSource'] as String?) ?? 'local_replay',
    );
  }

  Map<String, dynamic> toMap() => {
        'tier': tier.name,
        'sourceLanguage': sourceLanguage,
        'targetLanguage': targetLanguage,
        'wordToSoundEnabled': wordToSoundEnabled,
        'soundToWordEnabled': soundToWordEnabled,
        'speechRate': speechRate,
        'acousticWritingMode': acousticWritingMode.name,
        'remoteSensorsEnabled': remoteSensorsEnabled,
        'activeSensorSource': activeSensorSource,
      };
}
