import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('LocalStorageService must be initialized in main()');
});

class LocalStorageService {
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  Future<bool> setString(String key, String value) => _prefs.setString(key, value);
  String? getString(String key) => _prefs.getString(key);

  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);
  bool? getBool(String key) => _prefs.getBool(key);

  Future<bool> remove(String key) => _prefs.remove(key);
  Future<bool> clear() => _prefs.clear();

  // Auth helper
  String? getAuthToken() => getString(AppConstants.keyAuthToken);
  Future<bool> setAuthToken(String token) => setString(AppConstants.keyAuthToken, token);
  Future<bool> clearAuthToken() => remove(AppConstants.keyAuthToken);

  // Language helper
  String getSelectedLanguage() => getString(AppConstants.keyLanguage) ?? AppConstants.langEnglish;
  Future<bool> setSelectedLanguage(String langCode) => setString(AppConstants.keyLanguage, langCode);

  // Onboarding helper
  bool isOnboardingComplete() => getBool(AppConstants.keyOnboardingComplete) ?? false;
  Future<bool> setOnboardingComplete(bool complete) => setBool(AppConstants.keyOnboardingComplete, complete);
}
