/// Pantry Item Model chuẩn hóa từ MongoDB PantryItem Schema
class PantryItemModel {
  final String id;
  final String userId;
  final String name;
  final String? masterIngredientId;
  final String? imageUrl;
  final double quantity;
  final double weight;
  final String unit;
  final double calories;
  final DateTime? expiryDate;
  final String storage; // 'Ngăn mát' | 'Ngăn đông' | 'Tủ bếp'
  final String? note;
  final String addMethod; // 'BARCODE' | 'SCAN_IMAGE' | 'MANUAL'
  final DateTime? createdAt;

  const PantryItemModel({
    required this.id,
    required this.userId,
    required this.name,
    this.masterIngredientId,
    this.imageUrl,
    this.quantity = 1,
    this.weight = 0,
    this.unit = 'cái',
    this.calories = 0,
    this.expiryDate,
    this.storage = 'Ngăn mát',
    this.note,
    this.addMethod = 'MANUAL',
    this.createdAt,
  });

  /// Tính số ngày còn lại đến hạn sử dụng
  int? get daysUntilExpiration {
    if (expiryDate == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiryDate!.year, expiryDate!.month, expiryDate!.day);
    return exp.difference(today).inDays;
  }

  /// Trạng thái hạn sử dụng: 'expired' (đỏ), 'warning' (vàng <= 3 ngày), 'fresh' (xanh > 3 ngày)
  String get status {
    final days = daysUntilExpiration;
    if (days == null) return 'unknown';
    if (days < 0) return 'expired';
    if (days <= 3) return 'warning';
    return 'fresh';
  }

  factory PantryItemModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    DateTime? parseDate(dynamic d) {
      if (d == null) return null;
      if (d is DateTime) return d;
      return DateTime.tryParse(d.toString());
    }

    return PantryItemModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: (json['user'] ?? json['userId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      masterIngredientId: json['masterIngredient']?.toString(),
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString(),
      quantity: parseDouble(json['quantity']),
      weight: parseDouble(json['weight']),
      unit: (json['unit'] ?? 'cái').toString(),
      calories: parseDouble(json['calories']),
      expiryDate: parseDate(json['expiryDate']),
      storage: (json['storage'] ?? 'Ngăn mát').toString(),
      note: json['note']?.toString(),
      addMethod: (json['addMethod'] ?? 'MANUAL').toString(),
      createdAt: parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'user': userId,
      'name': name,
      if (masterIngredientId != null) 'masterIngredient': masterIngredientId,
      'image_url': imageUrl,
      'quantity': quantity,
      'weight': weight,
      'unit': unit,
      'calories': calories,
      if (expiryDate != null) 'expiryDate': expiryDate!.toIso8601String(),
      'storage': storage,
      'note': note,
      'addMethod': addMethod,
    };
  }
}

