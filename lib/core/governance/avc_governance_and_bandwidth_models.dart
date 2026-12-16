enum BandwidthRangeTier {
  ultraLowMetered,
  standardHybrid,
  lanOrHighSpeedStudio,
}

enum SessionScope {
  localDeviceOnly,
  schoolLanSubroom,
  regionalHub,
  globalBroadcast,
}

enum FieldDomainPreset {
  stemEducation,
  broadcastAndPodcast,
  filmProduction,
  managerialCouncil,
  remoteSensorResearch,
}

class MiniAdminPermissionGrant {
  final String adminId;
  final String displayName;
  final SessionScope allowedScope;
  final bool canManageStageFloor;
  final bool canSwitchScenesOrPresets;
  final bool canApproveContentAndExports;
  final bool canConfigureSensorsAndBandwidth;
  final bool canAssignJuniorModerators;

  const MiniAdminPermissionGrant({
    required this.adminId,
    required this.displayName,
    this.allowedScope = SessionScope.schoolLanSubroom,
    this.canManageStageFloor = true,
    this.canSwitchScenesOrPresets = true,
    this.canApproveContentAndExports = false,
    this.canConfigureSensorsAndBandwidth = false,
    this.canAssignJuniorModerators = false,
  });

  factory MiniAdminPermissionGrant.fromMap(Map<dynamic, dynamic> map) {
    final scopeName =
        (map['allowedScope'] as String?) ?? SessionScope.schoolLanSubroom.name;
    return MiniAdminPermissionGrant(
      adminId: (map['adminId'] as String?) ?? '',
      displayName: (map['displayName'] as String?) ?? 'Mini-Admin',
      allowedScope: SessionScope.values.firstWhere(
        (s) => s.name == scopeName,
        orElse: () => SessionScope.schoolLanSubroom,
      ),
      canManageStageFloor: (map['canManageStageFloor'] as bool?) ?? true,
      canSwitchScenesOrPresets:
          (map['canSwitchScenesOrPresets'] as bool?) ?? true,
      canApproveContentAndExports:
          (map['canApproveContentAndExports'] as bool?) ?? false,
      canConfigureSensorsAndBandwidth:
          (map['canConfigureSensorsAndBandwidth'] as bool?) ?? false,
      canAssignJuniorModerators:
          (map['canAssignJuniorModerators'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'adminId': adminId,
        'displayName': displayName,
        'allowedScope': allowedScope.name,
        'canManageStageFloor': canManageStageFloor,
        'canSwitchScenesOrPresets': canSwitchScenesOrPresets,
        'canApproveContentAndExports': canApproveContentAndExports,
        'canConfigureSensorsAndBandwidth': canConfigureSensorsAndBandwidth,
        'canAssignJuniorModerators': canAssignJuniorModerators,
      };
}

class BandwidthAndDomainPolicy {
  final BandwidthRangeTier bandwidthTier;
  final SessionScope scope;
  final FieldDomainPreset domainPreset;
  final bool preferVectorAndDeltaOverRawVideo;
  final bool progressiveHighResTiles;
  final int maxImageResolutionPx;
  final int targetFrameRate;
  final List<MiniAdminPermissionGrant> miniAdmins;

  const BandwidthAndDomainPolicy({
    this.bandwidthTier = BandwidthRangeTier.ultraLowMetered,
    this.scope = SessionScope.schoolLanSubroom,
    this.domainPreset = FieldDomainPreset.stemEducation,
    this.preferVectorAndDeltaOverRawVideo = true,
    this.progressiveHighResTiles = true,
    this.maxImageResolutionPx = 4096,
    this.targetFrameRate = 24,
    this.miniAdmins = const [],
  });

  int get recommendedKbpsBudget {
    switch (bandwidthTier) {
      case BandwidthRangeTier.ultraLowMetered:
        return 120;
      case BandwidthRangeTier.standardHybrid:
        return 900;
      case BandwidthRangeTier.lanOrHighSpeedStudio:
        return 4500;
    }
  }

  int get effectiveFrameRate {
    if (preferVectorAndDeltaOverRawVideo &&
        bandwidthTier == BandwidthRangeTier.ultraLowMetered) {
      return targetFrameRate.clamp(10, 15);
    }
    switch (bandwidthTier) {
      case BandwidthRangeTier.ultraLowMetered:
        return targetFrameRate.clamp(10, 20);
      case BandwidthRangeTier.standardHybrid:
        return targetFrameRate.clamp(15, 30);
      case BandwidthRangeTier.lanOrHighSpeedStudio:
        return targetFrameRate.clamp(24, 60);
    }
  }

  BandwidthAndDomainPolicy copyWith({
    BandwidthRangeTier? bandwidthTier,
    SessionScope? scope,
    FieldDomainPreset? domainPreset,
    bool? preferVectorAndDeltaOverRawVideo,
    bool? progressiveHighResTiles,
    int? maxImageResolutionPx,
    int? targetFrameRate,
    List<MiniAdminPermissionGrant>? miniAdmins,
  }) {
    return BandwidthAndDomainPolicy(
      bandwidthTier: bandwidthTier ?? this.bandwidthTier,
      scope: scope ?? this.scope,
      domainPreset: domainPreset ?? this.domainPreset,
      preferVectorAndDeltaOverRawVideo:
          preferVectorAndDeltaOverRawVideo ?? this.preferVectorAndDeltaOverRawVideo,
      progressiveHighResTiles:
          progressiveHighResTiles ?? this.progressiveHighResTiles,
      maxImageResolutionPx:
          (maxImageResolutionPx ?? this.maxImageResolutionPx).clamp(512, 8192),
      targetFrameRate: (targetFrameRate ?? this.targetFrameRate).clamp(5, 60),
      miniAdmins: miniAdmins ?? this.miniAdmins,
    );
  }

  factory BandwidthAndDomainPolicy.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return const BandwidthAndDomainPolicy();

    final bwName = (map['bandwidthTier'] as String?) ??
        BandwidthRangeTier.ultraLowMetered.name;
    final scopeName =
        (map['scope'] as String?) ?? SessionScope.schoolLanSubroom.name;
    final domainName =
        (map['domainPreset'] as String?) ?? FieldDomainPreset.stemEducation.name;

    final rawAdmins = map['miniAdmins'];
    final parsedAdmins = rawAdmins is List
        ? rawAdmins
            .whereType>()
            .map((m) => MiniAdminPermissionGrant.fromMap(m))
            .toList()
        : const <MiniAdminPermissionGrant>[];

    return BandwidthAndDomainPolicy(
      bandwidthTier: BandwidthRangeTier.values.firstWhere(
        (b) => b.name == bwName,
        orElse: () => BandwidthRangeTier.ultraLowMetered,
      ),
      scope: SessionScope.values.firstWhere(
        (s) => s.name == scopeName,
        orElse: () => SessionScope.schoolLanSubroom,
      ),
      domainPreset: FieldDomainPreset.values.firstWhere(
        (d) => d.name == domainName,
        orElse: () => FieldDomainPreset.stemEducation,
      ),
      preferVectorAndDeltaOverRawVideo:
          (map['preferVectorAndDeltaOverRawVideo'] as bool?) ?? true,
      progressiveHighResTiles:
          (map['progressiveHighResTiles'] as bool?) ?? true,
      maxImageResolutionPx:
          ((map['maxImageResolutionPx'] as num?)?.toInt() ?? 4096)
              .clamp(512, 8192),
      targetFrameRate:
          ((map['targetFrameRate'] as num?)?.toInt() ?? 24).clamp(5, 60),
      miniAdmins: parsedAdmins,
    );
  }

  Map<String, dynamic> toMap() => {
        'bandwidthTier': bandwidthTier.name,
        'scope': scope.name,
        'domainPreset': domainPreset.name,
        'preferVectorAndDeltaOverRawVideo': preferVectorAndDeltaOverRawVideo,
        'progressiveHighResTiles': progressiveHighResTiles,
        'maxImageResolutionPx': maxImageResolutionPx,
        'targetFrameRate': targetFrameRate,
        'recommendedKbpsBudget': recommendedKbpsBudget,
        'effectiveFrameRate': effectiveFrameRate,
        'miniAdmins': miniAdmins.map((a) => a.toMap()).toList(),
      };
}
