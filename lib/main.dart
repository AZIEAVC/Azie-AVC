import 'package:flutter/material.dart';
import 'app/app_shell.dart';
import 'app/app_theme.dart';

void main() {
  runApp(const AzieAvcApp());
}

class AzieAvcApp extends StatelessWidget {
  const AzieAvcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Azie AVC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
