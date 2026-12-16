enum AvSessionMode {
  classroom,
  managerialMeeting,
  broadcastStudio,
  podcastSession,
  filmProduction,
}

enum StageCompositeLayout {
  sharedAuditorium,
  splitStage,
  speakerSpotlight,
  productionDesk,
}

class ParticipantNode {
  final String id;
  final String name;
  final String locationLabel;
  final String roleLabel;
  final bool isOnStage;
  final bool isMuted;

  const ParticipantNode({
    required this.id,
    required this.name,
    required this.locationLabel,
    required this.roleLabel,
    this.isOnStage = true,
    this.isMuted = false,
  });

  ParticipantNode copyWith({
    String? id,
    String? name,
    String? locationLabel,
    String? roleLabel,
    bool? isOnStage,
    bool? isMuted,
  }) {
    return ParticipantNode(
      id: id ?? this.id,
      name: name ?? this.name,
      locationLabel: locationLabel ?? this.locationLabel,
      roleLabel: roleLabel ?? this.roleLabel,
      isOnStage: isOnStage ?? this.isOnStage,
      isMuted: isMuted ?? this.isMuted,
    );
  }

  factory ParticipantNode.fromMap(Map<dynamic, dynamic> map) {
    return ParticipantNode(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? 'Participant',
      locationLabel: (map['locationLabel'] as String?) ?? 'Bahir Dar Lab',
      roleLabel: (map['roleLabel'] as String?) ?? 'Speaker',
      isOnStage: (map['isOnStage'] as bool?) ?? true,
      isMuted: (map['isMuted'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'locationLabel': locationLabel,
        'roleLabel': roleLabel,
        'isOnStage': isOnStage,
        'isMuted': isMuted,
      };
}

class AvStageState {
  final AvSessionMode mode;
  final StageCompositeLayout layout;
  final int maxStageSlots;
  final bool unifiedLightingMatch;
  final bool liveCaptionsEnabled;
  final List<ParticipantNode> participants;

  const AvStageState({
    this.mode = AvSessionMode.classroom,
    this.layout = StageCompositeLayout.sharedAuditorium,
    this.maxStageSlots = 6,
    this.unifiedLightingMatch = true,
    this.liveCaptionsEnabled = true,
    this.participants = const [
      ParticipantNode(
        id: 'host_bdr_1',
        name: 'Lead Instructor',
        locationLabel: 'Bahir Dar Main Lab',
        roleLabel: 'Host',
        isOnStage: true,
        isMuted: false,
      ),
      ParticipantNode(
        id: 'student_bdr_2',
        name: 'Grade 11 Physics Group',
        locationLabel: 'Dormitory Study Hub',
        roleLabel: 'Co-Presenter',
        isOnStage: true,
        isMuted: false,
      ),
    ],
  });

  factory AvStageState.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return const AvStageState();

    final modeName = (map['mode'] as String?) ?? AvSessionMode.classroom.name;
    final layoutName =
        (map['layout'] as String?) ?? StageCompositeLayout.sharedAuditorium.name;

    final rawList = map['participants'];
    final parsedParticipants = rawList is List
        ? rawList
            .whereType>()
            .map((m) => ParticipantNode.fromMap(m))
            .toList()
        : const AvStageState().participants;

    return AvStageState(
      mode: AvSessionMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => AvSessionMode.classroom,
      ),
      layout: StageCompositeLayout.values.firstWhere(
        (l) => l.name == layoutName,
        orElse: () => StageCompositeLayout.sharedAuditorium,
      ),
      maxStageSlots: ((map['maxStageSlots'] as num?)?.toInt() ?? 6).clamp(1, 16),
      unifiedLightingMatch: (map['unifiedLightingMatch'] as bool?) ?? true,
      liveCaptionsEnabled: (map['liveCaptionsEnabled'] as bool?) ?? true,
      participants: parsedParticipants,
    );
  }

  Map<String, dynamic> toMap() => {
        'mode': mode.name,
        'layout': layout.name,
        'maxStageSlots': maxStageSlots,
        'unifiedLightingMatch': unifiedLightingMatch,
        'liveCaptionsEnabled': liveCaptionsEnabled,
        'participants': participants.map((p) => p.toMap()).toList(),
      };
}
