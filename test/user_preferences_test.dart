import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:taskflow/core/user_preferences.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() {
    SharedPreferencesAsyncPlatform.instance = null;
  });

  test('uses the default name when no preference has been saved', () async {
    final preferences = UserPreferences(SharedPreferencesAsync());

    expect(await preferences.readName(), 'Estudiante');
  });

  test('trims and retrieves the saved name from a new instance', () async {
    final preferences = UserPreferences(SharedPreferencesAsync());
    await preferences.saveName('  Ana Pérez  ');

    expect(
      await UserPreferences(SharedPreferencesAsync()).readName(),
      'Ana Pérez',
    );
  });
}
