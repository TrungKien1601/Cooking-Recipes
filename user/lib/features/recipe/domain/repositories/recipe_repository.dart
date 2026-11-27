import 'dart:io';
import '../../../../core/network/api_response.dart';
import '../../data/models/recipe_model.dart';

abstract class RecipeRepository {
  /// Lấy danh sách công thức (phân trang, tìm kiếm, bộ lọc)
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
  });

  /// Lấy chi tiết một công thức
  Future<ApiResponse<RecipeModel>> getRecipeDetail(String id);

  /// Tạo công thức mới (hỗ trợ ảnh bìa)
  Future<ApiResponse<RecipeModel>> createRecipe(
    Map<String, dynamic> data,
    File? imageFile,
  );

  /// Cập nhật công thức
  Future<ApiResponse<RecipeModel>> updateRecipe(
    String id,
    Map<String, dynamic> data,
    File? imageFile,
  );

  /// Xóa công thức
  Future<ApiResponse<void>> deleteRecipe(String id);

  /// Bật/Tắt lưu công thức (Bookmark)
  Future<ApiResponse<bool>> toggleBookmark(String recipeId);

  /// Lấy danh sách công thức đã lưu
  Future<ApiResponse<List<RecipeModel>>> getSavedRecipes({
    int page = 1,
    int limit = 10,
  });

  /// Tải lên video nấu ăn
  Future<ApiResponse<String>> uploadVideo(File videoFile);

  /// Tìm kiếm nguyên liệu chuẩn (Master Ingredients)
  Future<ApiResponse<List<Map<String, dynamic>>>> searchMasterIngredients(String query);
}

