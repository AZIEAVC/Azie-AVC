enum DevicePerformanceProfile {
  lowResourcePhone,
  standardMobile,
  tabletOrDesktop,
}

enum SessionRole {
  viewer,
  contributor,
  instructorOrModerator,
  producerOrAdmin,
}

class SessionBookmark {
  final String id;
  final String label;
  final String moduleKey;
  final Duration elapsed;
  final Map<String, dynamic> snapshotMeta;

  const SessionBookmark({
    required this.id,
    required this.label,
    required this.moduleKey,
    required this.elapsed,
    this.snapshotMeta = const {},
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'moduleKey': moduleKey,
        'elapsedMs': elapsed.inMilliseconds,
        'snapshotMeta': snapshotMeta,
      };
}

class ScalabilityAndAdaptabilityConfig {
  final DevicePerformanceProfile deviceProfile;
  final SessionRole role;
  final String curriculumPackId;
  final int targetAudienceCapacity;
  final int activeStageCap;
  final int sensorSampleHz;
  final bool autoDegradeOnLowBandwidth;
  final bool highContrastAccessibility;
  final int schemaVersion;

  const ScalabilityAndAdaptabilityConfig({
    this.deviceProfile = DevicePerformanceProfile.standardMobile,
    this.role = SessionRole.instructorOrModerator,
    this.curriculumPackId = 'ethiopia_stem_core',
    this.targetAudienceCapacity = 500,
    this.activeStageCap = 8,
    this.sensorSampleHz = 30,
    this.autoDegradeOnLowBandwidth = true,
    this.highContrastAccessibility = false,
    this.schemaVersion = 1,
  });

  int get effectiveSensorHz {
    switch (deviceProfile) {
      case DevicePerformanceProfile.lowResourcePhone:
        return sensorSampleHz.clamp(5, 15);
      case DevicePerformanceProfile.standardMobile:
        return sensorSampleHz.clamp(10, 30);
      case DevicePerformanceProfile.tabletOrDesktop:
        return sensorSampleHz.clamp(15, 60);
    }
  }

  int get effectiveStageCap {
    if (role == SessionRole.viewer) return 1;
    switch (deviceProfile) {
      case DevicePerformanceProfile.lowResourcePhone:
        return activeStageCap.clamp(1, 4);
      case DevicePerformanceProfile.standardMobile:
        return activeStageCap.clamp(1, 8);
      case DevicePerformanceProfile.tabletOrDesktop:
        return activeStageCap.clamp(1, 16);
    }
  }

  ScalabilityAndAdaptabilityConfig copyWith({
    DevicePerformanceProfile? deviceProfile,
    SessionRole? role,
    String? curriculumPackId,
    int? targetAudienceCapacity,
    int? activeStageCap,
    int? sensorSampleHz,
    bool? autoDegradeOnLowBandwidth,
    bool? highContrastAccessibility,
    int? schemaVersion,
  }) {
    return ScalabilityAndAdaptabilityConfig(
      deviceProfile: deviceProfile ?? this.deviceProfile,
      role: role ?? this.role,
      curriculumPackId: curriculumPackId ?? this.curriculumPackId,
      targetAudienceCapacity:
          targetAudienceCapacity ?? this.targetAudienceCapacity,
      activeStageCap: activeStageCap ?? this.activeStageCap,
      sensorSampleHz: sensorSampleHz ?? this.sensorSampleHz,
      autoDegradeOnLowBandwidth:
          autoDegradeOnLowBandwidth ?? this.autoDegradeOnLowBandwidth,
      highContrastAccessibility:
          highContrastAccessibility ?? this.highContrastAccessibility,
      schemaVersion: schemaVersion ?? this.schemaVersion,
    );
  }

  factory ScalabilityAndAdaptabilityConfig.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return const ScalabilityAndAdaptabilityConfig();

    final profileName = (map['deviceProfile'] as String?) ??
        DevicePerformanceProfile.standardMobile.name;
    final roleName =
        (map['role'] as String?) ?? SessionRole.instructorOrModerator.name;

    return ScalabilityAndAdaptabilityConfig(
      deviceProfile: DevicePerformanceProfile.values.firstWhere(
        (p) => p.name == profileName,
        orElse: () => DevicePerformanceProfile.standardMobile,
      ),
      role: SessionRole.values.firstWhere(
        (r) => r.name == roleName,
        orElse: () => SessionRole.instructorOrModerator,
      ),
      curriculumPackId:
          (map['curriculumPackId'] as String?) ?? 'ethiopia_stem_core',
      targetAudienceCapacity:
          ((map['targetAudienceCapacity'] as num?)?.toInt() ?? 500)
              .clamp(1, 100000),
      activeStageCap:
          ((map['activeStageCap'] as num?)?.toInt() ?? 8).clamp(1, 32),
      sensorSampleHz:
          ((map['sensorSampleHz'] as num?)?.toInt() ?? 30).clamp(1, 120),
      autoDegradeOnLowBandwidth:
          (map['autoDegradeOnLowBandwidth'] as bool?) ?? true,
      highContrastAccessibility:
          (map['highContrastAccessibility'] as bool?) ?? false,
      schemaVersion: ((map['schemaVersion'] as num?)?.toInt() ?? 1).clamp(1, 999),
    );
  }

  Map<String, dynamic> toMap() => {
        'schemaVersion': schemaVersion,
        'deviceProfile': deviceProfile.name,
        'role': role.name,
        'curriculumPackId': curriculumPackId,
        'targetAudienceCapacity': targetAudienceCapacity,
        'activeStageCap': activeStageCap,
        'sensorSampleHz': sensorSampleHz,
        'autoDegradeOnLowBandwidth': autoDegradeOnLowBandwidth,
        'highContrastAccessibility': highContrastAccessibility,
      };
}
