import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class StorageService {
  final SharedPreferences _preferences;

  StorageService(this._preferences);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // First time check for Onboarding
  bool isFirstTime() {
    return _preferences.getBool(AppConstants.keyIsFirstTime) ?? true;
  }

  Future<void> setFirstTimeCompleted() async {
    await _preferences.setBool(AppConstants.keyIsFirstTime, false);
  }

  // Cached User Data
  Future<void> saveUserData({
    required String userId,
    required String email,
    required String name,
  }) async {
    await _preferences.setString(AppConstants.keyUserId, userId);
    await _preferences.setString(AppConstants.keyUserEmail, email);
    await _preferences.setString(AppConstants.keyUserName, name);
  }

  String? getUserId() => _preferences.getString(AppConstants.keyUserId);
  String? getUserEmail() => _preferences.getString(AppConstants.keyUserEmail);
  String? getUserName() => _preferences.getString(AppConstants.keyUserName);

  Future<void> clearAuth() async {
    await _preferences.remove(AppConstants.keyUserId);
    await _preferences.remove(AppConstants.keyUserEmail);
    await _preferences.remove(AppConstants.keyUserName);
    await _preferences.remove(AppConstants.keyAuthToken);
  }
}
