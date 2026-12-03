import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // 1. Tự động gắn Token & Ngôn ngữ (x-lang) nếu StorageService đã sẵn sàng
    try {
      final storage = StorageService.instance;
      final token = storage.token;
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      final lang = storage.languageCode;
      if (lang.isNotEmpty) {
        options.headers['x-lang'] = lang;
        options.headers['Accept-Language'] = lang;
      }
    } catch (_) {
      // Bỏ qua nếu StorageService chưa sẵn sàng
    }

    // 2. Header bắt buộc để bypass màn hình cảnh báo của Ngrok (Free tier)
    options.headers['ngrok-skip-browser-warning'] = 'true';
    options.headers['Accept'] = 'application/json';

    if (kDebugMode) {
      debugPrint('🚀 [DIO REQUEST] ${options.method} -> ${options.uri}');
      if (options.data != null && options.data is! FormData) {
        debugPrint('📦 [DATA] ${options.data}');
      }
    }

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('✅ [DIO RESPONSE] ${response.statusCode} <- ${response.requestOptions.uri}');
    }
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('❌ [DIO ERROR] ${err.response?.statusCode} <- ${err.requestOptions.uri}');
      debugPrint('⚠️ [MESSAGE] ${err.message}');
    }

    // Tự động clear session khi token hết hạn (401 Unauthorized)
    if (err.response?.statusCode == 401) {
      try {
        StorageService.instance.clearSession();
      } catch (_) {}
    }

    return handler.next(err);
  }
}

