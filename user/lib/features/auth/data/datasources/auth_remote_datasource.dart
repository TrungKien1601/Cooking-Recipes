import 'dart:io';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<ApiResponse<UserModel>> _postAuthUser(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await _apiClient.post<dynamic>(endpoint, data: body);
    final Map<String, dynamic>? root = response.rawJson;
    final Map<String, dynamic>? payload = root ??
        (response.data is Map ? Map<String, dynamic>.from(response.data as Map) : null);
    return ApiResponse<UserModel>(
      success: response.success,
      message: response.message,
      data: payload != null ? UserModel.fromJson(payload) : null,
      statusCode: response.statusCode,
      rawJson: root,
    );
  }

  /// Đăng nhập Email & Mật khẩu
  Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  }) async {
    return await _postAuthUser(
      ApiEndpoints.login,
      {
        'email': email.trim(),
        'password': password,
      },
    );
  }

  /// Đăng nhập Google
  Future<ApiResponse<UserModel>> loginWithGoogle({
    required String idToken,
  }) async {
    return await _postAuthUser(
      ApiEndpoints.googleLogin,
      {'idToken': idToken},
    );
  }

  /// Gửi OTP qua Email
  Future<ApiResponse<void>> sendOtp({
    required String email,
    required String type,
  }) async {
    return await _apiClient.post<void>(
      ApiEndpoints.sendOtp,
      data: {
        'email': email.trim(),
        'type': type,
      },
    );
  }

  /// Xác thực OTP & Đăng ký
  Future<ApiResponse<UserModel>> register({
    required String email,
    required String otp,
    required String password,
    required String username,
    required String phone,
  }) async {
    return await _postAuthUser(
      ApiEndpoints.register,
      {
        'email': email.trim(),
        'otp': otp.trim(),
        'password': password,
        'username': username.trim(),
        'phone': phone.trim(),
      },
    );
  }

  /// Đổi mật khẩu qua OTP
  Future<ApiResponse<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    return await _apiClient.post<void>(
      ApiEndpoints.resetPassword,
      data: {
        'email': email.trim(),
        'otp': otp.trim(),
        'newPassword': newPassword,
      },
    );
  }

  /// Lấy thông tin cá nhân (Profile)
  Future<ApiResponse<UserModel>> getProfile({String? userId}) async {
    return await _apiClient.get<UserModel>(
      ApiEndpoints.getProfile,
      queryParameters: userId != null ? {'userId': userId} : null,
      fromJsonT: (data) => UserModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Cập nhật thông tin Profile (thể trạng, mục tiêu)
  Future<ApiResponse<UserModel>> updateProfile(Map<String, dynamic> data) async {
    return await _apiClient.put<UserModel>(
      ApiEndpoints.updateProfile,
      data: data,
      fromJsonT: (data) => UserModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Tải lên ảnh đại diện (Avatar)
  Future<ApiResponse<String>> uploadAvatar(File imageFile) async {
    return await _apiClient.uploadFile<String>(
      ApiEndpoints.uploadAvatar,
      fileKey: 'avatar',
      file: imageFile,
      fromJsonT: (data) {
        if (data is Map<String, dynamic>) {
          return (data['image'] ?? data['url'] ?? data['avatar'] ?? '').toString();
        }
        return data.toString();
      },
    );
  }

  /// Xóa vĩnh viễn tài khoản hiện tại
  Future<ApiResponse<void>> deleteAccount({
    String? password,
    String? confirmText,
  }) async {
    return await _apiClient.delete<void>(
      ApiEndpoints.deleteAccount,
      data: {
        if (password != null && password.isNotEmpty) 'password': password,
        if (confirmText != null && confirmText.isNotEmpty) 'confirmText': confirmText,
      },
    );
  }

  /// Lấy thông tin gói hiện tại & lượt AI hôm nay
  Future<ApiResponse<Map<String, dynamic>>> fetchAiQuota() async {
    return await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.aiQuota,
      fromJsonT: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// Nâng cấp gói Pro demo (test / sandbox)
  Future<ApiResponse<Map<String, dynamic>>> upgradeToProDemo() async {
    return await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.upgradePro,
      fromJsonT: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }
}

