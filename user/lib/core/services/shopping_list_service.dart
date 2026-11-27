import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../feature/services/scan_service.dart';

class ShoppingItem {
  final String id;
  final String name;
  final String amount;
  final String recipeName;
  final bool isBought;
  final DateTime createdAt;

  ShoppingItem({
    required this.id,
    required this.name,
    this.amount = '',
    this.recipeName = '',
    this.isBought = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'recipeName': recipeName,
        'isBought': isBought,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        amount: json['amount'] ?? '',
        recipeName: json['recipeName'] ?? '',
        isBought: json['isBought'] ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      );

  ShoppingItem copyWith({
    bool? isBought,
    String? name,
    String? amount,
  }) {
    return ShoppingItem(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      recipeName: recipeName,
      isBought: isBought ?? this.isBought,
      createdAt: createdAt,
    );
  }
}

class ShoppingListService extends ChangeNotifier {
  static const String _storageKey = 'cooking_shopping_list_items';

  static final ShoppingListService _instance = ShoppingListService._internal();
  factory ShoppingListService() => _instance;
  ShoppingListService._internal();

  List<ShoppingItem> _items = [];
  bool _isLoaded = false;

  List<ShoppingItem> get items => List.unmodifiable(_items);
  int get totalCount => _items.length;
  int get boughtCount => _items.where((i) => i.isBought).length;
  int get pendingCount => _items.where((i) => !i.isBought).length;

  Future<void> init() async {
    if (_isLoaded) return;
    await _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonStr = prefs.getString(_storageKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonStr);
        _items = decoded.map((e) => ShoppingItem.fromJson(e)).toList();
      } else {
        _items = [];
      }
      _isLoaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Lỗi load Shopping List: $e");
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded =
          jsonEncode(_items.map((i) => i.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Lỗi lưu Shopping List: $e");
    }
  }

  Future<void> addItem(String name, {String amount = '', String recipeName = ''}) async {
    await init();
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;

    // Tránh thêm trùng nếu món đó đã có trong danh sách
    final existingIndex = _items.indexWhere((i) =>
        i.name.toLowerCase() == cleanName.toLowerCase() && !i.isBought);

    if (existingIndex != -1) {
      return;
    }

    final newItem = ShoppingItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: cleanName,
      amount: amount.trim(),
      recipeName: recipeName.trim(),
    );

    _items.insert(0, newItem);
    await _saveToPrefs();
  }

  Future<int> addRecipeIngredients(
      String recipeName, List<Map<String, String>> ingredients) async {
    await init();
    int addedCount = 0;

    for (final ing in ingredients) {
      final name = ing['name']?.trim() ?? '';
      final amount = ing['amount']?.trim() ?? '';
      if (name.isEmpty) continue;

      final bool alreadyExists = _items.any((i) =>
          i.name.toLowerCase() == name.toLowerCase() && !i.isBought);

      if (!alreadyExists) {
        _items.insert(
          0,
          ShoppingItem(
            id: "${DateTime.now().millisecondsSinceEpoch}_$addedCount",
            name: name,
            amount: amount,
            recipeName: recipeName,
          ),
        );
        addedCount++;
      }
    }

    if (addedCount > 0) {
      await _saveToPrefs();
    }
    return addedCount;
  }

  Future<void> toggleBought(String id) async {
    final index = _items.indexWhere((i) => i.id == id);
    if (index != -1) {
      _items[index] = _items[index].copyWith(isBought: !_items[index].isBought);
      await _saveToPrefs();
    }
  }

  Future<void> removeItem(String id) async {
    _items.removeWhere((i) => i.id == id);
    await _saveToPrefs();
  }

  Future<void> clearBought() async {
    _items.removeWhere((i) => i.isBought);
    await _saveToPrefs();
  }

  Future<void> clearAll() async {
    _items.clear();
    await _saveToPrefs();
  }

  /// Chuyển toàn bộ các món đã mua vào Tủ lạnh thông minh và xóa khỏi giỏ đi chợ
  Future<int> transferBoughtToPantry() async {
    final boughtItems = _items.where((i) => i.isBought).toList();
    if (boughtItems.isEmpty) return 0;

    int successCount = 0;
    final now = DateTime.now();
    // Mặc định hạn sử dụng 5 ngày tới cho thực phẩm mới mua
    final defaultExpiry = now.add(const Duration(days: 5)).toIso8601String();

    for (final item in boughtItems) {
      try {
        final payload = {
          "name": item.name,
          "quantity": 1.0,
          "weight": 0.0,
          "expiryDate": defaultExpiry,
          "storage": "Ngăn mát",
        };
        final result = await ScanService.addToPantry(payload);
        if (result['success'] == true) {
          successCount++;
        }
      } catch (e) {
        debugPrint("❌ Lỗi chuyển món '${item.name}' vào tủ lạnh: $e");
      }
    }

    if (successCount > 0) {
      _items.removeWhere((i) => i.isBought);
      await _saveToPrefs();
    }

    return successCount;
  }
}

