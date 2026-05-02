import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  CacheService(this._preferences);

  static const cachePrefix = 'cache:';

  final SharedPreferences _preferences;

  Future<String?> getString(String key, Duration maxAge) async {
    final savedAt = _preferences.getInt('$key:savedAt');
    if (savedAt == null) return null;

    final age = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(savedAt),
    );
    if (age > maxAge) return null;
    return _preferences.getString(key);
  }

  Future<void> setString(String key, String value) async {
    await _preferences.setString(key, value);
    await _preferences.setInt(
      '$key:savedAt',
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> clearCache() async {
    final keys = _preferences
        .getKeys()
        .where((key) => key.startsWith(cachePrefix))
        .toList();
    for (final key in keys) {
      await _preferences.remove(key);
    }
  }
}
