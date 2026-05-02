import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../app_dependencies.dart';
import '../constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.dependencies,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  final AppDependencies dependencies;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _version = '${info.version}+${info.buildNumber}');
  }

  Future<void> _clearCache() async {
    await widget.dependencies.cache.clearCache();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Cache cleared.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: widget.darkMode,
            onChanged: widget.onDarkModeChanged,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Clear cache'),
            subtitle: const Text('Store lists and deal results'),
            onTap: _clearCache,
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Disclaimer'),
            subtitle: Text(disclaimer),
          ),
          ListTile(
            leading: const Icon(Icons.tag_outlined),
            title: const Text('App version'),
            subtitle: Text(_version),
          ),
        ],
      ),
    );
  }
}
