import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../constants/api_endpoints.dart';
import '../errors/exceptions.dart';
import '../localization/l10n_helper.dart';
import '../network/api_client.dart';
import '../network/api_response.dart';
import '../../features/recipe/data/datasources/recipe_remote_datasource.dart';

/// Adapter cho RecipeService cũ để tương thích 100% với các màn hình hiện tại
/// trong khi chuyển đổi ngầm sang tầng Network Dio và ApiClient mới.
class RecipeService {
  static final ApiClient _apiClient = ApiClient();
  static final RecipeRemoteDataSource _dataSource = RecipeRemoteDataSource(apiClient: _apiClient);

  static String get baseUrl => '${ApiEndpoints.baseUrl}/recipes';
  static String get domain => ApiEndpoints.baseUrl.replaceAll('/api', '');

  static Map<String, dynamic> _toRawMap(ApiResponse<dynamic> response) {
    if (response.rawJson != null) {
      return Map<String, dynamic>.from(response.rawJson!);
    }
    return {
      'success': response.success,
      'message': response.message,
      if (response.data != null) 'data': response.data,
    };
  }

  // ============================================================
  // 1. LẤY DANH SÁCH (HOME, SEARCH, FILTER)
  // ============================================================
  static Future<Map<String, dynamic>> getAllRecipes({
    int page = 1,
    int limit = 10,
    String? search,
    String? difficulty,
    String? mealTimeTags,
    String? dietTags,
    String? regionTags,
    String? dishtypeTags,
    String? authorId,
    String? status,
    bool excludeAi = false,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'limit': limit,
      };

      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (difficulty != null && difficulty != 'Tất cả') queryParams['difficulty'] = difficulty;
      if (authorId != null) queryParams['authorId'] = authorId;
      if (status != null) queryParams['status'] = status;
      if (excludeAi) queryParams['excludeAi'] = 'true';
      if (mealTimeTags != null && mealTimeTags.isNotEmpty) queryParams['mealTimeTags'] = mealTimeTags;
      if (dietTags != null && dietTags.isNotEmpty) queryParams['dietTags'] = dietTags;
      if (regionTags != null && regionTags.isNotEmpty) queryParams['regionTags'] = regionTags;
      if (dishtypeTags != null && dishtypeTags.isNotEmpty) queryParams['dishtypeTags'] = dishtypeTags;

      final response = await _apiClient.get<dynamic>(
        ApiEndpoints.recipes,
        queryParameters: queryParams,
      );

      if (response.success) {
        return _toRawMap(response);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  // ============================================================
  // 2. TẠO & UPDATE CÔNG THỨC
  // ============================================================

  static Future<Map<String, dynamic>> getCreateOptions() async {
    try {
      final response = await _apiClient.get<dynamic>(ApiEndpoints.initCreateRecipe);
      if (response.success) {
        return _toRawMap(response);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  static Future<Map<String, dynamic>> createRecipe(
    Map<String, dynamic> data,
    File? imageFile,
  ) async {
    try {
      final Map<String, dynamic> formMap = {};
      data.forEach((key, value) {
        if (value != null) {
          if (value is List || value is Map) {
            formMap[key] = jsonEncode(value);
          } else {
            formMap[key] = value.toString();
          }
        }
      });

      if (imageFile != null) {
        final mimeType = lookupMimeType(imageFile.path);
        final mediaType = mimeType != null ? MediaType.parse(mimeType) : MediaType('image', 'jpeg');
        formMap['image'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split(Platform.pathSeparator).last,
          contentType: mediaType,
        );
      }

      final formData = FormData.fromMap(formMap);
      final response = await _apiClient.dio.post(
        ApiEndpoints.recipes,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": true, "data": response.data};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  static Future<Map<String, dynamic>> updateRecipe(
    String id,
    Map<String, dynamic> data,
    File? imageFile,
  ) async {
    try {
      final Map<String, dynamic> formMap = {};
      data.forEach((key, value) {
        if (value != null) {
          if (value is List || value is Map) {
            formMap[key] = jsonEncode(value);
          } else {
            formMap[key] = value.toString();
          }
        }
      });

      if (imageFile != null) {
        final mimeType = lookupMimeType(imageFile.path);
        final mediaType = mimeType != null ? MediaType.parse(mimeType) : MediaType('image', 'jpeg');
        formMap['image'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split(Platform.pathSeparator).last,
          contentType: mediaType,
        );
      }

      final formData = FormData.fromMap(formMap);
      final response = await _apiClient.dio.put(
        ApiEndpoints.recipeDetail(id),
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": true, "data": response.data};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  // ============================================================
  // 3. UPLOAD VIDEO
  // ============================================================
  static Future<String?> uploadVideo(File videoFile) async {
    try {
      final response = await _dataSource.uploadVideo(videoFile);
      return response.success ? response.data : null;
    } catch (_) {
      return null;
    }
  }

  // ============================================================
  // 4. CHI TIẾT & DELETE
  // ============================================================
  static Future<Map<String, dynamic>> getRecipeDetail(String id) async {
    try {
      final response = await _apiClient.get<dynamic>(ApiEndpoints.recipeDetail(id));
      if (response.success) {
        return _toRawMap(response);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  static Future<Map<String, dynamic>> deleteRecipe(String id) async {
    try {
      final response = await _apiClient.delete<dynamic>(ApiEndpoints.recipeDetail(id));
      if (response.success) {
        return {"success": true, "message": AppL10n.current.errDeleteSuccess};
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  // ============================================================
  // 5. TƯƠNG TÁC (SAVED / BOOKMARK)
  // ============================================================
  static Future<Map<String, dynamic>> toggleSave(String recipeId) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.toggleBookmark,
        data: {"recipeId": recipeId},
      );
      return _toRawMap(response);
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  static Future<Map<String, dynamic>> getSavedRecipes({int page = 1, int limit = 10}) async {
    try {
      final response = await _apiClient.get<dynamic>(
        '${ApiEndpoints.recipes}/saved',
        queryParameters: {'page': page, 'limit': limit},
      );
      if (response.success) {
        return _toRawMap(response);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  // ============================================================
  // 6. TIỆN ÍCH AI & SEARCH
  // ============================================================
  static Future<Map<String, dynamic>> analyzeIngredients(List<Map<String, dynamic>> ingredients) async {
    try {
      final response = await _apiClient.post<dynamic>(
        '${ApiEndpoints.recipes}/analyze',
        data: {"ingredients": ingredients},
      );
      return _toRawMap(response);
    } catch (e) {
      if (e is ServerException) {
        return {
          "success": false,
          "message": e.message,
          "statusCode": e.statusCode,
          if (e.code != null) "code": e.code,
          if (e.details != null) "quota": e.details,
          "quotaExceeded": e.isQuotaExceeded,
        };
      }
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  static Future<List<Map<String, dynamic>>> searchMasterIngredients(String query) async {
    try {
      final response = await _dataSource.searchMasterIngredients(query);
      return response.data ?? [];
    } catch (_) {
      return [];
    }
  }

  // ============================================================
  // 7. NOTIFICATIONS
  // ============================================================
  static Future<Map<String, dynamic>> getNotifications() async {
    try {
      final response = await _apiClient.get<dynamic>('${ApiEndpoints.recipes}/notifications');
      if (response.success) {
        return _toRawMap(response);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  static Future<bool> markNotificationAsRead(String notificationId) async {
    try {
      final response = await _apiClient.put<dynamic>('${ApiEndpoints.recipes}/notifications/$notificationId/read');
      return response.success;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> deleteNotification(String id) async {
    try {
      final response = await _apiClient.delete<dynamic>('${ApiEndpoints.recipes}/notifications/$id');
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }
}
