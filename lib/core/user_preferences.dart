import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  UserPreferences(this._preferences);

  static const _userNameKey = 'user_name';
  final SharedPreferencesAsync _preferences;

  Future<String> readName() async {
    return await _preferences.getString(_userNameKey) ?? 'Estudiante';
  }

  Future<void> saveName(String name) async {
    await _preferences.setString(_userNameKey, name.trim());
  }
}
