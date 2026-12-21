import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';

import '../constants/api_endpoints.dart';
import '../localization/l10n_helper.dart';
import '../errors/exceptions.dart';
import '../network/api_client.dart';
import '../network/api_response.dart';
import 'storage_service.dart';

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

  Future<Map<String, dynamic>> _handleAuthResponse(ApiResponse<dynamic> response) async {
    final root = response.rawJson;
    final rawData = response.data;
    if (response.success && (root != null || rawData != null)) {
      final Map<String, dynamic> merged = <String, dynamic>{
        if (root != null) ...root,
        if (root == null && rawData is Map) ...Map<String, dynamic>.from(rawData),
        if (rawData != null && root?['data'] == null) 'data': rawData,
      };

      final dataMap = merged['data'] is Map ? merged['data'] as Map : merged;
      final String uId = (merged['userId'] ?? dataMap['_id'] ?? dataMap['id'] ?? '').toString();
      final String token = (merged['token'] ?? '').toString();
      final bool isSurveyDone = (merged['isSurveyDone'] ?? dataMap['isSurveyDone'] ?? false) == true;

      if (token.isNotEmpty && uId.isNotEmpty) {
        await _saveSession(token, uId);
        await _storage.setIsSurveyDone(isSurveyDone);
        if (dataMap['username'] != null) {
          await _storage.setUserName(dataMap['username'].toString());
        }
        if (dataMap['email'] != null) {
          await _storage.setUserEmail(dataMap['email'].toString());
        }
      }

      return <String, dynamic>{
        'success': true,
        ...merged,
        'userId': uId,
        'token': token,
        'isSurveyDone': isSurveyDone,
      };
    }
    return {'success': false, 'message': response.message};
  }

  Future<Map<String, dynamic>> loginWithGoogle() async {
    try {
      await _googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return {'success': false, 'message': AppL10n.current.errGoogleSignInCancelled};

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null) return {'success': false, 'message': AppL10n.current.errGoogleIdToken};

      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.googleLogin,
        data: {"idToken": googleAuth.idToken},
      );

      return await _handleAuthResponse(response);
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

      return await _handleAuthResponse(response);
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

      return await _handleAuthResponse(response);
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
    } on ServerException catch (e) {
      if (e.isQuotaExceeded) rethrow;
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
    final lang = _storage.languageCode;
    final fallback = _getFallbackOptions(lang: lang);
    List<String> mergeList(dynamic raw, List<String> backup) {
      final parsed = raw is List
          ? raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
          : <String>[];
      return parsed.isNotEmpty ? parsed : List<String>.from(backup);
    }

    try {
      final response = await _apiClient.get<dynamic>(
        '/auth/survey-options',
        queryParameters: {'lang': lang},
      );
      if (response.success && response.data != null && response.data is Map<String, dynamic>) {
        final rawData = response.data as Map<String, dynamic>;
        final data = rawData['data'] is Map<String, dynamic> ? rawData['data'] as Map<String, dynamic> : rawData;
        return {
          'healthConditions': mergeList(data['healthConditions'], fallback['healthConditions']!),
          'habits': mergeList(data['habits'], fallback['habits']!),
          'goals': mergeList(data['goals'], fallback['goals']!),
          'diets': mergeList(data['diets'], fallback['diets']!),
          'exclusions': mergeList(data['exclusions'], fallback['exclusions']!),
          'cuisines': mergeList(data['cuisines'], fallback['cuisines']!),
        };
      }
      return fallback;
    } catch (_) {
      return fallback;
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
    } on ServerException catch (e) {
      if (e.isQuotaExceeded) rethrow;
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
    } on ServerException catch (e) {
      if (e.isQuotaExceeded) rethrow;
      return null;
    } catch (_) {
      return null;
    }
  }

  Map<String, List<String>> _getFallbackOptions({String lang = 'vi'}) {
    if (lang == 'en') {
      return {
        'healthConditions': [
          'Acid Reflux / Gastric',
          'Diabetes',
          'Hypertension',
          'High Cholesterol',
          'Low Sodium',
          'Pregnancy / Nursing',
          'None',
        ],
        'habits': [
          'Skip Breakfast',
          'Late-Night Snacking',
          'Frequent Snacking',
          'Low Water Intake',
          'Eating Too Fast',
          'High Salt Intake',
          'Sweet Cravings',
          'Balanced Routine',
        ],
        'goals': ['Lose Weight', 'Maintain Wellness', 'Build Muscle', 'Gain Weight'],
        'diets': [
          'Balanced (Omnivore)',
          'Eat Clean',
          'Vegetarian',
          'Vegan',
          'Low-Carb',
          'Keto',
          'High-Protein',
        ],
        'exclusions': [
          'Shellfish',
          'Peanuts / Tree Nuts',
          'Dairy / Lactose',
          'Eggs',
          'Gluten / Wheat',
          'Soy',
          'None',
        ],
        'cuisines': [
          'Vietnamese',
          'Korean',
          'Japanese',
          'Chinese',
          'Thai',
          'American / Western',
          'Italian / Mediterranean',
          'Indian',
          'Asian Fusion',
        ],
      };
    }

    return {
      'healthConditions': [
        'Dạ dày / Trào ngược',
        'Tiểu đường',
        'Cao huyết áp',
        'Mỡ máu / Tim mạch',
        'Gout',
        'Đang mang thai / Cho con bú',
        'Không có',
      ],
      'habits': [
        'Hay bỏ bữa sáng',
        'Ăn khuya',
        'Ăn vặt nhiều',
        'Uống ít nước',
        'Ăn nhanh / Ít nhai',
        'Ăn mặn',
        'Ăn đồ ngọt nhiều',
        'Ăn uống điều độ',
      ],
      'goals': ['Giảm cân', 'Giữ dáng / Sống khỏe', 'Tăng cơ', 'Tăng cân'],
      'diets': [
        'Ăn mặn (Bình thường)',
        'Eat Clean',
        'Ăn chay (Vegetarian)',
        'Ăn thuần chay (Vegan)',
        'Low-Carb',
        'Keto',
        'Giàu đạm (High-Protein)',
      ],
      'exclusions': [
        'Hải sản (Tôm, cua)',
        'Đậu phộng / Hạt',
        'Sữa / Lactose',
        'Trứng',
        'Gluten / Lúa mì',
        'Đậu nành',
        'Không có',
      ],
      'cuisines': [
        'Miền Bắc',
        'Miền Trung',
        'Miền Nam',
        'Hàn Quốc',
        'Nhật Bản',
        'Trung Hoa',
        'Thái Lan',
        'Âu - Mỹ',
        'Ý / Địa Trung Hải',
        'Ấn Độ',
        'Á - Âu',
      ],
    };
  }
}
