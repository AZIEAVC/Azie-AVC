import 'dart:io';

class WorkspaceStoreBackupBridge {
  static Future<File> exportWorkspaceArchive({
    required String workspaceId,
    required Map<String, dynamic> payload,
    String? outputPath,
  }) async {
    throw UnimplementedError('WorkspaceStoreBackupBridge.exportWorkspaceArchive');
  }

  static Future> importWorkspaceArchive(String archivePath) async {
    throw UnimplementedError('WorkspaceStoreBackupBridge.importWorkspaceArchive');
  }
}
