import 'package:material_ui/material_ui.dart';
import '../core/persistence/workspace_store.dart';
import '../features/workspace/workspace_home_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final WorkspaceStore _store = WorkspaceStore();
  bool _isDarkTheme = false;

  @override
  Widget build(BuildContext context) {
    return WorkspaceHomeScreen(
      workspaceStore: _store,
      isDarkTheme: _isDarkTheme,
      onToggleTheme: () {
        setState(() => _isDarkTheme = !_isDarkTheme);
      },
    );
  }
}
