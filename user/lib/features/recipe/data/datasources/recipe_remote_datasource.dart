import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/recipe_model.dart';

class RecipeRemoteDataSource {
  final ApiClient _apiClient;

  RecipeRemoteDataSource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Lấy danh sách công thức
  Future<ApiResponse<List<RecipeModel>>> getRecipes({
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

    return await _apiClient.get<List<RecipeModel>>(
      ApiEndpoints.recipes,
      queryParameters: queryParams,
      fromJsonT: (data) {
        if (data is Map<String, dynamic> && data['recipes'] is List) {
          return (data['recipes'] as List)
              .map((item) => RecipeModel.fromJson(item as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          return data
              .map((item) => RecipeModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  /// Lấy chi tiết công thức
  Future<ApiResponse<RecipeModel>> getRecipeDetail(String id) async {
    return await _apiClient.get<RecipeModel>(
      ApiEndpoints.recipeDetail(id),
      fromJsonT: (data) {
        if (data is Map<String, dynamic> && data['recipe'] != null) {
          return RecipeModel.fromJson(data['recipe'] as Map<String, dynamic>);
        } else if (data is Map<String, dynamic>) {
          return RecipeModel.fromJson(data);
        }
        throw Exception(AppL10n.current.errInvalidRecipeData);
      },
    );
  }

  /// Tạo công thức mới
  Future<ApiResponse<RecipeModel>> createRecipe(
    Map<String, dynamic> data,
    File? imageFile,
  ) async {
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

    return ApiResponse<RecipeModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: (resData) {
        if (resData is Map<String, dynamic>) {
          return RecipeModel.fromJson(resData['recipe'] ?? resData);
        }
        return RecipeModel.fromJson(response.data as Map<String, dynamic>);
      },
      statusCode: response.statusCode,
    );
  }

  /// Cập nhật công thức
  Future<ApiResponse<RecipeModel>> updateRecipe(
    String id,
    Map<String, dynamic> data,
    File? imageFile,
  ) async {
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

    return ApiResponse<RecipeModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: (resData) {
        if (resData is Map<String, dynamic>) {
          return RecipeModel.fromJson(resData['recipe'] ?? resData);
        }
        return RecipeModel.fromJson(response.data as Map<String, dynamic>);
      },
      statusCode: response.statusCode,
    );
  }

  /// Xóa công thức
  Future<ApiResponse<void>> deleteRecipe(String id) async {
    return await _apiClient.delete<void>(ApiEndpoints.recipeDetail(id));
  }

  /// Toggle Bookmark
  Future<ApiResponse<bool>> toggleBookmark(String recipeId) async {
    return await _apiClient.post<bool>(
      ApiEndpoints.toggleBookmark,
      data: {'recipeId': recipeId},
      fromJsonT: (data) {
        if (data is Map<String, dynamic> && data['isSaved'] != null) {
          return data['isSaved'] as bool;
        }
        return true;
      },
    );
  }

  /// Lấy danh sách công thức đã lưu
  Future<ApiResponse<List<RecipeModel>>> getSavedRecipes({
    int page = 1,
    int limit = 10,
  }) async {
    return await _apiClient.get<List<RecipeModel>>(
      '${ApiEndpoints.recipes}/saved',
      queryParameters: {'page': page, 'limit': limit},
      fromJsonT: (data) {
        if (data is Map<String, dynamic> && data['recipes'] is List) {
          return (data['recipes'] as List)
              .map((item) => RecipeModel.fromJson(item as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          return data
              .map((item) => RecipeModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  /// Upload video công thức
  Future<ApiResponse<String>> uploadVideo(File videoFile) async {
    return await _apiClient.uploadFile<String>(
      ApiEndpoints.uploadRecipeVideo,
      fileKey: 'video',
      file: videoFile,
      fromJsonT: (data) {
        if (data is Map<String, dynamic>) {
          return (data['data'] ?? data['url'] ?? data['video'])?.toString() ?? '';
        }
        return data.toString();
      },
    );
  }

  /// Tìm kiếm Master Ingredients
  Future<ApiResponse<List<Map<String, dynamic>>>> searchMasterIngredients(String query) async {
    return await _apiClient.get<List<Map<String, dynamic>>>(
      '${ApiEndpoints.recipes}/ingredients/search',
      queryParameters: {'q': query},
      fromJsonT: (data) {
        if (data is Map<String, dynamic> && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        } else if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
        return [];
      },
    );
  }

  /// Khởi tạo tùy chọn tạo công thức
  Future<ApiResponse<Map<String, dynamic>>> getCreateOptions() async {
    return await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.initCreateRecipe,
      fromJsonT: (data) => data is Map<String, dynamic> ? data : {},
    );
  }
}

