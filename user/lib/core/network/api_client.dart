import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../constants/api_endpoints.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';
import '../localization/l10n_helper.dart';
import 'api_response.dart';
import 'auth_interceptor.dart';

class ApiClient {
  static ApiClient? _instance;
  late final Dio _dio;

  ApiClient._internal({Dio? dio}) {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiEndpoints.baseUrl,
            connectTimeout: AppConstants.connectTimeout,
            receiveTimeout: AppConstants.receiveTimeout,
            sendTimeout: AppConstants.sendTimeout,
            headers: {
              'Content-Type': 'application/json',
            },
          ),
        );

    _dio.interceptors.add(AuthInterceptor());
  }

  factory ApiClient({Dio? dio}) {
    _instance ??= ApiClient._internal(dio: dio);
    return _instance!;
  }

  Dio get dio => _dio;

  // ============================================================
  // CÁC METHOD REST CHUẨN
  // ============================================================

  /// GET request
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    T Function(dynamic data)? fromJsonT,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return _handleResponse<T>(response, fromJsonT);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// POST request
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    T Function(dynamic data)? fromJsonT,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return _handleResponse<T>(response, fromJsonT);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// PUT request
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    T Function(dynamic data)? fromJsonT,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return _handleResponse<T>(response, fromJsonT);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// DELETE request
  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    T Function(dynamic data)? fromJsonT,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return _handleResponse<T>(response, fromJsonT);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ============================================================
  // UPLOAD FILE & MULTIPART
  // ============================================================

  /// Upload 1 file (Ảnh/Video/Tài liệu)
  Future<ApiResponse<T>> uploadFile<T>(
    String path, {
    required String fileKey,
    required File file,
    Map<String, dynamic>? extraData,
    String? method = 'POST',
    ProgressCallback? onSendProgress,
    T Function(dynamic data)? fromJsonT,
  }) async {
    try {
      final mimeType = lookupMimeType(file.path);
      final mediaType = mimeType != null
          ? MediaType.parse(mimeType)
          : MediaType('image', 'jpeg');

      final multipartFile = await MultipartFile.fromFile(
        file.path,
        filename: file.path.split(Platform.pathSeparator).last,
        contentType: mediaType,
      );

      final Map<String, dynamic> map = {
        fileKey: multipartFile,
        if (extraData != null) ...extraData,
      };

      final formData = FormData.fromMap(map);

      final options = Options(
        method: method,
        contentType: 'multipart/form-data',
      );

      final response = await _dio.request(
        path,
        data: formData,
        options: options,
        onSendProgress: onSendProgress,
      );

      return _handleResponse<T>(response, fromJsonT);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Upload nhiều file cùng lúc
  Future<ApiResponse<T>> uploadMultipleFiles<T>(
    String path, {
    required String fileKey,
    required List<File> files,
    Map<String, dynamic>? extraData,
    String? method = 'POST',
    ProgressCallback? onSendProgress,
    T Function(dynamic data)? fromJsonT,
  }) async {
    try {
      final List<MultipartFile> multipartFiles = [];
      for (final file in files) {
        final mimeType = lookupMimeType(file.path);
        final mediaType = mimeType != null
            ? MediaType.parse(mimeType)
            : MediaType('image', 'jpeg');

        multipartFiles.add(
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split(Platform.pathSeparator).last,
            contentType: mediaType,
          ),
        );
      }

      final Map<String, dynamic> map = {
        fileKey: multipartFiles,
        if (extraData != null) ...extraData,
      };

      final formData = FormData.fromMap(map);
      final options = Options(
        method: method,
        contentType: 'multipart/form-data',
      );

      final response = await _dio.request(
        path,
        data: formData,
        options: options,
        onSendProgress: onSendProgress,
      );

      return _handleResponse<T>(response, fromJsonT);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ============================================================
  // INTERNAL HELPERS
  // ============================================================

  ApiResponse<T> _handleResponse<T>(
    Response response,
    T Function(dynamic data)? fromJsonT,
  ) {
    final responseData = response.data;
    if (responseData is Map<String, dynamic>) {
      return ApiResponse.fromJson(
        responseData,
        fromJsonT: fromJsonT,
        statusCode: response.statusCode,
      );
    }
    // Trong trường hợp backend trả về raw data hoặc String
    return ApiResponse<T>(
      success: (response.statusCode ?? 0) >= 200 && (response.statusCode ?? 0) < 300,
      message: response.statusMessage ?? '',
      data: responseData as T?,
      statusCode: response.statusCode,
    );
  }

  Exception _handleDioError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response?.statusCode;
      final data = e.response?.data;
      String message = AppL10n.current.errServerGeneric;
      String? code;
      Map<String, dynamic>? details;

      if (data is Map<String, dynamic>) {
        if (data['message'] != null) {
          message = data['message'].toString();
        }
        if (data['code'] != null) {
          code = data['code'].toString();
        }
        if (data['quota'] is Map) {
          details = Map<String, dynamic>.from(data['quota'] as Map);
        }
      } else if (e.response?.statusMessage != null) {
        message = e.response!.statusMessage!;
      }

      if (statusCode == 401) {
        return UnauthorizedException(message: message);
      }

      return ServerException(
        message: message,
        statusCode: statusCode,
        code: code,
        details: details,
      );
    }

    // Các lỗi kết nối / timeout
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          message: AppL10n.current.errTimeout,
        );
      case DioExceptionType.connectionError:
        return NetworkException(
          message: AppL10n.current.errCannotConnect,
        );
      case DioExceptionType.cancel:
        return NetworkException(message: AppL10n.current.errRequestCancelled);
      default:
        return NetworkException(message: e.message ?? AppL10n.current.errNetworkUnknown);
    }
  }
}

