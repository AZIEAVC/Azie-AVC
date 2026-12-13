import 'package:flutter/material.dart';
import 'state/avc_workspace_controller.dart';
import 'ui/avc_hub_view.dart';
import 'ui/avc_governance_and_bridge_view.dart';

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
  int _tabIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AvcHubView(controller: _controller),
      AvcGovernanceAndBridgeView(controller: _controller),
    ];

    return MaterialApp(
      title: 'Azie AVC Workspace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Azie AVC'),
        ),
        body: pages[_tabIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.video_call_outlined),
              selectedIcon: Icon(Icons.video_call),
              label: 'AVC Hub',
            ),
            NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              selectedIcon: Icon(Icons.shield),
              label: 'Security & Bridge',
            ),
          ],
        ),
      ),
    );
  }
}
