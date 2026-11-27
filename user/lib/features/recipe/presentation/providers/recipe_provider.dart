import 'dart:io';
import 'package:flutter/foundation.dart';

import '../../data/models/recipe_model.dart';
import '../../data/repositories/recipe_repository_impl.dart';
import '../../domain/repositories/recipe_repository.dart';

class RecipeProvider extends ChangeNotifier {
  final RecipeRepository _repository;

  List<RecipeModel> _recipes = [];
  List<RecipeModel> _savedRecipes = [];
  RecipeModel? _currentRecipe;
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMore = true;

  RecipeProvider({RecipeRepository? repository})
      : _repository = repository ?? RecipeRepositoryImpl();

  // --- GETTERS ---
  List<RecipeModel> get recipes => _recipes;
  List<RecipeModel> get savedRecipes => _savedRecipes;
  RecipeModel? get currentRecipe => _currentRecipe;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // --- 1. LẤY DANH SÁCH CÔNG THỨC (PHÂN TRANG) ---
  Future<void> fetchRecipes({
    bool refresh = false,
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
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _recipes = [];
    }

    if (!_hasMore && !refresh) return;

    _setLoading(true);
    try {
      final response = await _repository.getRecipes(
        page: _currentPage,
        limit: 10,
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

      if (response.success && response.data != null) {
        final newRecipes = response.data!;
        if (newRecipes.length < 10) {
          _hasMore = false;
        }

        if (refresh) {
          _recipes = newRecipes;
        } else {
          _recipes.addAll(newRecipes);
        }

        _currentPage++;
        _errorMessage = null;
      } else {
        _errorMessage = response.message;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  // --- 2. CHI TIẾT CÔNG THỨC ---
  Future<RecipeModel?> fetchRecipeDetail(String id) async {
    _setLoading(true);
    try {
      final response = await _repository.getRecipeDetail(id);
      if (response.success && response.data != null) {
        _currentRecipe = response.data;
        _errorMessage = null;
        _setLoading(false);
        return _currentRecipe;
      } else {
        _errorMessage = response.message;
        _setLoading(false);
        return null;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return null;
    }
  }

  // --- 3. TẠO CÔNG THỨC MỚI ---
  Future<RecipeModel?> createRecipe(Map<String, dynamic> data, File? imageFile) async {
    _setLoading(true);
    try {
      final response = await _repository.createRecipe(data, imageFile);
      _setLoading(false);
      if (response.success && response.data != null) {
        _recipes.insert(0, response.data!);
        _errorMessage = null;
        notifyListeners();
        return response.data;
      } else {
        _errorMessage = response.message;
        return null;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return null;
    }
  }

  // --- 4. CẬP NHẬT CÔNG THỨC ---
  Future<bool> updateRecipe(String id, Map<String, dynamic> data, File? imageFile) async {
    _setLoading(true);
    try {
      final response = await _repository.updateRecipe(id, data, imageFile);
      _setLoading(false);
      if (response.success && response.data != null) {
        final index = _recipes.indexWhere((r) => r.id == id);
        if (index != -1) {
          _recipes[index] = response.data!;
        }
        if (_currentRecipe?.id == id) {
          _currentRecipe = response.data;
        }
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 5. XÓA CÔNG THỨC ---
  Future<bool> deleteRecipe(String id) async {
    _setLoading(true);
    try {
      final response = await _repository.deleteRecipe(id);
      _setLoading(false);
      if (response.success) {
        _recipes.removeWhere((r) => r.id == id);
        _savedRecipes.removeWhere((r) => r.id == id);
        if (_currentRecipe?.id == id) _currentRecipe = null;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // --- 6. TOGGLE BOOKMARK ---
  Future<bool> toggleBookmark(String recipeId) async {
    try {
      final response = await _repository.toggleBookmark(recipeId);
      if (response.success) {
        final isBookmarked = response.data ?? false;
        final index = _recipes.indexWhere((r) => r.id == recipeId);
        if (index != -1) {
          _recipes[index] = _recipes[index].copyWith(isBookmarked: isBookmarked);
        }
        if (_currentRecipe?.id == recipeId) {
          _currentRecipe = _currentRecipe!.copyWith(isBookmarked: isBookmarked);
        }
        notifyListeners();
        return isBookmarked;
      }
      return false;
    } catch (e) {
      debugPrint('Toggle bookmark error: $e');
      return false;
    }
  }

  // --- 7. LẤY DANH SÁCH ĐÃ LƯU ---
  Future<void> fetchSavedRecipes({bool refresh = false}) async {
    _setLoading(true);
    try {
      final response = await _repository.getSavedRecipes();
      if (response.success && response.data != null) {
        _savedRecipes = response.data!;
        _errorMessage = null;
      } else {
        _errorMessage = response.message;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
