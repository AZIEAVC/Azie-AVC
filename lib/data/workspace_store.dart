import 'dart:convert';
import 'dart:io';

import 'azie_backup_service.dart';
import 'workspace_store_backup_bridge.dart';

class WorkspaceStore {
  final String workspaceId;
  final Map<String, Map<String, dynamic>> _modules;

  WorkspaceStore({
    required this.workspaceId,
    Map<String, Map<String, dynamic>>? initialModules,
  }) : _modules = _seedModules(initialModules);

  static Map<String, Map<String, dynamic>> _seedModules(
    Map<String, Map<String, dynamic>>? initial,
  ) {
    final seeded = <String, Map<String, dynamic>>{
      'simulation_lab': <String, dynamic>{
        'activePreset': 'projectile_motion',
        'gravityMs2': 9.81,
        'notes': '',
      },
      'text_to_pages': <String, dynamic>{
        'documentTitle': 'Untitled Notes',
        'pages': >[],
      },
      'slide_deck': <String, dynamic>{
        'deckTitle': 'Lecture Deck',
        'slides': >[],
      },
      'interactive_canvas': <String, dynamic>{
        'strokes': >[],
        'diagrams': >[],
      },
      'av_stage': <String, dynamic>{
        'script': '',
        'clips': >[],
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

  Map<String, Map<String, dynamic>> snapshotModules() {
    return <String, Map<String, dynamic>>{
      for (final key in AzieWorkspaceSnapshot.requiredModules)
        key: Map<String, dynamic>.from(_modules[key] ?? <String, dynamic>{}),
    };
  }

  void updateModule(String moduleKey, Map<String, dynamic> patch) {
    if (!AzieWorkspaceSnapshot.requiredModules.contains(moduleKey)) {
      throw AzieBackupException('Unknown workspace module: $moduleKey');
    }
    final current = Map<String, dynamic>.from(_modules[moduleKey] ?? <String, dynamic>{});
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
    final decoded = jsonDecode(await sourceFile.readAsString());
    if (decoded is! Map<String, dynamic>) {
      throw const AzieBackupException('Invalid local workspace JSON.');
    }
    final rawModules = decoded['modules'];
    if (rawModules is Map) {
      for (final key in AzieWorkspaceSnapshot.requiredModules) {
        if (rawModules[key] is Map) {
          _modules[key] = Map<String, dynamic>.from(rawModules[key] as Map);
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
    _modules
      ..clear()
      ..addAll(_seedModules(snapshot.modules));
  }
}
