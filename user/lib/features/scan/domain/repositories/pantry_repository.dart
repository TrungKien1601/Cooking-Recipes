import 'dart:io';
import '../../../../core/network/api_response.dart';
import '../../data/models/pantry_item_model.dart';

abstract class PantryRepository {
  /// Lấy danh sách nguyên liệu trong tủ lạnh
  Future<ApiResponse<List<PantryItemModel>>> getPantry();

  /// Thêm nguyên liệu vào tủ lạnh
  Future<ApiResponse<PantryItemModel>> addToPantry(Map<String, dynamic> itemData);

  /// Cập nhật nguyên liệu trong tủ lạnh
  Future<ApiResponse<PantryItemModel>> updateItem(String id, Map<String, dynamic> data);

  /// Xóa nguyên liệu khỏi tủ lạnh
  Future<ApiResponse<void>> deleteItem(String id);

  /// Quét mã vạch nguyên liệu
  Future<ApiResponse<dynamic>> scanBarcode(String barcode);

  /// Quét ảnh nguyên liệu bằng AI
  Future<ApiResponse<dynamic>> scanImage(File imageFile);

  /// Tải lên ảnh thực phẩm
  Future<ApiResponse<dynamic>> uploadFoodImage(File imageFile);

  /// Tải lên nhiều ảnh thực phẩm cùng lúc
  Future<ApiResponse<dynamic>> uploadMultipleImages(List<File> images);

  /// Gợi ý món ăn từ nguyên liệu (Guest)
  Future<ApiResponse<dynamic>> suggestRecipes(List<String> ingredients, {String? context});

  /// Gợi ý món ăn thông minh từ Tủ lạnh (Chef AI)
  Future<ApiResponse<dynamic>> suggestChefRecipes(List<String>? specificIngredients, {String? context});

  /// Lấy lịch sử gợi ý món ăn
  Future<ApiResponse<dynamic>> getRecipeHistory();

  /// Xóa toàn bộ lịch sử gợi ý
  Future<ApiResponse<void>> clearRecipeHistory();

  /// Xóa các mục lịch sử được chọn
  Future<ApiResponse<void>> deleteHistoryItems(List<String> ids);
}

