import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_dependencies.dart';
import 'constants.dart';
import 'screens/main_shell_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(ClearanceDealsApp(preferences: preferences));
}

class ClearanceDealsApp extends StatefulWidget {
  const ClearanceDealsApp({
    super.key,
    required this.preferences,
  });

  final SharedPreferences preferences;

  @override
  State<ClearanceDealsApp> createState() => _ClearanceDealsAppState();
}

class _ClearanceDealsAppState extends State<ClearanceDealsApp> {
  late final AppDependencies _dependencies;
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _dependencies = AppDependencies.fromPreferences(widget.preferences);
    _darkMode = _dependencies.settings.getDarkMode();
  }

  Future<void> _setDarkMode(bool enabled) async {
    await _dependencies.settings.setDarkMode(enabled);
    setState(() => _darkMode = enabled);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.red.shade700);
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        cardTheme: const CardThemeData(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red.shade500,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: MainShellScreen(
        dependencies: _dependencies,
        darkMode: _darkMode,
        onDarkModeChanged: _setDarkMode,
      ),
    );
  }
}
