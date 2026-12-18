import 'dart:convert';
import 'dart:io';

import '../security/azie_safety_guard.dart';
import 'azie_backup_service.dart';
import 'workspace_store_backup_bridge.dart';

class WorkspaceStore {
  final String workspaceId;
  final AzieSafetyGuard safetyGuard;
  final Map<String, Map<String, dynamic> _modules;

  WorkspaceStore({
    required this.workspaceId,
    AzieSafetyGuard? safetyGuard,
    Map<String, Map<String, dynamic>? initialModules,
  })  : safetyGuard = safetyGuard ?? AzieSafetyGuard(),
        _modules = _seedModules(initialModules);

  static Map<String, Map<String, dynamic> _seedModules(
    Map<String, Map<String, dynamic>? initial,
  ) {
    final seeded = <String, Map<String, dynamic>{
      'simulation_lab': <String, dynamic>{
        'activePreset': 'projectile_motion',
        'gravityMs2': 9.81,
        'notes': '',
      },
      'text_to_pages': <String, dynamic>{
        'documentTitle': 'Untitled Notes',
        'pages': <Map<String, dynamic>[],
      },
      'slide_deck': <String, dynamic>{
        'deckTitle': 'Lecture Deck',
        'slides': <Map<String, dynamic>[],
      },
      'interactive_canvas': <String, dynamic>{
        'strokes': <Map<String, dynamic>[],
        'diagrams': <Map<String, dynamic>[],
      },
      'av_stage': <String, dynamic>{
        'script': '',
        'clips': <Map<String, dynamic>[],
      },
    };
    if (initial != null) {
      for (final key in AzieWorkspaceSnapshot.requiredModules) {
        if (initial[key] != null) {
          seeded[key] = Map<String, dynamic>.from(initial[key]!);
        }
      }
    }
    return seeded;
  }

  void _assertModuleSafe(String moduleKey, Object? value) {
    if (value is String) {
      final report = safetyGuard.scanEducationalText(value);
      if (report.isBlocked) {
        throw AzieBackupException(
          'Blocked unsafe content in $moduleKey: ${report.reasons.join('; ')}',
        );
      }
      return;
    }
    if (value is Map) {
      for (final entry in value.entries) {
        _assertModuleSafe(moduleKey, entry.key);
        _assertModuleSafe(moduleKey, entry.value);
      }
      return;
    }
    if (value is Iterable) {
      for (final item in value) {
        _assertModuleSafe(moduleKey, item);
      }
    }
  }

  Map<String, Map<String, dynamic> snapshotModules() {
    return <String, Map<String, dynamic>{
      for (final key in AzieWorkspaceSnapshot.requiredModules)
        key: Map<String, dynamic>.from(_modules[key] ?? <String, dynamic>{}),
    };
  }

  void updateModule(String moduleKey, Map<String, dynamic> patch) {
    if (!AzieWorkspaceSnapshot.requiredModules.contains(moduleKey)) {
      throw AzieBackupException('Unknown workspace module: $moduleKey');
    }
    _assertModuleSafe(moduleKey, patch);
    final current =
        Map<String, dynamic>.from(_modules[moduleKey] ?? <String, dynamic>{});
    current.addAll(patch);
    _modules[moduleKey] = current;
  }

  Future<void> saveLocalJson(File targetFile) async {
    await targetFile.parent.create(recursive: true);
    final payload = <String, dynamic>{
      'workspaceId': workspaceId,
      'savedAtUtc': DateTime.now().toUtc().toIso8601String(),
      'modules': snapshotModules(),
    };
    await targetFile.writeAsString(jsonEncode(payload));
  }

  Future<void> loadLocalJson(File sourceFile) async {
    if (!await sourceFile.exists()) return;
    final fileReport = await safetyGuard.scanFile(sourceFile);
    if (fileReport.isBlocked) {
      throw AzieBackupException(
        'Blocked unsafe workspace JSON: ${fileReport.reasons.join('; ')}',
      );
    }
    final decoded = jsonDecode(await sourceFile.readAsString());
    if (decoded is! Map<String, dynamic>) {
      throw const AzieBackupException('Invalid local workspace JSON.');
    }
    final rawModules = decoded['modules'];
    if (rawModules is Map) {
      for (final key in AzieWorkspaceSnapshot.requiredModules) {
        if (rawModules[key] is Map) {
          final candidate = Map<String, dynamic>.from(rawModules[key] as Map);
          _assertModuleSafe(key, candidate);
          _modules[key] = candidate;
        }
      }
    }
  }

  Future<String> exportEncryptedArchive(String passphrase) {
    return WorkspaceStoreBackupBridge.exportWorkspaceArchive(
      workspaceId: workspaceId,
      rawModules: snapshotModules(),
      passphrase: passphrase,
    );
  }

  Future<void> restoreEncryptedArchive({
    required String archivePayload,
    required String passphrase,
  }) async {
    final snapshot = await WorkspaceStoreBackupBridge.importWorkspaceArchive(
      archivePayload: archivePayload,
      passphrase: passphrase,
    );
    for (final key in AzieWorkspaceSnapshot.requiredModules) {
      if (snapshot.modules[key] != null) {
        _assertModuleSafe(key, snapshot.modules[key]);
      }
    }
    _modules
      ..clear()
      ..addAll(_seedModules(snapshot.modules));
  }
}
