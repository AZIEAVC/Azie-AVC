enum WorkspaceRole {
  faculty('Faculty', canEditLesson: true, canExportArchive: true, canManageGovernance: true),
  labLead('Lab Lead', canEditLesson: true, canExportArchive: true, canManageGovernance: false),
  student('Student', canEditLesson: false, canExportArchive: false, canManageGovernance: false);

  final String label;
  final bool canEditLesson;
  final bool canExportArchive;
  final bool canManageGovernance;

  const WorkspaceRole(
    this.label, {
    required this.canEditLesson,
    required this.canExportArchive,
    required this.canManageGovernance,
  });

  static WorkspaceRole fromName(String? raw) {
    if (raw == null) return WorkspaceRole.faculty;
    for (final role in WorkspaceRole.values) {
      if (role.name == raw || role.label.toLowerCase() == raw.toLowerCase()) {
        return role;
      }
    }
    return WorkspaceRole.faculty;
  }
}

class AccessibilitySettings {
  final bool highContrast;
  final bool reducedMotion;
  final bool captionsEnabled;
  final bool acousticCueChimes;
  final bool sensorHapticsEnabled;
  final double textScaleFactor;

  const AccessibilitySettings({
    this.highContrast = false,
    this.reducedMotion = false,
    this.captionsEnabled = true,
    this.acousticCueChimes = true,
    this.sensorHapticsEnabled = true,
    this.textScaleFactor = 1.0,
  });

  AccessibilitySettings copyWith({
    bool? highContrast,
    bool? reducedMotion,
    bool? captionsEnabled,
    bool? acousticCueChimes,
    bool? sensorHapticsEnabled,
    double? textScaleFactor,
  }) {
    return AccessibilitySettings(
      highContrast: highContrast ?? this.highContrast,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      captionsEnabled: captionsEnabled ?? this.captionsEnabled,
      acousticCueChimes: acousticCueChimes ?? this.acousticCueChimes,
      sensorHapticsEnabled: sensorHapticsEnabled ?? this.sensorHapticsEnabled,
      textScaleFactor: (textScaleFactor ?? this.textScaleFactor).clamp(0.85, 1.6).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'highContrast': highContrast,
        'reducedMotion': reducedMotion,
        'captionsEnabled': captionsEnabled,
        'acousticCueChimes': acousticCueChimes,
        'sensorHapticsEnabled': sensorHapticsEnabled,
        'textScaleFactor': textScaleFactor,
      };

  factory AccessibilitySettings.fromJson(Map<dynamic, dynamic>? json) {
    if (json == null) return const AccessibilitySettings();
    final rawScale = json['textScaleFactor'];
    final scale = (rawScale is num && rawScale.isFinite)
        ? rawScale.clamp(0.85, 1.6).toDouble()
        : 1.0;

    return AccessibilitySettings(
      highContrast: json['highContrast'] == true,
      reducedMotion: json['reducedMotion'] == true,
      captionsEnabled: json['captionsEnabled'] != false,
      acousticCueChimes: json['acousticCueChimes'] != false,
      sensorHapticsEnabled: json['sensorHapticsEnabled'] != false,
      textScaleFactor: scale,
    );
  }
}

class StageCue {
  final String id;
  final String title;
  final String scriptSummary;
  final int durationSeconds;
  final String? linkedPresetId;
  final bool isOfflineAsset;

  const StageCue({
    required this.id,
    required this.title,
    required this.scriptSummary,
    this.durationSeconds = 30,
    this.linkedPresetId,
    this.isOfflineAsset = true,
  });

  StageCue copyWith({
    String? id,
    String? title,
    String? scriptSummary,
    int? durationSeconds,
    String? linkedPresetId,
    bool? isOfflineAsset,
  }) {
    return StageCue(
      id: id ?? this.id,
      title: title ?? this.title,
      scriptSummary: scriptSummary ?? this.scriptSummary,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      linkedPresetId: linkedPresetId ?? this.linkedPresetId,
      isOfflineAsset: isOfflineAsset ?? this.isOfflineAsset,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'scriptSummary': scriptSummary,
        'durationSeconds': durationSeconds,
        'linkedPresetId': linkedPresetId,
        'isOfflineAsset': isOfflineAsset,
      };

  factory StageCue.fromJson(Map<dynamic, dynamic> json, {int index = 0}) {
    final rawDur = json['durationSeconds'];
    final dur = (rawDur is int && rawDur > 0) ? rawDur : 30;
    return StageCue(
      id: json['id']?.toString() ?? 'cue_${index + 1}',
      title: json['title']?.toString() ?? 'Stage Cue ${index + 1}',
      scriptSummary: json['scriptSummary']?.toString() ?? '',
      durationSeconds: dur,
      linkedPresetId: json['linkedPresetId']?.toString(),
      isOfflineAsset: json['isOfflineAsset'] != false,
    );
  }
}

class AvStageState {
  final List<StageCue> cues;
  final int activeCueIndex;
  final bool isPlaying;
  final int elapsedSecondsInCue;
  final WorkspaceRole role;
  final AccessibilitySettings accessibility;

  const AvStageState({
    this.cues = const <StageCue>[],
    this.activeCueIndex = 0,
    this.isPlaying = false,
    this.elapsedSecondsInCue = 0,
    this.role = WorkspaceRole.faculty,
    this.accessibility = const AccessibilitySettings(),
  });

  StageCue? get currentCue {
    if (cues.isEmpty) return null;
    final clamped = activeCueIndex.clamp(0, cues.length - 1);
    return cues[clamped];
  }

  AvStageState copyWith({
    List<StageCue>? cues,
    int? activeCueIndex,
    bool? isPlaying,
    int? elapsedSecondsInCue,
    WorkspaceRole? role,
    AccessibilitySettings? accessibility,
  }) {
    final nextCues = cues ?? List<StageCue>.from(this.cues);
    final maxIdx = nextCues.isEmpty ? 0 : nextCues.length - 1;
    final nextIdx = (activeCueIndex ?? this.activeCueIndex).clamp(0, maxIdx);
    return AvStageState(
      cues: nextCues,
      activeCueIndex: nextIdx,
      isPlaying: isPlaying ?? this.isPlaying,
      elapsedSecondsInCue: elapsedSecondsInCue ?? this.elapsedSecondsInCue,
      role: role ?? this.role,
      accessibility: accessibility ?? this.accessibility,
    );
  }

  AvStageState play() {
    if (cues.isEmpty) return copyWith(isPlaying: false);
    return copyWith(isPlaying: true);
  }

  AvStageState pause() => copyWith(isPlaying: false);

  AvStageState selectCue(int index) {
    if (cues.isEmpty) return copyWith(activeCueIndex: 0, elapsedSecondsInCue: 0);
    final clamped = index.clamp(0, cues.length - 1);
    return copyWith(activeCueIndex: clamped, elapsedSecondsInCue: 0);
  }

  AvStageState nextCue({bool loop = false}) {
    if (cues.isEmpty) return copyWith(isPlaying: false, activeCueIndex: 0, elapsedSecondsInCue: 0);
    if (activeCueIndex + 1 < cues.length) {
      return copyWith(activeCueIndex: activeCueIndex + 1, elapsedSecondsInCue: 0);
    }
    if (loop) {
      return copyWith(activeCueIndex: 0, elapsedSecondsInCue: 0);
    }
    return copyWith(isPlaying: false, elapsedSecondsInCue: cues[activeCueIndex].durationSeconds);
  }

  AvStageState advanceSeconds(int seconds, {bool loop = false}) {
    if (cues.isEmpty || seconds <= 0) return this;
    final cue = cues[activeCueIndex];
    final nextElapsed = elapsedSecondsInCue + seconds;
    if (nextElapsed < cue.durationSeconds) {
      return copyWith(elapsedSecondsInCue: nextElapsed);
    }
    return nextCue(loop: loop);
  }

  AvStageState switchRole(WorkspaceRole nextRole) {
    return copyWith(role: nextRole);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'cues': cues.map((c) => c.toJson()).toList(),
        'activeCueIndex': activeCueIndex,
        'isPlaying': isPlaying,
        'elapsedSecondsInCue': elapsedSecondsInCue,
        'role': role.name,
        'accessibility': accessibility.toJson(),
      };

  factory AvStageState.fromJson(Map<dynamic, dynamic> json) {
    final rawCues = json['cues'];
    final parsedCues = <StageCue>[];
    if (rawCues is List) {
      for (var i = 0; i < rawCues.length; i++) {
        final item = rawCues[i];
        if (item is Map) {
          parsedCues.add(StageCue.fromJson(item, index: i));
        }
      }
    }

    final rawIdx = json['activeCueIndex'];
    final idx = (rawIdx is int && rawIdx >= 0) ? rawIdx : 0;

    final rawElapsed = json['elapsedSecondsInCue'];
    final elapsed = (rawElapsed is int && rawElapsed >= 0) ? rawElapsed : 0;

    final rawAccess = json['accessibility'];
    final accessMap = rawAccess is Map ? rawAccess : null;

    return AvStageState(
      cues: parsedCues,
      activeCueIndex: idx,
      isPlaying: json['isPlaying'] == true,
      elapsedSecondsInCue: elapsed,
      role: WorkspaceRole.fromName(json['role']?.toString()),
      accessibility: AccessibilitySettings.fromJson(accessMap),
    ).copyWith();
  }
}
