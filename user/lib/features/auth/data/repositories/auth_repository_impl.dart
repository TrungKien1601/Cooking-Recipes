import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/network/api_response.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final StorageService _storageService;
  final GoogleSignIn _googleSignIn;

  AuthRepositoryImpl({
    AuthRemoteDataSource? remoteDataSource,
    StorageService? storageService,
    GoogleSignIn? googleSignIn,
  })  : _remoteDataSource = remoteDataSource ?? AuthRemoteDataSource(),
        _storageService = storageService ?? StorageService.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(scopes: ['email']);

  @override
  Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  }) async {
    final response = await _remoteDataSource.login(
      email: email,
      password: password,
    );

    if (response.success && response.data != null) {
      await _persistSession(response.data!);
    }

    return response;
  }

  @override
  Future<ApiResponse<UserModel>> loginWithGoogle({
    required String idToken,
  }) async {
    final response = await _remoteDataSource.loginWithGoogle(
      idToken: idToken,
    );

    if (response.success && response.data != null) {
      await _persistSession(response.data!);
    }

    return response;
  }

  @override
  Future<ApiResponse<void>> sendOtp({
    required String email,
    required String type,
  }) async {
    return await _remoteDataSource.sendOtp(
      email: email,
      type: type,
    );
  }

  @override
  Future<ApiResponse<UserModel>> register({
    required String email,
    required String otp,
    required String password,
    required String username,
    required String phone,
  }) async {
    final response = await _remoteDataSource.register(
      email: email,
      otp: otp,
      password: password,
      username: username,
      phone: phone,
    );

    if (response.success && response.data != null) {
      await _persistSession(response.data!);
    }

    return response;
  }

  @override
  Future<ApiResponse<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    return await _remoteDataSource.resetPassword(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
  }

  @override
  Future<ApiResponse<UserModel>> getProfile({String? userId}) async {
    return await _remoteDataSource.getProfile(userId: userId);
  }

  @override
  Future<ApiResponse<UserModel>> updateProfile(Map<String, dynamic> data) async {
    final response = await _remoteDataSource.updateProfile(data);
    if (response.success && response.data != null) {
      if (response.data!.username.isNotEmpty) {
        await _storageService.setUserName(response.data!.username);
      }
    }
    return response;
  }

  @override
  Future<ApiResponse<String>> uploadAvatar(File imageFile) async {
    return await _remoteDataSource.uploadAvatar(imageFile);
  }

  @override
  Future<void> logout() async {
    await _storageService.clearSession();
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  @override
  Future<ApiResponse<void>> deleteAccount({
    String? password,
    String? confirmText,
  }) async {
    final response = await _remoteDataSource.deleteAccount(
      password: password,
      confirmText: confirmText,
    );

    if (response.success) {
      await logout();
    }

    return response;
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> fetchAiQuota() async {
    return await _remoteDataSource.fetchAiQuota();
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> upgradeToProDemo() async {
    return await _remoteDataSource.upgradeToProDemo();
  }

  // --- PRIVATE HELPERS ---
  Future<void> _persistSession(UserModel user) async {
    if (user.token != null && user.token!.isNotEmpty) {
      await _storageService.setToken(user.token!);
    }
    if (user.id.isNotEmpty) {
      await _storageService.setUserId(user.id);
    }
    if (user.username.isNotEmpty) {
      await _storageService.setUserName(user.username);
    }
    if (user.email.isNotEmpty) {
      await _storageService.setUserEmail(user.email);
    }
    await _storageService.setIsSurveyDone(user.isSurveyDone);
  }
}

