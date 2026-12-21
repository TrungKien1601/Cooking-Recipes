import '../config/app_env.dart';

class ApiEndpoints {
  ApiEndpoints._();

  /// Active environment name (`dev`, `staging`, or `prod`)
  static String get environmentName => AppEnv.environmentName;

  /// Whether the app is currently pointing to Production
  static bool get isProduction => AppEnv.isProduction;

  /// Lấy Base URL theo `--dart-define` / `--dart-define-from-file` / `.env`
  static String get baseUrl => AppEnv.baseUrl;

  // --- 1. AUTH ENDPOINTS ---
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String googleLogin = '/auth/google-login';
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resetPassword = '/auth/reset-password';
  static const String forgotPassword = '/auth/forgot-password';
  static const String getProfile = '/auth/profile';
  static const String updateProfile = '/auth/profile';
  static const String uploadAvatar = '/auth/avatar';
  static const String deleteAccount = '/auth/account';
  static const String aiQuota = '/auth/quota';
  static const String upgradePro = '/auth/upgrade-pro';
  static const String completeSurvey = '/auth/survey';

  // --- 2. RECIPE ENDPOINTS ---
  static const String recipes = '/recipes';
  static const String initCreateRecipe = '/recipes/init-create';
  static const String uploadRecipeVideo = '/recipes/upload-video';
  static const String toggleBookmark = '/recipes/toggle-save';
  static String recipeDetail(String id) => '/recipes/$id';
  static String userRecipes(String userId) => '/recipes?authorId=$userId';

  // --- 3. SCAN & PANTRY ENDPOINTS ---
  static const String scanBarcode = '/scan/barcode';
  static const String scanImage = '/scan/image';
  static const String scanUploadFood = '/scan/upload-food';
  static const String scanUploadMultipleFoods = '/scan/upload-multiple-foods';
  static const String suggestGuest = '/scan/suggest-guest';

  static const String pantry = '/pantry';
  static String pantryItem(String id) => '/pantry/$id';
  static const String suggestChef = '/pantry/suggest-chef';
  static const String pantryHistory = '/pantry/history';
  static const String deletePantryHistory = '/pantry/history/delete';

  // --- 4. UTILS ENDPOINTS ---
  static const String searchImage = '/utils/search-image';
}

