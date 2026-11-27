import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../features/recipe/data/datasources/recipe_remote_datasource.dart';

/// Adapter cho RecipeService cũ để tương thích 100% với các màn hình hiện tại
/// trong khi chuyển đổi ngầm sang tầng Network Dio và ApiClient mới.
class RecipeService {
  static final ApiClient _apiClient = ApiClient();
  static final RecipeRemoteDataSource _dataSource = RecipeRemoteDataSource(apiClient: _apiClient);

  static String get baseUrl => '${ApiEndpoints.baseUrl}/recipes';
  static String get domain => ApiEndpoints.baseUrl.replaceAll('/api', '');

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

      if (response.success && response.data != null) {
        if (response.data is Map<String, dynamic>) {
          return Map<String, dynamic>.from(response.data as Map);
        }
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
    }
  }

  // ============================================================
  // 2. TẠO & UPDATE CÔNG THỨC
  // ============================================================

  static Future<Map<String, dynamic>> getCreateOptions() async {
    try {
      final response = await _apiClient.get<dynamic>(ApiEndpoints.initCreateRecipe);
      if (response.success && response.data != null && response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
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
      return {"success": false, "message": "Lỗi kết nối: $e"};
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
      return {"success": false, "message": "Lỗi kết nối: $e"};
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
      if (response.success && response.data != null && response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
    }
  }

  static Future<Map<String, dynamic>> deleteRecipe(String id) async {
    try {
      final response = await _apiClient.delete<dynamic>(ApiEndpoints.recipeDetail(id));
      if (response.success) {
        return {"success": true, "message": "Xóa thành công"};
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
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
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
    }
  }

  static Future<Map<String, dynamic>> getSavedRecipes({int page = 1, int limit = 10}) async {
    try {
      final response = await _apiClient.get<dynamic>(
        '${ApiEndpoints.recipes}/saved',
        queryParameters: {'page': page, 'limit': limit},
      );
      if (response.success && response.data != null && response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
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
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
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
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": false, "message": response.message};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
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
      return {"success": false, "message": "Lỗi kết nối: $e"};
    }
  }
}
