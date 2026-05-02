import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  SettingsRepository(this._preferences);

  static const _darkModeKey = 'settings:darkMode';
  static const _lastRetailerKey = 'settings:lastRetailer';

  final SharedPreferences _preferences;

  bool getDarkMode() => _preferences.getBool(_darkModeKey) ?? false;

  Future<void> setDarkMode(bool enabled) async {
    await _preferences.setBool(_darkModeKey, enabled);
  }

  String? getLastRetailerId() => _preferences.getString(_lastRetailerKey);

  Future<void> setLastRetailerId(String retailerId) async {
    await _preferences.setString(_lastRetailerKey, retailerId);
  }
}
