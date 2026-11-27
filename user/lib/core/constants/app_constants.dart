class AppConstants {
  AppConstants._();

  // Storage Keys
  static const String keyToken = 'token';
  static const String keyUserId = 'userId';
  static const String keyUserEmail = 'userEmail';
  static const String keyUserName = 'userName';
  static const String keyHasSeenIntro = 'hasSeenIntro';
  static const String keyIsSurveyDone = 'isSurveyDone';
  static const String keyLanguageCode = 'languageCode';

  // Network Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 120); // Dành cho upload ảnh lớn
}

