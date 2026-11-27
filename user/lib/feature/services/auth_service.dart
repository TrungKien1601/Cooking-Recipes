import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/services/storage_service.dart';

/// Adapter cho AuthService cũ để tương thích 100% với các màn hình hiện hữu
/// trong khi chuyển dịch hoàn toàn sang tầng Network Dio & StorageService mới.
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _apiClient = ApiClient();
  final StorageService _storage = StorageService.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  String get baseUrl => ApiEndpoints.baseUrl.replaceAll('/api', '');
  String get domain => ApiEndpoints.baseUrl.replaceAll('/api', '');

  // --- HELPER: LƯU SESSION ---
  Future<void> _saveSession(String token, String userId) async {
    await _storage.saveSession(token: token, userId: userId);
    print("✅ Session Saved: $userId");
  }

  // --- HELPER: LOGOUT ---
  Future<void> logout() async {
    await _storage.clearSession();
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      print("Google SignOut Error (Ignored): $e");
    }
    print("👋 Logged out");
  }

  // ==========================================================
  // 1. AUTHENTICATION
  // ==========================================================

  Future<Map<String, dynamic>> loginWithGoogle() async {
    try {
      await _googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return {'success': false, 'message': 'Hủy đăng nhập'};

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null) return {'success': false, 'message': 'Lỗi ID Token Google'};

      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.googleLogin,
        data: {"idToken": googleAuth.idToken},
      );

      final rawData = response.data;
      if (response.success && rawData != null) {
        final Map<String, dynamic> result = rawData is Map<String, dynamic>
            ? Map<String, dynamic>.from(rawData)
            : {'data': rawData};

        final String uId = (result['userId'] ?? (result['data'] is Map ? result['data']['_id'] : null) ?? '').toString();
        final String token = (result['token'] ?? '').toString();
        if (token.isNotEmpty) {
          await _saveSession(token, uId);
        }
        return {'success': true, ...result};
      }
      return {'success': false, 'message': response.message};
    } catch (e) {
      return {'success': false, 'message': 'Google Auth Error: $e'};
    }
  }

  Future<Map<String, dynamic>> signInWithEmail(String email, String password) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.login,
        data: {'email': email.trim(), 'password': password},
      );

      final rawData = response.data;
      if (response.success && rawData != null) {
        final Map<String, dynamic> result = rawData is Map<String, dynamic>
            ? Map<String, dynamic>.from(rawData)
            : {'data': rawData};

        final String uId = (result['userId'] ?? (result['data'] is Map ? result['data']['_id'] : null) ?? '').toString();
        final String token = (result['token'] ?? '').toString();
        if (token.isNotEmpty) {
          await _saveSession(token, uId);
        }
        return {'success': true, ...result};
      }
      return {'success': false, 'message': response.message};
    } catch (e) {
      return {'success': false, 'message': e.toString().replaceFirst('Exception: ', '')};
    }
  }

  Future<Map<String, dynamic>> verifyAndRegister(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.register,
        data: data,
      );

      final rawData = response.data;
      if (response.success && rawData != null) {
        final Map<String, dynamic> result = rawData is Map<String, dynamic>
            ? Map<String, dynamic>.from(rawData)
            : {'data': rawData};

        final String uId = (result['userId'] ?? (result['data'] is Map ? result['data']['_id'] : null) ?? '').toString();
        final String token = (result['token'] ?? '').toString();
        if (token.isNotEmpty) {
          await _saveSession(token, uId);
        }
        return {'success': true, ...result};
      }
      return {'success': false, 'message': response.message};
    } catch (e) {
      return {'success': false, 'message': e.toString().replaceFirst('Exception: ', '')};
    }
  }

  // ==========================================================
  // 2. OTP & PASSWORD
  // ==========================================================

  Future<bool> sendOtp({String? email, String type = 'register'}) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.sendOtp,
        data: {'email': email?.trim(), 'type': type},
      );
      return response.success;
    } catch (_) {
      return false;
    }
  }

  Future<bool> resetPasswordWithOTP(String email, String otp, String newPassword) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.resetPassword,
        data: {"email": email.trim(), "otp": otp.trim(), "newPassword": newPassword},
      );
      return response.success;
    } catch (_) {
      return false;
    }
  }

  // ==========================================================
  // 3. USER DATA & PROFILE
  // ==========================================================

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final response = await _apiClient.get<dynamic>(ApiEndpoints.getProfile);
      if (response.success && response.data != null) {
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          return data['data'] is Map<String, dynamic> ? data['data'] as Map<String, dynamic> : data;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateUserProfile(Map<String, dynamic> updateData) async {
    try {
      final response = await _apiClient.put<dynamic>(
        ApiEndpoints.updateProfile,
        data: updateData,
      );
      return response.success;
    } catch (_) {
      return false;
    }
  }

  Future<String?> uploadAvatar(File imageFile) async {
    try {
      final response = await _apiClient.uploadFile<dynamic>(
        ApiEndpoints.uploadAvatar,
        fileKey: 'avatar',
        file: imageFile,
      );

      if (response.success && response.data != null) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return (data['filePath'] ?? (data['data'] is Map ? data['data']['image'] : null) ?? data['image'])?.toString();
        }
        return data.toString();
      }
      return null;
    } catch (e) {
      print("Upload Avatar Error: $e");
      return null;
    }
  }

  // ==========================================================
  // 4. FEATURES (SURVEY & MEAL)
  // ==========================================================

  Future<Map<String, List<String>>> getSurveyOptions() async {
    try {
      final response = await _apiClient.get<dynamic>('/auth/survey-options');
      if (response.success && response.data != null && response.data is Map<String, dynamic>) {
        final rawData = response.data as Map<String, dynamic>;
        final data = rawData['data'] is Map<String, dynamic> ? rawData['data'] as Map<String, dynamic> : rawData;
        return {
          'healthConditions': List<String>.from(data['healthConditions'] ?? []),
          'habits': List<String>.from(data['habits'] ?? []),
          'goals': List<String>.from(data['goals'] ?? []),
          'diets': List<String>.from(data['diets'] ?? []),
          'exclusions': List<String>.from(data['exclusions'] ?? []),
        };
      }
      return _getFallbackOptions();
    } catch (_) {
      return _getFallbackOptions();
    }
  }

  Future<Map<String, dynamic>?> submitSurvey(Map<String, dynamic> formData) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.completeSurvey,
        data: formData,
      );
      if (response.success && response.data != null) {
        await _storage.setIsSurveyDone(true);
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          return data['data'] is Map<String, dynamic> ? data['data'] as Map<String, dynamic> : data;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getMealSuggestions() async {
    try {
      final response = await _apiClient.get<dynamic>('/auth/meal-suggestions');
      if (response.success && response.data != null && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        return data['data'] is Map<String, dynamic> ? data['data'] as Map<String, dynamic> : data;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Map<String, List<String>> _getFallbackOptions() {
    return {
      'healthConditions': ['Tiểu đường', 'Cao huyết áp', 'Dạ dày', 'Không có'],
      'habits': ['Ăn khuya', 'Bỏ bữa sáng', 'Ăn nhanh', 'Ăn uống điều độ'],
      'goals': ['Giảm cân', 'Tăng cân', 'Giữ dáng', 'Tăng cơ'],
      'diets': ['Ăn mặn (Bình thường)', 'Ăn chay (Vegetarian)', 'Keto', 'Eat Clean'],
      'exclusions': ['Hải sản', 'Đậu phộng', 'Sữa', 'Gluten', 'Trứng'],
    };
  }
}
