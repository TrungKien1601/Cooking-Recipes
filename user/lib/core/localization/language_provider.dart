import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class LanguageProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService.instance;
  late Locale _currentLocale;

  LanguageProvider() {
    final savedCode = _storageService.languageCode;
    _currentLocale = Locale(savedCode);
  }

  Locale get currentLocale => _currentLocale;

  bool get isVietnamese => _currentLocale.languageCode == 'vi';

  Future<void> setLocale(Locale locale) async {
    if (_currentLocale == locale) return;
    _currentLocale = locale;
    await _storageService.setLanguageCode(locale.languageCode);
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final nextLocale = isVietnamese ? const Locale('en') : const Locale('vi');
    await setLocale(nextLocale);
  }
}

