import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsKeys {
  SharedPrefsKeys._();
  static const String isUserLoggedIn = 'is_user_logged_in';
  static const String userPhoneKey = 'user_phone';
  static const String userNameKey = 'user_name';
  static const String userIdKey = 'user_id';
  static const String organizationIdKey = 'organization_id';
}

class AppSharedPrefs {
  final SharedPreferences _sharedPreferences;

  AppSharedPrefs({required this._sharedPreferences});

  Future<void> saveUserSession({
    required String userId,
    required String name,
    required String phone,
    String? organizationId,
  }) async {
    await _sharedPreferences.setBool(SharedPrefsKeys.isUserLoggedIn, true);
    await _sharedPreferences.setString(SharedPrefsKeys.userPhoneKey, phone);
    await _sharedPreferences.setString(SharedPrefsKeys.userNameKey, name);
    await _sharedPreferences.setString(SharedPrefsKeys.userIdKey, userId);
    if (organizationId == null || organizationId.trim().isEmpty) {
      await _sharedPreferences.remove(SharedPrefsKeys.organizationIdKey);
    } else {
      await _sharedPreferences.setString(
        SharedPrefsKeys.organizationIdKey,
        organizationId.trim(),
      );
    }
  }

  bool isUserLoggedIn() {
    return _sharedPreferences.getBool(SharedPrefsKeys.isUserLoggedIn) ?? false;
  }

  String? getUserName() {
    return _sharedPreferences.getString(SharedPrefsKeys.userNameKey);
  }

  String? getUserPhone() {
    return _sharedPreferences.getString(SharedPrefsKeys.userPhoneKey);
  }

  String? getUserId() {
    return _sharedPreferences.getString(SharedPrefsKeys.userIdKey);
  }

  String? getOrganizationId() =>
      _sharedPreferences.getString(SharedPrefsKeys.organizationIdKey);

  Future<void> removeSession() async {
    await _sharedPreferences.remove(SharedPrefsKeys.isUserLoggedIn);
    await _sharedPreferences.remove(SharedPrefsKeys.userPhoneKey);
    await _sharedPreferences.remove(SharedPrefsKeys.userNameKey);
    await _sharedPreferences.remove(SharedPrefsKeys.userIdKey);
    await _sharedPreferences.remove(SharedPrefsKeys.organizationIdKey);
  }
}
