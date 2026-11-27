/// Recipe Data Models chuẩn hóa từ Backend MongoDB
class RecipeModel {
  final String id;
  final String name;
  final String description;
  final String? authorId;
  final String? authorName;
  final String? authorAvatar;
  final String source; // 'User' | 'AI'
  final String? image;
  final String? video;
  final int servings;
  final int cookTimeMinutes;
  final String difficulty;
  final String status;
  final List<IngredientModel> ingredients;
  final List<String> searchIngredients;
  final List<RecipeStepModel> steps;
  final String? chefTips;
  final NutritionModel? nutrition;
  final List<String> mealTimeTags;
  final List<String> dietTags;
  final List<String> regionTags;
  final List<String> dishtypeTags;
  final bool isBookmarked;
  final DateTime? createdAt;

  const RecipeModel({
    required this.id,
    required this.name,
    this.description = '',
    this.authorId,
    this.authorName,
    this.authorAvatar,
    this.source = 'User',
    this.image,
    this.video,
    this.servings = 1,
    this.cookTimeMinutes = 30,
    this.difficulty = 'Trung bình',
    this.status = 'Chờ duyệt',
    this.ingredients = const [],
    this.searchIngredients = const [],
    this.steps = const [],
    this.chefTips,
    this.nutrition,
    this.mealTimeTags = const [],
    this.dietTags = const [],
    this.regionTags = const [],
    this.dishtypeTags = const [],
    this.isBookmarked = false,
    this.createdAt,
  });

  RecipeModel copyWith({
    String? id,
    String? name,
    String? description,
    String? authorId,
    String? authorName,
    String? authorAvatar,
    String? source,
    String? image,
    String? video,
    int? servings,
    int? cookTimeMinutes,
    String? difficulty,
    String? status,
    List<IngredientModel>? ingredients,
    List<String>? searchIngredients,
    List<RecipeStepModel>? steps,
    String? chefTips,
    NutritionModel? nutrition,
    List<String>? mealTimeTags,
    List<String>? dietTags,
    List<String>? regionTags,
    List<String>? dishtypeTags,
    bool? isBookmarked,
    DateTime? createdAt,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      source: source ?? this.source,
      image: image ?? this.image,
      video: video ?? this.video,
      servings: servings ?? this.servings,
      cookTimeMinutes: cookTimeMinutes ?? this.cookTimeMinutes,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
      ingredients: ingredients ?? this.ingredients,
      searchIngredients: searchIngredients ?? this.searchIngredients,
      steps: steps ?? this.steps,
      chefTips: chefTips ?? this.chefTips,
      nutrition: nutrition ?? this.nutrition,
      mealTimeTags: mealTimeTags ?? this.mealTimeTags,
      dietTags: dietTags ?? this.dietTags,
      regionTags: regionTags ?? this.regionTags,
      dishtypeTags: dishtypeTags ?? this.dishtypeTags,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    String? authorId;
    String? authorName;
    String? authorAvatar;

    if (json['author'] != null) {
      if (json['author'] is Map<String, dynamic>) {
        final authorMap = json['author'] as Map<String, dynamic>;
        authorId = authorMap['_id']?.toString() ?? authorMap['id']?.toString();
        authorName = authorMap['username']?.toString() ?? authorMap['name']?.toString();
        authorAvatar = authorMap['image']?.toString();
      } else {
        authorId = json['author'].toString();
      }
    }

    List<String> parseTags(dynamic tags) {
      if (tags is List) {
        return tags.map((t) {
          if (t is Map) return (t['name'] ?? t['_id'] ?? '').toString();
          return t.toString();
        }).toList();
      }
      return [];
    }

    return RecipeModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      authorId: authorId,
      authorName: authorName,
      authorAvatar: authorAvatar,
      source: (json['source'] ?? 'User').toString(),
      image: json['image']?.toString(),
      video: json['video']?.toString(),
      servings: json['servings'] is int ? json['servings'] as int : int.tryParse(json['servings']?.toString() ?? '1') ?? 1,
      cookTimeMinutes: json['cookTimeMinutes'] is int
          ? json['cookTimeMinutes'] as int
          : int.tryParse(json['cookTimeMinutes']?.toString() ?? '30') ?? 30,
      difficulty: (json['difficulty'] ?? 'Trung bình').toString(),
      status: (json['status'] ?? 'Chờ duyệt').toString(),
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((i) => IngredientModel.fromJson(i as Map<String, dynamic>))
              .toList() ??
          [],
      searchIngredients: (json['search_ingredients'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      steps: (json['steps'] as List<dynamic>?)
              ?.map((s) => RecipeStepModel.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      chefTips: json['chef_tips']?.toString() ?? json['chefTips']?.toString(),
      nutrition: json['nutritionAnalysis'] != null && json['nutritionAnalysis'] is Map<String, dynamic>
          ? NutritionModel.fromJson(json['nutritionAnalysis'] as Map<String, dynamic>)
          : null,
      mealTimeTags: parseTags(json['mealTimeTags']),
      dietTags: parseTags(json['dietTags']),
      regionTags: parseTags(json['regionTags']),
      dishtypeTags: parseTags(json['dishtypeTags']),
      isBookmarked: json['isSaved'] as bool? ?? json['isBookmarked'] as bool? ?? false,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'description': description,
      'author': authorId,
      'source': source,
      'image': image,
      'video': video,
      'servings': servings,
      'cookTimeMinutes': cookTimeMinutes,
      'difficulty': difficulty,
      'status': status,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'search_ingredients': searchIngredients,
      'steps': steps.map((s) => s.toJson()).toList(),
      'chef_tips': chefTips,
      if (nutrition != null) 'nutritionAnalysis': nutrition!.toJson(),
      'isSaved': isBookmarked,
    };
  }
}

class IngredientModel {
  final String name;
  final double quantity;
  final String unit;
  final String? masterIngredient;

  const IngredientModel({
    required this.name,
    this.quantity = 0.0,
    this.unit = 'g',
    this.masterIngredient,
  });

  factory IngredientModel.fromJson(Map<String, dynamic> json) {
    double parseQty(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    return IngredientModel(
      name: (json['name'] ?? '').toString(),
      quantity: parseQty(json['quantity']),
      unit: (json['unit'] ?? 'g').toString(),
      masterIngredient: json['masterIngredient']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
      if (masterIngredient != null) 'masterIngredient': masterIngredient,
    };
  }
}

class RecipeStepModel {
  final String description;
  final String? image;

  const RecipeStepModel({
    required this.description,
    this.image,
  });

  factory RecipeStepModel.fromJson(Map<String, dynamic> json) {
    return RecipeStepModel(
      description: (json['description'] ?? '').toString(),
      image: json['image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      if (image != null) 'image': image,
    };
  }
}

class NutritionModel {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double sodium;
  final double sugars;

  const NutritionModel({
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.sodium = 0,
    this.sugars = 0,
  });

  factory NutritionModel.fromJson(Map<String, dynamic> json) {
    double parseVal(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return NutritionModel(
      calories: parseVal(json['calories']),
      protein: parseVal(json['protein']),
      carbs: parseVal(json['carbs']),
      fat: parseVal(json['fat']),
      sodium: parseVal(json['sodium']),
      sugars: parseVal(json['sugars']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'sodium': sodium,
      'sugars': sugars,
    };
  }
}
