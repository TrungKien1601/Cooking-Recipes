import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';

class UtilService {
  static final ApiClient _apiClient = ApiClient();

  static String get baseUrl => '${ApiEndpoints.baseUrl}/utils';
  static String get domain => ApiEndpoints.baseUrl.replaceAll('/api', '');

  // ============================================================
  // TÌM ẢNH (Gọi qua Backend để bảo mật API Key)
  // ============================================================
  static Future<String?> searchImage(String query) async {
    try {
      final response = await _apiClient.get<dynamic>(
        ApiEndpoints.searchImage,
        queryParameters: {'query': query},
      );

      if (response.success && response.data != null) {
        if (response.data is Map<String, dynamic>) {
          return response.data['data']?.toString();
        }
        return response.data.toString();
      }
      return null;
    } catch (e) {
      print("UtilService Error: $e");
      return null;
    }
  }
}
