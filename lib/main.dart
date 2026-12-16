import 'package:material_ui/material_ui.dart';
import 'core/branding/azie_avc_brand.dart';
import 'features/workspace/workspace_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AzieAvcApp());
}

class AzieAvcApp extends StatefulWidget {
  const AzieAvcApp({super.key});

  static void setThemeMode(BuildContext context, ThemeMode mode) {
    context.findAncestorStateOfType<_AzieAvcAppState>()?.setThemeMode(mode);
  }

  @override
  State<AzieAvcApp> createState() => _AzieAvcAppState();
}

class _AzieAvcAppState extends State<AzieAvcApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AzieAvcBrand.appName,
      debugShowCheckedModeBanner: false,
      theme: AzieAvcBrand.lightTheme(),
      darkTheme: AzieAvcBrand.darkTheme(),
      themeMode: _themeMode,
      home: WorkspaceHomeScreen(
        isDarkTheme: _themeMode == ThemeMode.dark,
        onToggleTheme: () {
          setThemeMode(
            _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
          );
        },
      ),
    );
  }
}
