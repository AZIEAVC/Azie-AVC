enum NativeTransportMode {
  localLanMesh,
  directPeerOrSelfHostedRelay,
  lowBandwidthAudioAndSync,
  offlineLocalStage,
}

enum SessionMediaRole {
  programOutput,
  previewFeed,
  participantCamera,
  screenOrLabFeed,
  audioStemOnly,
}

class NativeStreamEndpoint {
  final String endpointId;
  final String displayName;
  final String siteLabel;
  final SessionMediaRole role;
  final int targetBitrateKbps;
  final bool isLocalNetwork;

  const NativeStreamEndpoint({
    required this.endpointId,
    required this.displayName,
    required this.siteLabel,
    required this.role,
    this.targetBitrateKbps = 600,
    this.isLocalNetwork = false,
  });

  Map<String, dynamic> toMap() => {
        'endpointId': endpointId,
        'displayName': displayName,
        'siteLabel': siteLabel,
        'role': role.name,
        'targetBitrateKbps': targetBitrateKbps,
        'isLocalNetwork': isLocalNetwork,
      };
}

class IndependentAvSessionConfig {
  final NativeTransportMode transportMode;
  final bool allowExternalPlatformBridges;
  final bool localRecordingEnabled;
  final bool autoFallbackToAudioSync;
  final String selfHostedEndpointUrl;
  final List<NativeStreamEndpoint> endpoints;

  const IndependentAvSessionConfig({
    this.transportMode = NativeTransportMode.localLanMesh,
    this.allowExternalPlatformBridges = false,
    this.localRecordingEnabled = true,
    this.autoFallbackToAudioSync = true,
    this.selfHostedEndpointUrl = '',
    this.endpoints = const [],
  });

  bool get isFullyStandalone => !allowExternalPlatformBridges;

  IndependentAvSessionConfig copyWith({
    NativeTransportMode? transportMode,
    bool? allowExternalPlatformBridges,
    bool? localRecordingEnabled,
    bool? autoFallbackToAudioSync,
    String? selfHostedEndpointUrl,
    List<NativeStreamEndpoint>? endpoints,
  }) {
    return IndependentAvSessionConfig(
      transportMode: transportMode ?? this.transportMode,
      allowExternalPlatformBridges:
          allowExternalPlatformBridges ?? this.allowExternalPlatformBridges,
      localRecordingEnabled:
          localRecordingEnabled ?? this.localRecordingEnabled,
      autoFallbackToAudioSync:
          autoFallbackToAudioSync ?? this.autoFallbackToAudioSync,
      selfHostedEndpointUrl:
          selfHostedEndpointUrl ?? this.selfHostedEndpointUrl,
      endpoints: endpoints ?? this.endpoints,
    );
  }

  Map<String, dynamic> toMap() => {
        'transportMode': transportMode.name,
        'allowExternalPlatformBridges': allowExternalPlatformBridges,
        'localRecordingEnabled': localRecordingEnabled,
        'autoFallbackToAudioSync': autoFallbackToAudioSync,
        'selfHostedEndpointUrl': selfHostedEndpointUrl,
        'endpoints': endpoints.map((e) => e.toMap()).toList(),
      };
}
