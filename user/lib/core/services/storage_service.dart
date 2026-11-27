import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class StorageService {
  static StorageService? _instance;
  static SharedPreferences? _prefs;

  StorageService._();

  /// Khởi tạo SharedPreferences một lần duy nhất lúc khởi động app
  static Future<StorageService> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _instance ??= StorageService._();
    return _instance!;
  }

  static StorageService get instance {
    if (_instance == null) {
      throw StateError(
        'StorageService chưa được khởi tạo. Hãy gọi StorageService.init() trong main().',
      );
    }
    return _instance!;
  }

  // --- TOKEN ---
  String? get token => _prefs?.getString(AppConstants.keyToken);
  Future<bool> setToken(String token) async =>
      await _prefs!.setString(AppConstants.keyToken, token);
  Future<bool> removeToken() async =>
      await _prefs!.remove(AppConstants.keyToken);

  // --- USER ID ---
  String? get userId => _prefs?.getString(AppConstants.keyUserId);
  Future<bool> setUserId(String userId) async =>
      await _prefs!.setString(AppConstants.keyUserId, userId);

  // --- USER INFO ---
  String? get userName => _prefs?.getString(AppConstants.keyUserName);
  Future<bool> setUserName(String name) async =>
      await _prefs!.setString(AppConstants.keyUserName, name);

  String? get userEmail => _prefs?.getString(AppConstants.keyUserEmail);
  Future<bool> setUserEmail(String email) async =>
      await _prefs!.setString(AppConstants.keyUserEmail, email);

  // --- APP STATE FLAGS ---
  bool get hasSeenIntro =>
      _prefs?.getBool(AppConstants.keyHasSeenIntro) ?? false;
  Future<bool> setHasSeenIntro(bool value) async =>
      await _prefs!.setBool(AppConstants.keyHasSeenIntro, value);

  bool get isSurveyDone =>
      _prefs?.getBool(AppConstants.keyIsSurveyDone) ?? false;
  Future<bool> setIsSurveyDone(bool value) async =>
      await _prefs!.setBool(AppConstants.keyIsSurveyDone, value);

  // --- LANGUAGE ---
  String get languageCode =>
      _prefs?.getString(AppConstants.keyLanguageCode) ?? 'vi';
  Future<bool> setLanguageCode(String code) async =>
      await _prefs!.setString(AppConstants.keyLanguageCode, code);

  // --- AUTH SESSION HELPER ---
  Future<void> saveSession({required String token, required String userId}) async {
    await setToken(token);
    await setUserId(userId);
  }

  Future<void> clearSession() async {
    await _prefs?.remove(AppConstants.keyToken);
    await _prefs?.remove(AppConstants.keyUserId);
    await _prefs?.remove(AppConstants.keyUserName);
    await _prefs?.remove(AppConstants.keyUserEmail);
  }

  Future<bool> clearAll() async => await _prefs!.clear();
}

