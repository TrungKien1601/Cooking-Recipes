import 'dart:io';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../features/scan/data/datasources/pantry_remote_datasource.dart';

/// Adapter cho ScanService cũ để tương thích 100% với các màn hình hiện tại
/// trong khi chuyển đổi hoàn toàn sang tầng Network Dio và ApiClient mới.
class ScanService {
  static final ApiClient _apiClient = ApiClient();
  static final PantryRemoteDataSource _dataSource = PantryRemoteDataSource(apiClient: _apiClient);

  static String get baseUrl => ApiEndpoints.baseUrl;

  // ============================================================
  // 1. CÁC API SCAN
  // ============================================================

  static Future<Map<String, dynamic>> scanBarcode(String barcode) async {
    try {
      final response = await _dataSource.scanBarcode(barcode);
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
    }
  }

  static Future<Map<String, dynamic>> scanImage(File imageFile) async {
    try {
      final response = await _dataSource.scanImage(imageFile);
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "Lỗi xử lý ảnh: $e"};
    }
  }

  // ============================================================
  // 2. CÁC API PANTRY & UPLOAD
  // ============================================================

  static Future<Map<String, dynamic>> uploadFoodImage(File imageFile) async {
    try {
      final response = await _dataSource.uploadFoodImage(imageFile);
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "Lỗi upload: $e"};
    }
  }

  static Future<Map<String, dynamic>> uploadMultipleImages(List<File> images) async {
    try {
      final response = await _dataSource.uploadMultipleImages(images);
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "Lỗi upload nhiều ảnh: $e"};
    }
  }

  static Future<Map<String, dynamic>> addToPantry(Map<String, dynamic> itemData) async {
    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.pantry,
        data: itemData,
      );
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "Không thể kết nối Server: $e"};
    }
  }

  static Future<Map<String, dynamic>> getPantry() async {
    try {
      final response = await _apiClient.get<dynamic>(ApiEndpoints.pantry);
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "Lỗi mạng hoặc server offline: $e"};
    }
  }

  static Future<Map<String, dynamic>> updateItem(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put<dynamic>(
        ApiEndpoints.pantryItem(id),
        data: data,
      );
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "Lỗi mạng: $e"};
    }
  }

  static Future<Map<String, dynamic>> deleteItem(String id) async {
    try {
      final response = await _apiClient.delete<dynamic>(ApiEndpoints.pantryItem(id));
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success};
    } catch (e) {
      return {"success": false, "message": "Lỗi mạng: $e"};
    }
  }

  // ============================================================
  // 3. API GỢI Ý & LỊCH SỬ
  // ============================================================

  static Future<Map<String, dynamic>> suggestRecipes(List<String> ingredients, {String? context}) async {
    try {
      final response = await _dataSource.suggestRecipes(ingredients, context: context);
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "AI đang bận, thử lại sau nhé: $e"};
    }
  }

  static Future<Map<String, dynamic>> suggestChefRecipes(List<String>? specificIngredients, {String? context}) async {
    try {
      final response = await _dataSource.suggestChefRecipes(specificIngredients, context: context);
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {"success": false, "message": "Kết nối thất bại hoặc AI quá tải: $e"};
    }
  }

  static Future<Map<String, dynamic>> getRecipeHistory() async {
    try {
      final response = await _dataSource.getRecipeHistory();
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {"success": response.success, "data": response.data};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }

  static Future<Map<String, dynamic>> clearRecipeHistory() async {
    try {
      final response = await _dataSource.clearRecipeHistory();
      return {"success": response.success};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
    }
  }

  static Future<Map<String, dynamic>> deleteHistoryItems(List<String> ids) async {
    try {
      final response = await _dataSource.deleteHistoryItems(ids);
      return {"success": response.success};
    } catch (e) {
      return {"success": false, "message": "Lỗi kết nối: $e"};
    }
  }
}
