import 'package:flutter/material.dart';
import 'package:azie_avc/features/slides/slide_deck_view.dart';
import 'package:azie_avc/state/avc_workspace_controller.dart';

void main() {
  runApp(const AzieAvcApp());
}

class AzieAvcApp extends StatefulWidget {
  const AzieAvcApp({super.key});

  @override
  State<AzieAvcApp> createState() => _AzieAvcAppState();
}

class _AzieAvcAppState extends State<AzieAvcApp> {
  final AvcWorkspaceController _controller = AvcWorkspaceController();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Azie AVC Workspace Shell'),
              subtitle: Text(
                'Sessions: ${_controller.sessions.length} • Polls: ${_controller.polls.length} • Queued: ${_controller.messages.where((m) => m.pendingSync).length}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Use the Slide Deck tab to review seminar slides, speaker notes, and offline status.',
          ),
        ],
      ),
      const SlideDeckView(),
    ];

    return MaterialApp(
      title: 'Azie AVC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Azie AVC')),
        body: pages[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Workspace',
            ),
            NavigationDestination(
              icon: Icon(Icons.slideshow_outlined),
              selectedIcon: Icon(Icons.slideshow),
              label: 'Slide Deck',
            ),
          ],
        ),
      ),
    );
  }
}
