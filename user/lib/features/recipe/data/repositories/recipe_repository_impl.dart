import 'dart:io';
import '../../../../core/network/api_response.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/recipe_remote_datasource.dart';
import '../models/recipe_model.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeRemoteDataSource _remoteDataSource;

  RecipeRepositoryImpl({RecipeRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? RecipeRemoteDataSource();

  @override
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
    return await _remoteDataSource.getRecipes(
      page: page,
      limit: limit,
      search: search,
      difficulty: difficulty,
      mealTimeTags: mealTimeTags,
      dietTags: dietTags,
      regionTags: regionTags,
      dishtypeTags: dishtypeTags,
      authorId: authorId,
      status: status,
      excludeAi: excludeAi,
    );
  }

  @override
  Future<ApiResponse<RecipeModel>> getRecipeDetail(String id) async {
    return await _remoteDataSource.getRecipeDetail(id);
  }

  @override
  Future<ApiResponse<RecipeModel>> createRecipe(
    Map<String, dynamic> data,
    File? imageFile,
  ) async {
    return await _remoteDataSource.createRecipe(data, imageFile);
  }

  @override
  Future<ApiResponse<RecipeModel>> updateRecipe(
    String id,
    Map<String, dynamic> data,
    File? imageFile,
  ) async {
    return await _remoteDataSource.updateRecipe(id, data, imageFile);
  }

  @override
  Future<ApiResponse<void>> deleteRecipe(String id) async {
    return await _remoteDataSource.deleteRecipe(id);
  }

  @override
  Future<ApiResponse<bool>> toggleBookmark(String recipeId) async {
    return await _remoteDataSource.toggleBookmark(recipeId);
  }

  @override
  Future<ApiResponse<List<RecipeModel>>> getSavedRecipes({
    int page = 1,
    int limit = 10,
  }) async {
    return await _remoteDataSource.getSavedRecipes(page: page, limit: limit);
  }

  @override
  Future<ApiResponse<String>> uploadVideo(File videoFile) async {
    return await _remoteDataSource.uploadVideo(videoFile);
  }

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> searchMasterIngredients(String query) async {
    return await _remoteDataSource.searchMasterIngredients(query);
  }
}

