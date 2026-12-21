import 'dart:io';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/pantry_item_model.dart';

class PantryRemoteDataSource {
  final ApiClient _apiClient;

  PantryRemoteDataSource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Lấy danh sách đồ trong tủ lạnh
  Future<ApiResponse<List<PantryItemModel>>> getPantry() async {
    return await _apiClient.get<List<PantryItemModel>>(
      ApiEndpoints.pantry,
      fromJsonT: (data) {
        if (data is Map<String, dynamic> && data['data'] is List) {
          return (data['data'] as List)
              .map((item) => PantryItemModel.fromJson(item as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          return data
              .map((item) => PantryItemModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  /// Thêm đồ vào tủ lạnh
  Future<ApiResponse<PantryItemModel>> addToPantry(Map<String, dynamic> itemData) async {
    return await _apiClient.post<PantryItemModel>(
      ApiEndpoints.pantry,
      data: itemData,
      fromJsonT: (data) {
        if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
          return PantryItemModel.fromJson(data['data'] as Map<String, dynamic>);
        } else if (data is Map<String, dynamic>) {
          return PantryItemModel.fromJson(data);
        }
        throw Exception(AppL10n.current.errInvalidData);
      },
    );
  }

  /// Cập nhật nguyên liệu
  Future<ApiResponse<PantryItemModel>> updateItem(String id, Map<String, dynamic> data) async {
    return await _apiClient.put<PantryItemModel>(
      ApiEndpoints.pantryItem(id),
      data: data,
      fromJsonT: (resData) {
        if (resData is Map<String, dynamic> && resData['data'] is Map<String, dynamic>) {
          return PantryItemModel.fromJson(resData['data'] as Map<String, dynamic>);
        } else if (resData is Map<String, dynamic>) {
          return PantryItemModel.fromJson(resData);
        }
        throw Exception(AppL10n.current.errInvalidData);
      },
    );
  }

  /// Xóa nguyên liệu
  Future<ApiResponse<void>> deleteItem(String id) async {
    return await _apiClient.delete<void>(ApiEndpoints.pantryItem(id));
  }

  /// Quét mã vạch
  Future<ApiResponse<dynamic>> scanBarcode(String barcode) async {
    return await _apiClient.post<dynamic>(
      ApiEndpoints.scanBarcode,
      data: {'barcode': barcode.trim()},
    );
  }

  /// Quét ảnh bằng AI
  Future<ApiResponse<dynamic>> scanImage(File imageFile) async {
    return await _apiClient.uploadFile<dynamic>(
      ApiEndpoints.scanImage,
      fileKey: 'image',
      file: imageFile,
    );
  }

  /// Upload ảnh thực phẩm
  Future<ApiResponse<dynamic>> uploadFoodImage(File imageFile) async {
    return await _apiClient.uploadFile<dynamic>(
      ApiEndpoints.scanUploadFood,
      fileKey: 'image',
      file: imageFile,
    );
  }

  /// Upload nhiều ảnh thực phẩm
  Future<ApiResponse<dynamic>> uploadMultipleImages(List<File> images) async {
    return await _apiClient.uploadMultipleFiles<dynamic>(
      ApiEndpoints.scanUploadMultipleFoods,
      fileKey: 'images',
      files: images,
    );
  }

  /// Gợi ý món ăn (Guest)
  Future<ApiResponse<dynamic>> suggestRecipes(List<String> ingredients, {String? context}) async {
    return await _apiClient.post<dynamic>(
      ApiEndpoints.suggestGuest,
      data: {
        'ingredients': ingredients,
        'context': context ?? '',
      },
    );
  }

  /// Gợi ý món ăn (Chef AI)
  Future<ApiResponse<dynamic>> suggestChefRecipes(List<String>? specificIngredients, {String? context}) async {
    return await _apiClient.post<dynamic>(
      ApiEndpoints.suggestChef,
      data: {
        'ingredients': specificIngredients ?? [],
        'context': context ?? '',
      },
    );
  }

  /// Lịch sử gợi ý món ăn
  Future<ApiResponse<dynamic>> getRecipeHistory() async {
    return await _apiClient.get<dynamic>(ApiEndpoints.pantryHistory);
  }

  /// Xóa toàn bộ lịch sử
  Future<ApiResponse<void>> clearRecipeHistory() async {
    return await _apiClient.delete<void>(ApiEndpoints.pantryHistory);
  }

  /// Xóa các mục lịch sử
  Future<ApiResponse<void>> deleteHistoryItems(List<String> ids) async {
    return await _apiClient.post<void>(
      ApiEndpoints.deletePantryHistory,
      data: {'ids': ids},
    );
  }
}

