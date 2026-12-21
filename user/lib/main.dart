import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/config/app_env.dart';
import 'core/constants/app_colors.dart';
import 'core/localization/language_provider.dart';
import 'core/services/storage_service.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/recipe/presentation/providers/recipe_provider.dart';
import 'features/scan/presentation/providers/pantry_provider.dart';
import 'l10n/app_localizations.dart';

// Import các màn hình hiện tại
import 'features/auth/presentation/screens/login_screen.dart'; 
import 'features/home/presentation/screens/homepage_screen.dart';
import 'features/home/presentation/screens/introduce_screen.dart'; 
import 'features/survey/presentation/screens/collect_information_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Khởi tạo cấu hình môi trường từ 1 file .env duy nhất (có thể ghi đè bằng --dart-define=APP_ENV=...)
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    if (kDebugMode) {
      debugPrint('⚠️ [AppEnv] Optional .env load skipped: $e');
    }
  }
  if (kDebugMode) {
    debugPrint('🌐 [AppEnv] Active env: ${AppEnv.environmentName.toUpperCase()} | Base URL: ${AppEnv.baseUrl}');
  }

  // 2. Khởi tạo StorageService tập trung
  final storage = await StorageService.init();

  // --- LẤY CÁC TRẠNG THÁI KHỞI ĐỘNG ---
  final bool hasSeenIntro = storage.hasSeenIntro;
  final String? userId = storage.userId;
  final bool isSurveyDone = storage.isSurveyDone;

  // --- XÁC ĐỊNH MÀN HÌNH ĐẦU TIÊN ---
  Widget initialScreen;
  
  if (!hasSeenIntro) {
    initialScreen = const OnboardingScreen(); 
  } else if (userId == null) {
    initialScreen = const LoginScreen(); 
  } else if (!isSurveyDone) {
    initialScreen = OnboardingFlowScreen(userId: userId); 
  } else {
    initialScreen = const HomePage();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RecipeProvider()),
        ChangeNotifierProvider(create: (_) => PantryProvider()),
      ],
      child: MyApp(initialScreen: initialScreen),
    ),
  );
}

class MyApp extends StatelessWidget {
  final Widget initialScreen;
  const MyApp({super.key, required this.initialScreen});

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cooking Recipes',
      locale: languageProvider.currentLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.secondary,
          onSecondary: Colors.white,
          tertiary: AppColors.accent,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: AppColors.error,
        ),
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.nunitoSansTextTheme().apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0.5,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: initialScreen, 
    );
  }
}
