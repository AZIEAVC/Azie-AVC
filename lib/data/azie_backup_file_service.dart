import 'dart:io';

import 'azie_backup_service.dart';
import 'workspace_store.dart';

typedef AzieShareCallback = Future<void> Function(
  File file, {
  String? subject,
  String? text,
});

class AzieBackupFileService {
  static const String fileExtension = '.azie';

  final Directory baseDirectory;
  final AzieShareCallback? shareHandler;

  const AzieBackupFileService({
    required this.baseDirectory,
    this.shareHandler,
  });

  static String sanitizeFileName(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^[._]+|[._]+$'), '');
    final base = cleaned.isEmpty ? 'azie_workspace' : cleaned;
    return base.endsWith(fileExtension) ? base : '$base$fileExtension';
  }

  static String buildTimestampedFileName(
    String workspaceId, {
    DateTime? timestampUtc,
  }) {
    final ts = (timestampUtc ?? DateTime.now().toUtc())
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    return sanitizeFileName('${workspaceId}_$ts$fileExtension');
  }

  Future<Directory> ensureBackupDirectory() async {
    if (!await baseDirectory.exists()) {
      await baseDirectory.create(recursive: true);
    }
    return baseDirectory;
  }

  Future<File> saveEncryptedBackup({
    required WorkspaceStore store,
    required String passphrase,
    String? customFileName,
  }) async {
    final dir = await ensureBackupDirectory();
    final payload = await store.exportEncryptedArchive(passphrase);
    final fileName = customFileName == null || customFileName.trim().isEmpty
        ? buildTimestampedFileName(store.workspaceId)
        : sanitizeFileName(customFileName);

    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(payload, flush: true);
    return file;
  }

  Future<List<File>> listBackups() async {
    if (!await baseDirectory.exists()) {
      return const <File>[];
    }
    final entries = await baseDirectory.list(followLinks: false).toList();
    final files = entries
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith(fileExtension))
        .toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<AzieWorkspaceSnapshot> openBackupFile({
    required File file,
    required String passphrase,
  }) async {
    if (!await file.exists()) {
      throw AzieBackupException('Backup file not found: ${file.path}');
    }
    final payload = await file.readAsString();
    return AzieBackupService.importBackup(
      payload: payload,
      passphrase: passphrase,
    );
  }

  Future<void> openAndRestoreIntoStore({
    required File file,
    required WorkspaceStore store,
    required String passphrase,
  }) async {
    final snapshot = await openBackupFile(file: file, passphrase: passphrase);
    await store.restoreEncryptedArchive(
      archivePayload: await AzieBackupService.exportBackup(
        snapshot: snapshot,
        passphrase: passphrase,
      ),
      passphrase: passphrase,
    );
  }

  Future<void> shareBackupFile(
    File file, {
    String? subject,
    String? text,
  }) async {
    if (!await file.exists()) {
      throw AzieBackupException('Cannot share missing backup file: ${file.path}');
    }
    final handler = shareHandler;
    if (handler == null) {
      throw const AzieBackupException(
        'No share handler configured. Pass a ShareHandler (e.g. share_plus).',
      );
    }
    await handler(
      file,
      subject: subject ?? 'AZIE AVC Encrypted Backup',
      text: text ?? 'Offline .azie workspace archive (${file.uri.pathSegments.last}).',
    );
  }
}
