import 'dart:io';
import 'package:flutter/foundation.dart';

import '../../data/models/pantry_item_model.dart';
import '../../data/repositories/pantry_repository_impl.dart';
import '../../domain/repositories/pantry_repository.dart';

class PantryProvider extends ChangeNotifier {
  final PantryRepository _repository;

  List<PantryItemModel> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  PantryProvider({PantryRepository? repository})
      : _repository = repository ?? PantryRepositoryImpl();

  // --- GETTERS ---
  List<PantryItemModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Nhóm theo hạn sử dụng
  List<PantryItemModel> get freshItems =>
      _items.where((item) => item.status == 'fresh').toList();

  List<PantryItemModel> get warningItems =>
      _items.where((item) => item.status == 'warning').toList();

  List<PantryItemModel> get expiredItems =>
      _items.where((item) => item.status == 'expired').toList();

  // Lọc theo nơi lưu trữ (Ngăn mát, Ngăn đông, Tủ bếp)
  List<PantryItemModel> getItemsByStorage(String storage) {
    if (storage == 'Tất cả') return _items;
    return _items.where((item) => item.storage == storage).toList();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // --- 1. LẤY DANH SÁCH TỦ LẠNH ---
  Future<void> fetchPantry() async {
    _setLoading(true);
    try {
      final response = await _repository.getPantry();
      if (response.success && response.data != null) {
        _items = response.data!;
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

  // --- 2. THÊM VÀO TỦ LẠNH ---
  Future<bool> addItem(Map<String, dynamic> itemData) async {
    _setLoading(true);
    try {
      final response = await _repository.addToPantry(itemData);
      _setLoading(false);
      if (response.success && response.data != null) {
        _items.insert(0, response.data!);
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

  // --- 3. CẬP NHẬT MỤC TỦ LẠNH ---
  Future<bool> updateItem(String id, Map<String, dynamic> data) async {
    _setLoading(true);
    try {
      final response = await _repository.updateItem(id, data);
      _setLoading(false);
      if (response.success && response.data != null) {
        final index = _items.indexWhere((item) => item.id == id);
        if (index != -1) {
          _items[index] = response.data!;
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

  // --- 4. XÓA MỤC KHỎI TỦ LẠNH ---
  Future<bool> deleteItem(String id) async {
    _setLoading(true);
    try {
      final response = await _repository.deleteItem(id);
      _setLoading(false);
      if (response.success) {
        _items.removeWhere((item) => item.id == id);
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

  // --- 5. SCAN BARCODE ---
  Future<dynamic> scanBarcode(String barcode) async {
    _setLoading(true);
    try {
      final response = await _repository.scanBarcode(barcode);
      _setLoading(false);
      return response.data;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return null;
    }
  }

  // --- 6. SCAN ẢNH BẰNG AI ---
  Future<dynamic> scanImage(File imageFile) async {
    _setLoading(true);
    try {
      final response = await _repository.scanImage(imageFile);
      _setLoading(false);
      return response.data;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return null;
    }
  }

  // --- 7. GỢI Ý MÓN ĂN (CHEF AI) ---
  Future<dynamic> suggestChefRecipes({
    List<String>? specificIngredients,
    String? context,
  }) async {
    _setLoading(true);
    try {
      final response = await _repository.suggestChefRecipes(
        specificIngredients,
        context: context,
      );
      _setLoading(false);
      return response.data;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return null;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

