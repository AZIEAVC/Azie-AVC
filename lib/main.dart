import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'data/workspace_store.dart';
import 'screens/workspace_home_screen.dart';

Future<Directory> resolveWorkspaceDirectory() async {
  try {
    final docsDir = await getApplicationDocumentsDirectory();
    final workspaceDir = Directory('${docsDir.path}/azie_avc_workspace');
    await workspaceDir.create(recursive: true);
    return workspaceDir;
  } on UnsupportedError {
    final fallback = Directory(
      '${Directory.systemTemp.path}/azie_avc_workspace',
    );
    await fallback.create(recursive: true);
    return fallback;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final workspaceDir = await resolveWorkspaceDirectory();
  final store = WorkspaceStore(workspaceDir: workspaceDir);
  runApp(AzieAvcApp(store: store));
}

class AzieAvcApp extends StatelessWidget {
  final WorkspaceStore store;

  const AzieAvcApp({
    super.key,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Azie AVC',
      debugShowCheckedModeBanner: false,
      home: WorkspaceHomeScreen(store: store),
    );
  }
}
