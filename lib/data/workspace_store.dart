import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'azie_archive_codec.dart';
import 'workspace_schema.dart';

class WorkspaceStore {
  final Directory workspaceDir;
  final AziArchiveCodec codec;

  WorkspaceSchema _state;

  WorkspaceStore({
    required this.workspaceDir,
    AziArchiveCodec? codec,
    WorkspaceSchema? initialState,
  })  : codec = codec ?? AziArchiveCodec(),
        _state = initialState ?? const WorkspaceSchema();

  WorkspaceSchema get state => _state;

  File get workspaceJsonFile => File('${workspaceDir.path}/workspace.json');

  Future<WorkspaceSchema> loadWorkspaceJson() async {
    if (!await workspaceJsonFile.exists()) {
      _state = const WorkspaceSchema();
      return _state;
    }
    final raw = await workspaceJsonFile.readAsString();
    _state = WorkspaceSchema.fromJsonString(raw);
    return _state;
  }

  Future<void> saveWorkspaceJson([WorkspaceSchema? nextState]) async {
    if (nextState != null) {
      _state = nextState;
    }
    await workspaceDir.create(recursive: true);
    final tempFile = File('${workspaceDir.path}/workspace.json.tmp');
    await tempFile.writeAsString(_state.toPrettyJson(), flush: true);
    if (await workspaceJsonFile.exists()) {
      await workspaceJsonFile.delete();
    }
    await tempFile.rename(workspaceJsonFile.path);
  }

  Future<File> exportAzieArchive({
    required String passphrase,
    String fileName = 'workspace_backup.azie',
  }) async {
    await workspaceDir.create(recursive: true);
    final bytes = codec.encodeJson(_state.toPrettyJson(), passphrase);
    final archiveFile = File('${workspaceDir.path}/$fileName');
    await archiveFile.writeAsBytes(bytes, flush: true);
    return archiveFile;
  }

  Future<WorkspaceSchema> importAzieArchive({
    required File archiveFile,
    required String passphrase,
    bool persistToWorkspaceJson = true,
  }) async {
    if (!await archiveFile.exists()) {
      throw const AziArchiveException('Archive file does not exist.');
    }
    final Uint8List bytes = await archiveFile.readAsBytes();
    final jsonPayload = codec.decodeJson(bytes, passphrase);
    final restored = WorkspaceSchema.fromJsonString(jsonPayload);
    _state = restored;
    if (persistToWorkspaceJson) {
      await saveWorkspaceJson(restored);
    }
    return restored;
  }

  File get _workspaceJsonFile => File('${workspaceDir.path}/workspace.json');

  Future> loadWorkspaceJsonMap() async {
    final file = _workspaceJsonFile;
    if (!await file.exists()) {
      return <String, dynamic>{};
    }
    final raw = await file.readAsString();
    if (raw.trim().isEmpty) {
      return <String, dynamic>{};
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{};
  }

  Future<void> saveWorkspaceJsonMap(Map<String, dynamic> data) async {
    if (!await workspaceDir.exists()) {
      await workspaceDir.create(recursive: true);
    }
    final file = _workspaceJsonFile;
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(data), flush: true);
    if (await file.exists()) {
      await file.delete();
    }
    await tmp.rename(file.path);
  }
}
