/// User Model và User Profile DTO chuẩn hóa từ MongoDB Backend
class UserModel {
  final String id;
  final String username;
  final String email;
  final String? phone;
  final String? image;
  final int role;
  final bool isVerified;
  final bool isSurveyDone;
  final String? token;
  final UserProfileModel? profile;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.phone,
    this.image,
    this.role = 3,
    this.isVerified = false,
    this.isSurveyDone = false,
    this.token,
    this.profile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, {String? token}) {
    // Backend có thể trả về user nằm trong trường 'data' hoặc trực tiếp
    final Map<String, dynamic> data = json.containsKey('data') && json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return UserModel(
      id: (data['_id'] ?? data['id'] ?? json['userId'] ?? '').toString(),
      username: (data['username'] ?? data['name'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      phone: data['phone']?.toString(),
      image: data['image']?.toString(),
      role: data['role'] is int ? data['role'] as int : int.tryParse(data['role']?.toString() ?? '3') ?? 3,
      isVerified: data['isVerified'] as bool? ?? false,
      isSurveyDone: (data['isSurveyDone'] ?? json['isSurveyDone']) as bool? ?? false,
      token: token ?? json['token']?.toString(),
      profile: data['profile'] != null && data['profile'] is Map<String, dynamic>
          ? UserProfileModel.fromJson(data['profile'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'image': image,
      'role': role,
      'isVerified': isVerified,
      'isSurveyDone': isSurveyDone,
      if (token != null) 'token': token,
      if (profile != null) 'profile': profile!.toJson(),
    };
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? phone,
    String? image,
    int? role,
    bool? isVerified,
    bool? isSurveyDone,
    String? token,
    UserProfileModel? profile,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      image: image ?? this.image,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      isSurveyDone: isSurveyDone ?? this.isSurveyDone,
      token: token ?? this.token,
      profile: profile ?? this.profile,
    );
  }
}

class UserProfileModel {
  final String? gender;
  final int? age;
  final double? height;
  final String heightUnit;
  final double? weight;
  final String weightUnit;
  final double? targetWeight;
  final List<String> healthConditions;
  final List<String> habits;
  final List<String> exclusions;
  final String? goal;
  final List<String> diets;
  final Map<String, dynamic>? nutritionTargets;

  const UserProfileModel({
    this.gender,
    this.age,
    this.height,
    this.heightUnit = 'cm',
    this.weight,
    this.weightUnit = 'kg',
    this.targetWeight,
    this.healthConditions = const [],
    this.habits = const [],
    this.exclusions = const [],
    this.goal,
    this.diets = const [],
    this.nutritionTargets,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    double? extractNestedValue(dynamic obj) {
      if (obj == null) return null;
      if (obj is Map<String, dynamic>) {
        return parseDouble(obj['value']);
      }
      return parseDouble(obj);
    }

    return UserProfileModel(
      gender: json['gender']?.toString(),
      age: json['age'] is int ? json['age'] as int : int.tryParse(json['age']?.toString() ?? ''),
      height: extractNestedValue(json['height']),
      heightUnit: json['height'] is Map ? (json['height']['unit'] ?? 'cm') : 'cm',
      weight: extractNestedValue(json['weight']),
      weightUnit: json['weight'] is Map ? (json['weight']['unit'] ?? 'kg') : 'kg',
      targetWeight: parseDouble(json['targetWeight']),
      healthConditions: (json['healthConditions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      habits: (json['habits'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      exclusions: (json['exclusions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      goal: json['goal']?.toString(),
      diets: (json['diets'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      nutritionTargets: json['nutritionTargets'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gender': gender,
      'age': age,
      'height': {'value': height, 'unit': heightUnit},
      'weight': {'value': weight, 'unit': weightUnit},
      'targetWeight': targetWeight,
      'healthConditions': healthConditions,
      'habits': habits,
      'exclusions': exclusions,
      'goal': goal,
      'diets': diets,
      if (nutritionTargets != null) 'nutritionTargets': nutritionTargets,
    };
  }
}

