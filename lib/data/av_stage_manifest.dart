enum SceneAssetSource {
  localCanvas,
  simulationLab,
  slideDeck,
  aiGeneratedOptional,
}

class AvStageScene {
  final String sceneId;
  final String title;
  final int durationSeconds;
  final String narration;
  final SceneAssetSource source;
  final String? presetId;

  const AvStageScene({
    required this.sceneId,
    required this.title,
    required this.durationSeconds,
    required this.narration,
    this.source = SceneAssetSource.localCanvas,
    this.presetId,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'sceneId': sceneId,
        'title': title,
        'durationSeconds': durationSeconds,
        'narration': narration,
        'source': source.name,
        'presetId': presetId,
      };

  factory AvStageScene.fromJson(Map<String, dynamic> json) {
    final rawSource = json['source'] as String? ?? 'localCanvas';
    final source = SceneAssetSource.values.firstWhere(
      (s) => s.name == rawSource,
      orElse: () => SceneAssetSource.localCanvas,
    );
    return AvStageScene(
      sceneId: json['sceneId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 15,
      narration: json['narration'] as String? ?? '',
      source: source,
      presetId: json['presetId'] as String?,
    );
  }
}

class AvStageManifest {
  final String projectId;
  final String script;
  final List<AvStageScene> scenes;

  const AvStageManifest({
    required this.projectId,
    required this.script,
    this.scenes = const <AvStageScene>[],
  });

  int get totalDurationSeconds =>
      scenes.fold<int>(0, (sum, scene) => sum + scene.durationSeconds);

  Map<String, dynamic> toModulePatch() => <String, dynamic>{
        'projectId': projectId,
        'script': script,
        'totalDurationSeconds': totalDurationSeconds,
        'scenes': scenes.map((s) => s.toJson()).toList(),
      };

  factory AvStageManifest.fromModuleMap(Map<String, dynamic> map) {
    final rawScenes = map['scenes'] as List<dynamic>? ?? const <dynamic>[];
    return AvStageManifest(
      projectId: map['projectId'] as String? ?? 'av-1',
      script: map['script'] as String? ?? '',
      scenes: rawScenes
          .whereType()
          .map((m) => AvStageScene.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }
}
