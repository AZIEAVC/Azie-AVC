import 'dart:convert';
import 'dart:io';

class WorkspaceStore {
  final String filePath;

  WorkspaceStore({String? customPath})
      : filePath = customPath ?? _defaultWorkspaceFilePath();

  static String _defaultWorkspaceFilePath() {
    final home = Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        Directory.current.path;
    return '$home${Platform.pathSeparator}azie_avc_workspace${Platform.pathSeparator}workspace.json';
  }

  File get file => File(filePath);

  Future<Map<String, dynamic>> loadWorkspace() async {
    try {
      final target = file;
      if (!await target.exists()) {
        final initial = defaultWorkspace();
        await saveWorkspace(initial);
        return initial;
      }

      final raw = await target.readAsString();
      if (raw.trim().isEmpty) {
        return defaultWorkspace();
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return defaultWorkspace();
      }

      return _mergeWithDefaults(decoded);
    } catch (_) {
      return defaultWorkspace();
    }
  }

  Future<void> saveWorkspace(Map<String, dynamic> data) async {
    final target = file;
    await target.parent.create(recursive: true);

    final payload = <String, dynamic>{
      ...data,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };

    const encoder = JsonEncoder.withIndent('  ');
    final tempFile = File('${target.path}.tmp');
    await tempFile.writeAsString(encoder.convert(payload), flush: true);
    if (await target.exists()) {
      await target.delete();
    }
    await tempFile.rename(target.path);
  }

  Future<Map<String, dynamic>> saveModuleState(
    String moduleKey,
    Map<String, dynamic> moduleState,
  ) => updateModuleState(moduleKey, moduleState);

  Future<Map<String, dynamic>> updateModuleState(
    String moduleKey,
    Map<String, dynamic> moduleState,
  ) async {
    final current = await loadWorkspace();
    final modules = Map<String, dynamic>.from(
      (current['modules'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
    );
    modules[moduleKey] = {
      ...(modules[moduleKey] is Map
          ? Map<String, dynamic>.from(modules[moduleKey] as Map)
          : <String, dynamic>{}),
      ...moduleState,
      'savedAt': DateTime.now().toUtc().toIso8601String(),
    };
    current['modules'] = modules;
    await saveWorkspace(current);
    return current;
  }

  Map<String, dynamic> _mergeWithDefaults(Map<String, dynamic> raw) {
    final defaults = defaultWorkspace();
    final rawModules = raw['modules'] is Map
        ? Map<String, dynamic>.from(raw['modules'] as Map)
        : <String, dynamic>{};
    final defaultModules =
        Map<String, dynamic>.from(defaults['modules'] as Map);

    return {
      ...defaults,
      ...raw,
      'modules': {
        ...defaultModules,
        ...rawModules,
      },
    };
  }

  static Map<String, dynamic> defaultWorkspace() {
    final now = DateTime.now().toUtc().toIso8601String();
    return {
      'schemaVersion': 1,
      'projectName': 'Azie AVC',
      'activeModule': 'simulation_lab',
      'createdAt': now,
      'updatedAt': now,
      'modules': {
        'simulation_lab': {
          'amplitude': 18.0,
          'frequency': 1.4,
          'damping': 0.12,
          'scrubFraction': 1.0,
        },
        'text_to_pages': {
          'sourceText': '',
          'pageSizeChars': 650,
          'currentPage': 0,
        },
        'slide_deck': {
          'currentSlide': 0,
          'slides': [],
        },
        'interactive_canvas': {
          'strokes': [],
        },
      },
    };
  }

  Future<String> exportWorkspaceJson() async {
    final data = await loadWorkspace();
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data);
  }

  Future<Map<String, dynamic>> importWorkspaceJson(String rawJson) async {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Workspace JSON is empty.');
    }
    final decoded = jsonDecode(trimmed);
    if (decoded is! Map) {
      throw const FormatException('Workspace JSON must be a JSON object.');
    }
    final normalized = _mergeWithDefaults(Map<String, dynamic>.from(decoded));
    await saveWorkspace(normalized);
    return normalized;
  }
}
