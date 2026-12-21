import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/services/storage_service.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;
  final StorageService _storageService;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({
    AuthRepository? repository,
    StorageService? storageService,
  })  : _repository = repository ?? AuthRepositoryImpl(),
        _storageService = storageService ?? StorageService.instance;

  // --- GETTERS ---
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _storageService.token != null && _storageService.token!.isNotEmpty;
  bool get isSurveyDone => _currentUser?.isSurveyDone ?? _storageService.isSurveyDone;
  String? get currentUserId => _currentUser?.id ?? _storageService.userId;
  bool get isPro => _currentUser?.isPro ?? false;
  int get aiUsedToday => _currentUser?.aiUsageCount ?? 0;
  int get aiDailyLimit => _currentUser?.effectiveDailyLimit ?? 5;
  int get aiRemainingToday => _currentUser?.effectiveRemaining ?? 5;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // --- 1. ĐĂNG NHẬP EMAIL & MẬT KHẨU ---
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final response = await _repository.login(
        email: email,
        password: password,
      );

      if (response.success && response.data != null) {
        _currentUser = response.data;
        _errorMessage = null;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 2. ĐĂNG NHẬP GOOGLE ---
  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(scopes: ['email']);
      final GoogleSignInAccount? account = await googleSignIn.signIn();

      if (account == null) {
        // Người dùng tự hủy đăng nhập
        _setLoading(false);
        return false;
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;

      if (idToken == null) {
        _errorMessage = AppL10n.current.errGoogleIdToken;
        _setLoading(false);
        return false;
      }

      final response = await _repository.loginWithGoogle(idToken: idToken);

      if (response.success && response.data != null) {
        _currentUser = response.data;
        _errorMessage = null;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 3. GỬI MÃ OTP ---
  Future<bool> sendOtp({
    required String email,
    required String type,
  }) async {
    _setLoading(true);
    try {
      final response = await _repository.sendOtp(email: email, type: type);
      if (response.success) {
        _errorMessage = null;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 4. ĐĂNG KÝ VỚI OTP ---
  Future<bool> register({
    required String email,
    required String otp,
    required String password,
    required String username,
    required String phone,
  }) async {
    _setLoading(true);
    try {
      final response = await _repository.register(
        email: email,
        otp: otp,
        password: password,
        username: username,
        phone: phone,
      );

      if (response.success && response.data != null) {
        _currentUser = response.data;
        _errorMessage = null;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 5. ĐẶT LẠI MẬT KHẨU ---
  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    _setLoading(true);
    try {
      final response = await _repository.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );

      if (response.success) {
        _errorMessage = null;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 6. LẤY THÔNG TIN PROFILE ---
  Future<void> fetchProfile({String? userId}) async {
    try {
      final response = await _repository.getProfile(userId: userId);
      if (response.success && response.data != null) {
        _currentUser = response.data;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }
  }

  // --- 7. CẬP NHẬT PROFILE ---
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _setLoading(true);
    try {
      final response = await _repository.updateProfile(data);
      if (response.success && response.data != null) {
        _currentUser = response.data;
        _errorMessage = null;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 8. UPLOAD AVATAR ---
  Future<String?> uploadAvatar(File imageFile) async {
    _setLoading(true);
    try {
      final response = await _repository.uploadAvatar(imageFile);
      _setLoading(false);
      if (response.success && response.data != null) {
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(image: response.data);
          notifyListeners();
        }
        return response.data;
      } else {
        _errorMessage = response.message;
        return null;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return null;
    }
  }

  // --- 9. ĐĂNG XUẤT ---
  Future<void> logout() async {
    _currentUser = null;
    await _repository.logout();
    notifyListeners();
  }

  // --- 10. XÓA TÀI KHOẢN VĨNH VIỄN ---
  Future<bool> deleteAccount({
    String? password,
    String? confirmText,
  }) async {
    _setLoading(true);
    try {
      final response = await _repository.deleteAccount(
        password: password,
        confirmText: confirmText,
      );
      if (response.success) {
        _currentUser = null;
        _errorMessage = null;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 11. GÓI PRO & HẠN MỨC AI ---
  void syncQuotaMap(Map<String, dynamic>? quotaMap) {
    if (quotaMap == null || _currentUser == null) return;
    _currentUser = _currentUser!.applyQuotaMap(quotaMap);
    notifyListeners();
  }

  void syncQuotaFromError(dynamic error) {
    if (error is ServerException && error.details != null) {
      syncQuotaMap(error.details);
    }
  }

  Future<void> fetchAiQuota() async {
    if (!isAuthenticated) return;
    if (_currentUser == null) {
      await fetchProfile();
    }
    try {
      final response = await _repository.fetchAiQuota();
      if (response.success && response.data != null && _currentUser != null) {
        _currentUser = _currentUser!.applyQuotaMap(response.data!);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> upgradeToProDemo() async {
    _setLoading(true);
    try {
      final response = await _repository.upgradeToProDemo();
      if (response.success) {
        final quota = response.data ??
            const <String, dynamic>{
              'plan': 'pro',
              'usedToday': 0,
              'dailyLimit': null,
              'remaining': null,
            };
        if (_currentUser != null) {
          _currentUser = _currentUser!.applyQuotaMap(quota);
        } else {
          await fetchProfile();
        }
        _errorMessage = null;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = e is ServerException ? e.message : e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

