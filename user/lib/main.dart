import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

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
  
  // 1. Khởi tạo cấu hình môi trường (.env)
  await dotenv.load(fileName: ".env");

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
        colorSchemeSeed: AppColors.primary,
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: initialScreen, 
    );
  }
}
