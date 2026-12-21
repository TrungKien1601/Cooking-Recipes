import 'dart:io';
import '../../../../core/network/api_response.dart';
import '../../data/models/user_model.dart';

abstract class AuthRepository {
  /// Đăng nhập bằng Email & Mật khẩu
  Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  });

  /// Đăng nhập bằng Google ID Token
  Future<ApiResponse<UserModel>> loginWithGoogle({
    required String idToken,
  });

  /// Gửi mã xác thực OTP qua Email (type: 'register' | 'forgot_password')
  Future<ApiResponse<void>> sendOtp({
    required String email,
    required String type,
  });

  /// Xác thực OTP và hoàn tất Đăng ký tài khoản
  Future<ApiResponse<UserModel>> register({
    required String email,
    required String otp,
    required String password,
    required String username,
    required String phone,
  });

  /// Đặt lại mật khẩu với OTP
  Future<ApiResponse<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  /// Lấy thông tin cá nhân (Profile)
  Future<ApiResponse<UserModel>> getProfile({String? userId});

  /// Cập nhật thông tin Profile (thể trạng, mục tiêu dinh dưỡng)
  Future<ApiResponse<UserModel>> updateProfile(Map<String, dynamic> data);

  /// Tải lên ảnh đại diện
  Future<ApiResponse<String>> uploadAvatar(File imageFile);

  /// Đăng xuất và xóa phiên làm việc
  Future<void> logout();

  /// Xóa vĩnh viễn tài khoản và dữ liệu người dùng
  Future<ApiResponse<void>> deleteAccount({
    String? password,
    String? confirmText,
  });

  Future<ApiResponse<Map<String, dynamic>>> fetchAiQuota();

  Future<ApiResponse<Map<String, dynamic>>> upgradeToProDemo();
}

