import 'dart:io';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Đăng nhập Email & Mật khẩu
  Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  }) async {
    return await _apiClient.post<UserModel>(
      ApiEndpoints.login,
      data: {
        'email': email.trim(),
        'password': password,
      },
      fromJsonT: (data) => UserModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Đăng nhập Google
  Future<ApiResponse<UserModel>> loginWithGoogle({
    required String idToken,
  }) async {
    return await _apiClient.post<UserModel>(
      ApiEndpoints.googleLogin,
      data: {'idToken': idToken},
      fromJsonT: (data) => UserModel.fromJson(data as Map<String, dynamic>),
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
    return await _apiClient.post<UserModel>(
      ApiEndpoints.register,
      data: {
        'email': email.trim(),
        'otp': otp.trim(),
        'password': password,
        'username': username.trim(),
        'phone': phone.trim(),
      },
      fromJsonT: (data) => UserModel.fromJson(data as Map<String, dynamic>),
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
}

