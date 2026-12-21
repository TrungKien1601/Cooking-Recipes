import 'dart:io';
import '../constants/api_endpoints.dart';
import '../errors/exceptions.dart';
import '../localization/l10n_helper.dart';
import '../network/api_client.dart';
import '../network/api_response.dart';
import '../../features/scan/data/datasources/pantry_remote_datasource.dart';

/// Adapter cho ScanService cũ để tương thích 100% với các màn hình hiện tại
/// trong khi chuyển đổi hoàn toàn sang tầng Network Dio và ApiClient mới.
class ScanService {
  static final ApiClient _apiClient = ApiClient();
  static final PantryRemoteDataSource _dataSource = PantryRemoteDataSource(apiClient: _apiClient);

  static String get baseUrl => ApiEndpoints.baseUrl;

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

  static Map<String, dynamic> _errorResult(Object e, String fallbackPrefix) {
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
    return {"success": false, "message": "$fallbackPrefix: $e"};
  }

  // ============================================================
  // 1. CÁC API SCAN
  // ============================================================

  static Future<Map<String, dynamic>> scanBarcode(String barcode) async {
    try {
      final response = await _dataSource.scanBarcode(barcode);
      return _toRawMap(response);
    } catch (e) {
      return _errorResult(e, AppL10n.current.connectionError);
    }
  }

  static Future<Map<String, dynamic>> scanImage(File imageFile) async {
    try {
      final response = await _dataSource.scanImage(imageFile);
      return _toRawMap(response);
    } catch (e) {
      return _errorResult(e, AppL10n.current.imageAnalyzeError);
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
      return {"success": false, "message": AppL10n.current.errUpload(e.toString())};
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
      return {"success": false, "message": AppL10n.current.errUploadMulti(e.toString())};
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
      return {"success": false, "message": AppL10n.current.errCannotConnectServer(e.toString())};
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
      return {"success": false, "message": AppL10n.current.errServerOffline(e.toString())};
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
      return {"success": false, "message": AppL10n.current.errNetworkWithDetail(e.toString())};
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
      return {"success": false, "message": AppL10n.current.errNetworkWithDetail(e.toString())};
    }
  }

  // ============================================================
  // 3. API GỢI Ý & LỊCH SỬ
  // ============================================================

  static Future<Map<String, dynamic>> suggestRecipes(List<String> ingredients, {String? context}) async {
    try {
      final response = await _dataSource.suggestRecipes(ingredients, context: context);
      return _toRawMap(response);
    } catch (e) {
      return _errorResult(e, AppL10n.current.errAiBusy);
    }
  }

  static Future<Map<String, dynamic>> suggestChefRecipes(List<String>? specificIngredients, {String? context}) async {
    try {
      final response = await _dataSource.suggestChefRecipes(specificIngredients, context: context);
      return _toRawMap(response);
    } catch (e) {
      return _errorResult(e, AppL10n.current.errAiOverloaded);
    }
  }

  static Future<Map<String, dynamic>> getRecipeHistory() async {
    try {
      final response = await _dataSource.getRecipeHistory();
      return _toRawMap(response);
    } catch (e) {
      return {'success': false, 'message': AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  static Future<Map<String, dynamic>> clearRecipeHistory() async {
    try {
      final response = await _dataSource.clearRecipeHistory();
      return {"success": response.success};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }

  static Future<Map<String, dynamic>> deleteHistoryItems(List<String> ids) async {
    try {
      final response = await _dataSource.deleteHistoryItems(ids);
      return {"success": response.success};
    } catch (e) {
      return {"success": false, "message": AppL10n.current.connectionErrorDetail(e.toString())};
    }
  }
}
