import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  LocalStorage(this._preferences);

  final SharedPreferences _preferences;

  Future<String?> readString(String key) async {
    return _preferences.getString(key);
  }

  Future<void> writeString(String key, String value) async {
    final saved = await _preferences.setString(key, value);
    if (!saved) {
      throw Exception('Could not save local data.');
    }
  }

  Future<void> remove(String key) async {
    final removed = await _preferences.remove(key);
    if (!removed) {
      throw Exception('Could not remove local data.');
    }
  }
}
