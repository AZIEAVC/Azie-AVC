import 'dart:io';

import 'package:flutter/material.dart';

import 'data/azie_backup_file_service.dart';
import 'data/workspace_store.dart';
import 'screens/simulation_lab_screen.dart';
import 'widgets/azie_backup_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AzieAvcApp());
}

class AzieAvcApp extends StatefulWidget {
  const AzieAvcApp({super.key});

  @override
  State<AzieAvcApp> createState() => _AzieAvcAppState();
}

class _AzieAvcAppState extends State<AzieAvcApp> {
  final WorkspaceStore _store = WorkspaceStore(workspaceId: 'azie-avc-v1');
  late final AzieBackupFileService _fileService = AzieBackupFileService(
    baseDirectory: Directory('${Directory.systemTemp.path}/azie_avc_backups'),
  );

  int _tabIndex = 0;

  void _openBackupSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AzieBackupSheet(
        store: _store,
        fileService: _fileService,
        onRestored: () => setState(() {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      SimulationLabScreen(store: _store, onSaved: () => setState(() {})),
      _ModuleSummaryPage(
        title: 'Text-to-Pages • የጽሑፍ ወደ ገጽ',
        moduleKey: 'text_to_pages',
        store: _store,
      ),
      _ModuleSummaryPage(
        title: 'Slide Deck • የተንሸራታች ስብስብ',
        moduleKey: 'slide_deck',
        store: _store,
      ),
      _ModuleSummaryPage(
        title: 'Interactive Canvas • መስተጋብራዊ ሰሌዳ',
        moduleKey: 'interactive_canvas',
        store: _store,
      ),
      _ModuleSummaryPage(
        title: 'AV Stage • የድምፅና ቪዲዮ መድረክ',
        moduleKey: 'av_stage',
        store: _store,
      ),
    ];

    return MaterialApp(
      title: 'Azie AVC • አዜ የድምፅና የቪዲዮ ማዕከል',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0047AB)),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: pages[_tabIndex],
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openBackupSheet,
          icon: const Icon(Icons.lock),
          label: const Text('.azie Vault'),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
          destinations: const <NavigationDestination>[
            NavigationDestination(icon: Icon(Icons.science), label: 'Sim Lab'),
            NavigationDestination(icon: Icon(Icons.article), label: 'Pages'),
            NavigationDestination(icon: Icon(Icons.slideshow), label: 'Slides'),
            NavigationDestination(icon: Icon(Icons.draw), label: 'Canvas'),
            NavigationDestination(icon: Icon(Icons.movie), label: 'AV Stage'),
          ],
        ),
      ),
    );
  }
}

class _ModuleSummaryPage extends StatelessWidget {
  final String title;
  final String moduleKey;
  final WorkspaceStore store;

  const _ModuleSummaryPage({
    required this.title,
    required this.moduleKey,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    final data = store.snapshotModules()[moduleKey] ?? const <String, dynamic>{};
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: data.entries
              .map(
                (e) => Card(
                  child: ListTile(
                    title: Text(e.key),
                    subtitle: Text(e.value.toString()),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
