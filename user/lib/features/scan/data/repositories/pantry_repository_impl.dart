import 'dart:io';
import '../../../../core/network/api_response.dart';
import '../../domain/repositories/pantry_repository.dart';
import '../datasources/pantry_remote_datasource.dart';
import '../models/pantry_item_model.dart';

class PantryRepositoryImpl implements PantryRepository {
  final PantryRemoteDataSource _remoteDataSource;

  PantryRepositoryImpl({PantryRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? PantryRemoteDataSource();

  @override
  Future<ApiResponse<List<PantryItemModel>>> getPantry() async {
    return await _remoteDataSource.getPantry();
  }

  @override
  Future<ApiResponse<PantryItemModel>> addToPantry(Map<String, dynamic> itemData) async {
    return await _remoteDataSource.addToPantry(itemData);
  }

  @override
  Future<ApiResponse<PantryItemModel>> updateItem(String id, Map<String, dynamic> data) async {
    return await _remoteDataSource.updateItem(id, data);
  }

  @override
  Future<ApiResponse<void>> deleteItem(String id) async {
    return await _remoteDataSource.deleteItem(id);
  }

  @override
  Future<ApiResponse<dynamic>> scanBarcode(String barcode) async {
    return await _remoteDataSource.scanBarcode(barcode);
  }

  @override
  Future<ApiResponse<dynamic>> scanImage(File imageFile) async {
    return await _remoteDataSource.scanImage(imageFile);
  }

  @override
  Future<ApiResponse<dynamic>> uploadFoodImage(File imageFile) async {
    return await _remoteDataSource.uploadFoodImage(imageFile);
  }

  @override
  Future<ApiResponse<dynamic>> uploadMultipleImages(List<File> images) async {
    return await _remoteDataSource.uploadMultipleImages(images);
  }

  @override
  Future<ApiResponse<dynamic>> suggestRecipes(List<String> ingredients, {String? context}) async {
    return await _remoteDataSource.suggestRecipes(ingredients, context: context);
  }

  @override
  Future<ApiResponse<dynamic>> suggestChefRecipes(List<String>? specificIngredients, {String? context}) async {
    return await _remoteDataSource.suggestChefRecipes(specificIngredients, context: context);
  }

  @override
  Future<ApiResponse<dynamic>> getRecipeHistory() async {
    return await _remoteDataSource.getRecipeHistory();
  }

  @override
  Future<ApiResponse<void>> clearRecipeHistory() async {
    return await _remoteDataSource.clearRecipeHistory();
  }

  @override
  Future<ApiResponse<void>> deleteHistoryItems(List<String> ids) async {
    return await _remoteDataSource.deleteHistoryItems(ids);
  }
}

