import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cooking_recipes_books/core/constants/app_colors.dart';
import 'package:cooking_recipes_books/core/localization/language_provider.dart';
import 'package:cooking_recipes_books/core/localization/l10n_helper.dart';
import 'package:cooking_recipes_books/core/network/api_response.dart';
import 'package:cooking_recipes_books/core/services/storage_service.dart';
import 'package:cooking_recipes_books/core/widgets/app_network_image.dart';
import 'package:cooking_recipes_books/features/auth/data/models/user_model.dart';
import 'package:cooking_recipes_books/features/auth/domain/repositories/auth_repository.dart';
import 'package:cooking_recipes_books/features/auth/presentation/providers/auth_provider.dart';
import 'package:cooking_recipes_books/features/auth/presentation/screens/pro_paywall_screen.dart';
import 'package:cooking_recipes_books/features/home/presentation/screens/contactus_screen.dart';
import 'package:cooking_recipes_books/features/home/presentation/screens/privacyandpolicy_screen.dart';
import 'package:cooking_recipes_books/features/home/presentation/screens/settings_screen.dart';
import 'package:cooking_recipes_books/features/recipe/presentation/widgets/ingredient_input_row.dart';
import 'package:cooking_recipes_books/l10n/app_localizations.dart';

class _FakeAuthRepository implements AuthRepository {
  Map<String, dynamic> quotaPayload = {
    'plan': 'free',
    'usedToday': 5,
    'dailyLimit': 5,
    'remaining': 0,
  };

  @override
  Future<ApiResponse<UserModel>> getProfile({String? userId}) async {
    return ApiResponse<UserModel>(
      success: true,
      message: 'ok',
      data: UserModel.fromJson({
        '_id': 'u1',
        'username': 'Tester',
        'email': 'tester@example.com',
        'aiQuota': quotaPayload,
      }),
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> fetchAiQuota() async {
    return ApiResponse<Map<String, dynamic>>(
      success: true,
      message: 'ok',
      data: Map<String, dynamic>.from(quotaPayload),
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> upgradeToProDemo() async {
    quotaPayload = {
      'plan': 'pro',
      'usedToday': 0,
      'dailyLimit': null,
      'remaining': null,
    };
    return ApiResponse<Map<String, dynamic>>(
      success: true,
      message: 'Upgraded!',
      data: Map<String, dynamic>.from(quotaPayload),
    );
  }

  @override
  Future<ApiResponse<void>> deleteAccount({String? password, String? confirmText}) =>
      throw UnimplementedError();

  @override
  Future<ApiResponse<UserModel>> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<ApiResponse<UserModel>> loginWithGoogle({required String idToken}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async {}

  @override
  Future<ApiResponse<UserModel>> register({
    required String email,
    required String otp,
    required String password,
    required String username,
    required String phone,
  }) =>
      throw UnimplementedError();

  @override
  Future<ApiResponse<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) =>
      throw UnimplementedError();

  @override
  Future<ApiResponse<void>> sendOtp({required String email, required String type}) =>
      throw UnimplementedError();

  @override
  Future<ApiResponse<UserModel>> updateProfile(Map<String, dynamic> data) =>
      throw UnimplementedError();

  @override
  Future<ApiResponse<String>> uploadAvatar(File imageFile) =>
      throw UnimplementedError();
}

void main() {
  setUpAll(() async {
    dotenv.loadFromString(envString: 'BASE_URL=https://demo.cookingrecipes.vn/api');
    SharedPreferences.setMockInitialValues({'token': 'fake-jwt', 'userId': 'u1'});
    await StorageService.init();
  });

  group('AppNetworkImage & AppNetworkAvatar widgets', () {
    testWidgets('renders safe placeholder icon when image URL is empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppNetworkImage(imageUrl: '', width: 120, height: 120),
                AppNetworkAvatar(imageUrl: null, radius: 24),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.restaurant_menu_rounded), findsOneWidget);
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    });
  });

  group('ProPaywallScreen widget flow', () {
    testWidgets('displays Free quota banner and upgrades to Pro on button tap', (tester) async {
      final fakeRepo = _FakeAuthRepository();
      final storage = StorageService.instance;
      final authProvider = AuthProvider(repository: fakeRepo, storageService: storage);
      await authProvider.fetchProfile();

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: authProvider,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('vi'),
            home: ProPaywallScreen(triggeredByQuota: true),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('FREE PLAN'), findsOneWidget);
      expect(find.text('5 / 5'), findsOneWidget);

      final ctaButton = find.byType(ElevatedButton);
      await tester.ensureVisible(ctaButton);
      await tester.tap(ctaButton);
      await tester.pumpAndSettle();

      expect(authProvider.isPro, isTrue);
    });
  });

  group('Localization & DomainLocalizer switching (VI <-> EN)', () {
    testWidgets('DomainLocalizer translates canonical DB tags, difficulties, units and storages',
        (tester) async {
      late String diffEn;
      late String statusEn;
      late String storageEn;
      late String unitEn;
      late String genderEn;
      late String tagsEn;
      late String cookTimeEn;
      late String diffVi;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(
            builder: (ctx) {
              diffEn = DomainLocalizer.difficulty(ctx, 'Trung bình');
              statusEn = DomainLocalizer.recipeStatus(ctx, 'Chờ duyệt');
              storageEn = DomainLocalizer.storage(ctx, 'Ngăn đông');
              unitEn = DomainLocalizer.unit(ctx, 'gói');
              genderEn = DomainLocalizer.gender(ctx, 'Nữ');
              tagsEn = DomainLocalizer.commaSeparatedTags(
                  ctx, 'Miền Bắc, Hàn Quốc, Nướng / Áp chảo');
              cookTimeEn = DomainLocalizer.formatCookTime(ctx, 25);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(diffEn, 'Medium');
      expect(statusEn, 'Pending');
      expect(storageEn, 'Freezer');
      expect(unitEn, 'pack');
      expect(genderEn, 'Female');
      expect(tagsEn, 'Northern Vietnam, Korean, Grilled / Pan-seared');
      expect(cookTimeEn, '25 mins');

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Builder(
            builder: (ctx) {
              diffVi = DomainLocalizer.difficulty(ctx, 'Hard');
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(diffVi, 'Khó');
    });

    testWidgets('SettingsScreen toggles live from Vietnamese to English', (tester) async {
      await StorageService.instance.setLanguageCode('vi');
      final languageProvider = LanguageProvider();
      final authProvider = AuthProvider(
        repository: _FakeAuthRepository(),
        storageService: StorageService.instance,
      );
      await authProvider.fetchProfile();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LanguageProvider>.value(value: languageProvider),
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ],
          child: Consumer<LanguageProvider>(
            builder: (_, lang, __) => MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: lang.currentLocale,
              home: const SettingsScreen(isTab: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cài đặt'), findsOneWidget);
      expect(find.text('Ngôn ngữ'), findsOneWidget);

      await tester.tap(find.text('Ngôn ngữ'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tiếng Anh'));
      await tester.pumpAndSettle();

      expect(languageProvider.isVietnamese, isFalse);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Personal Information'), findsOneWidget);
    });

    testWidgets('ContactUsScreen and PrivacyPolicyScreen render full English & Vietnamese',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: ContactUsScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Get in Touch With Us'), findsOneWidget);
      expect(find.text('Send Message'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('vi'),
          home: PrivacyPolicyScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chính sách và điều khoản'), findsOneWidget);
      expect(find.text('Thông tin chúng tôi thu thập'), findsOneWidget);
    });
  });

  group('Shared IngredientInputRow widget', () {
    testWidgets('supports add mode with weight & verification icon and update mode with custom unit',
        (tester) async {
      final addCtrl = IngredientController(
        name: 'Ức gà',
        quantity: '2',
        weight: '200',
        unit: 'quả',
        isVerified: false,
      );
      bool deleted = false;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Form(
              child: IngredientInputRow(
                controller: addCtrl,
                canDelete: true,
                showWeightField: true,
                showVerificationError: true,
                onChanged: () {},
                onUnitChanged: (_) {},
                onDelete: () => deleted = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Add mode shows Weight field, localized 'pc' for 'quả', verification error icon, and delete icon
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('pc'), findsOneWidget);
      expect(find.text('Weight'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.remove_circle));
      expect(deleted, isTrue);
      addCtrl.dispose();

      // Update mode hides Weight field & error icon while preserving custom unit ('hộp' -> 'box')
      final updateCtrl = IngredientController.fromMap({
        'name': 'Sữa tươi',
        'quantity': '1',
        'unit': 'hộp',
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Form(
              child: IngredientInputRow(
                controller: updateCtrl,
                canDelete: false,
                showWeightField: false,
                showVerificationError: false,
                validateNameRequired: true,
                onChanged: () {},
                onUnitChanged: (_) {},
                onDelete: null,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(find.byIcon(Icons.remove_circle_outline), findsNothing);
      expect(find.text('Weight'), findsNothing);
      expect(find.text('box'), findsOneWidget);
      updateCtrl.dispose();
    });
  });

  group('AppColors Terracotta + Emerald + Cream palette', () {
    test('exposes exact selected design-system tokens', () {
      expect(AppColors.primary, const Color(0xFF9A3412));
      expect(AppColors.secondary, const Color(0xFFC2410C));
      expect(AppColors.accent, const Color(0xFF059669));
      expect(AppColors.background, const Color(0xFFFFFBEB));
      expect(AppColors.textPrimary, const Color(0xFF0F172A));
    });
  });
}
