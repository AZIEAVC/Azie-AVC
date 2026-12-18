import 'dart:io';

import 'package:flutter/material.dart';

import '../data/azie_backup_file_service.dart';
import '../data/azie_backup_service.dart';
import '../data/workspace_store.dart';

class AzieBackupSheet extends StatefulWidget {
  final WorkspaceStore store;
  final AzieBackupFileService fileService;
  final VoidCallback? onRestored;

  const AzieBackupSheet({
    super.key,
    required this.store,
    required this.fileService,
    this.onRestored,
  });

  @override
  State<AzieBackupSheet> createState() => _AzieBackupSheetState();
}

class _AzieBackupSheetState extends State<AzieBackupSheet> {
  final _passphraseController = TextEditingController();
  final _fileNameController = TextEditingController();
  final _payloadController = TextEditingController();

  List<File> _backups = const <File>[];
  File? _selectedFile;
  bool _busy = false;
  String? _status;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _refreshBackups();
  }

  @override
  void dispose() {
    _passphraseController.dispose();
    _fileNameController.dispose();
    _payloadController.dispose();
    super.dispose();
  }

  Future<void> _refreshBackups() async {
    try {
      final files = await widget.fileService.listBackups();
      if (!mounted) return;
      setState(() {
        _backups = files;
        if (_selectedFile != null &&
            !files.any((f) => f.path == _selectedFile!.path)) {
          _selectedFile = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _status = e.toString();
      });
    }
  }

  Future<void> _saveBackupFile() async {
    setState(() {
      _busy = true;
      _status = null;
      _isError = false;
    });
    try {
      final file = await widget.fileService.saveEncryptedBackup(
        store: widget.store,
        passphrase: _passphraseController.text,
        customFileName: _fileNameController.text,
      );
      _payloadController.text = await file.readAsString();
      await _refreshBackups();
      if (!mounted) return;
      setState(() {
        _selectedFile = file;
        _status = 'Saved ${file.uri.pathSegments.last}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _status = e.toString();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreSelectedOrPayload() async {
    setState(() {
      _busy = true;
      _status = null;
      _isError = false;
    });
    try {
      final pass = _passphraseController.text;
      if (_selectedFile != null) {
        final snapshot = await widget.fileService.openBackupFile(
          file: _selectedFile!,
          passphrase: pass,
        );
        await widget.store.restoreEncryptedArchive(
          archivePayload: await _selectedFile!.readAsString(),
          passphrase: pass,
        );
        widget.onRestored?.call();
        if (!mounted) return;
        setState(() {
          _status =
              'Restored ${snapshot.workspaceId} from ${_selectedFile!.uri.pathSegments.last}';
        });
      } else {
        await widget.store.restoreEncryptedArchive(
          archivePayload: _payloadController.text.trim(),
          passphrase: pass,
        );
        widget.onRestored?.call();
        if (!mounted) return;
        setState(() {
          _status = 'Restored workspace from pasted .azie payload.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _status = e.toString();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareSelectedFile() async {
    final target = _selectedFile;
    if (target == null) {
      setState(() {
        _isError = true;
        _status = 'Select or save an .azie backup file first.';
      });
      return;
    }
    setState(() {
      _busy = true;
      _status = null;
      _isError = false;
    });
    try {
      await widget.fileService.shareBackupFile(target);
      if (!mounted) return;
      setState(() {
        _status = 'Shared ${target.uri.pathSegments.last}';
      });
    } on AzieBackupException catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _status = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _status = e.toString();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '.azie Backup Manager',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh backup list',
                  onPressed: _busy ? null : _refreshBackups,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passphraseController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Vault Passphrase (min 8 chars)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _fileNameController,
              decoration: const InputDecoration(
                labelText: 'Optional File Name (e.g. kinematics_v1)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _saveBackupFile,
                    icon: const Icon(Icons.save_alt),
                    label: const Text('Save .azie'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _restoreSelectedOrPayload,
                    icon: const Icon(Icons.restore),
                    label: const Text('Restore'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Share selected .azie file',
                  onPressed: _busy ? null : _shareSelectedFile,
                  icon: const Icon(Icons.share),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Saved Files (${_backups.length})',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            if (_backups.isEmpty)
              const Text('No local .azie files in backup folder yet.')
            else
              DropdownButtonFormField<String>(
                value: _selectedFile?.path,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Pick .azie Backup',
                ),
                items: _backups.map((file) {
                  final name = file.uri.pathSegments.last;
                  return DropdownMenuItem<String>(
                    value: file.path,
                    child: Text(name, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: _busy
                    ? null
                    : (path) async {
                        if (path == null) return;
                        final file = File(path);
                        final content = await file.readAsString();
                        if (!mounted) return;
                        setState(() {
                          _selectedFile = file;
                          _payloadController.text = content;
                          _status = 'Selected $path'.split('/').last;
                          _isError = false;
                        });
                      },
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _payloadController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Fallback / Preview .azie JSON Envelope',
                border: OutlineInputBorder(),
              ),
            ),
            if (_status != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _status!,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _isError ? Colors.red.shade700 : Colors.green.shade800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
