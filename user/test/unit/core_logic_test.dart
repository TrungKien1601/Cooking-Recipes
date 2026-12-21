import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cooking_recipes_books/core/config/app_env.dart';
import 'package:cooking_recipes_books/core/errors/exceptions.dart';
import 'package:cooking_recipes_books/core/localization/l10n_helper.dart';
import 'package:cooking_recipes_books/core/network/api_response.dart';
import 'package:cooking_recipes_books/core/utils/media_url_helper.dart';
import 'package:cooking_recipes_books/features/auth/data/models/user_model.dart';
import 'package:cooking_recipes_books/features/recipe/presentation/widgets/ingredient_input_row.dart';

void main() {
  setUpAll(() {
    dotenv.loadFromString(envString: 'BASE_URL=https://demo.cookingrecipes.vn/api');
  });

  group('ApiResponse root JSON preservation', () {
    test('retains root token, userId, isSurveyDone alongside data map', () {
      final res = ApiResponse<dynamic>.fromJson({
        'success': true,
        'message': 'Đăng nhập thành công!',
        'token': 'jwt-abc-123',
        'userId': 'user-001',
        'isSurveyDone': true,
        'data': {'_id': 'user-001', 'username': 'Kien'},
      }, statusCode: 200);

      expect(res.success, isTrue);
      expect(res.rawJson, isNotNull);
      expect(res.rawJson!['token'], 'jwt-abc-123');
      expect(res.rawJson!['userId'], 'user-001');
      expect(res.rawJson!['isSurveyDone'], isTrue);
      expect((res.data as Map)['username'], 'Kien');
    });

    test('retains rawJson meta when data is a List', () {
      final res = ApiResponse<dynamic>.fromJson({
        'success': true,
        'message': '',
        'data': [
          {'_id': 'r1', 'name': 'Phở bò'},
        ],
        'meta': {'total': 11, 'pages': 2},
      }, statusCode: 200);

      expect(res.data, isA<List>());
      expect(res.rawJson!['meta']['total'], 11);
    });
  });

  group('ServerException quota detection', () {
    test('detects HTTP 402 and AI_QUOTA_EXCEEDED code', () {
      const exByStatus = ServerException(message: 'Out of quota', statusCode: 402);
      const exByCode = ServerException(
        message: 'Limit reached',
        statusCode: 429,
        code: 'AI_QUOTA_EXCEEDED',
      );
      const normalErr = ServerException(message: 'Server error', statusCode: 500);

      expect(exByStatus.isQuotaExceeded, isTrue);
      expect(exByCode.isQuotaExceeded, isTrue);
      expect(normalErr.isQuotaExceeded, isFalse);
    });
  });

  group('UserModel & UserProfileModel serialization', () {
    test('parses root aiQuota and applies quota updates cleanly', () {
      final user = UserModel.fromJson({
        'token': 'jwt-1',
        'userId': 'u-99',
        'isSurveyDone': false,
        'data': {
          '_id': 'u-99',
          'username': 'Chef',
          'email': 'chef@example.com',
          'aiQuota': {
            'plan': 'free',
            'dailyLimit': 5,
            'usedToday': 2,
            'remaining': 3,
          },
          'profile': {
            'goal': 'Giảm cân',
            'preferredCuisines': ['Nhật Bản', 'Hàn Quốc'],
          },
        },
      });

      expect(user.isPro, isFalse);
      expect(user.aiUsageCount, 2);
      expect(user.effectiveRemaining, 3);
      expect(user.profile?.preferredCuisines, ['Nhật Bản', 'Hàn Quốc']);

      final upgraded = user.applyQuotaMap({
        'plan': 'pro',
        'usedToday': 0,
        'dailyLimit': null,
        'remaining': null,
      });
      expect(upgraded.isPro, isTrue);
      expect(upgraded.aiDailyLimit, isNull);
    });
  });

  group('MediaUrlHelper image & search helpers', () {
    test('resolves empty, relative, placehold.co SVG-default, and HTTP URLs', () {
      expect(MediaUrlHelper.resolve(null), '');
      expect(MediaUrlHelper.resolve(''), '');
      expect(MediaUrlHelper.resolve('/uploads/default.png'), '');
      expect(
        MediaUrlHelper.resolve('/uploads/recipes/pho.jpg'),
        'https://demo.cookingrecipes.vn/uploads/recipes/pho.jpg',
      );
      expect(
        MediaUrlHelper.resolve('https://placehold.co/800x600/568C4C/FFFFFF?text=Pho'),
        'https://placehold.co/800x600/568C4C/FFFFFF.png?text=Pho',
      );
      expect(
        MediaUrlHelper.resolve('https://www.themealdb.com/images/media/meals/123.jpg'),
        'https://www.themealdb.com/images/media/meals/123.jpg',
      );
    });

    test('normalizes Vietnamese accents for search bar filtering', () {
      expect(
        MediaUrlHelper.normalizeSearchText('Thịt bò xào Đậu hũ!'),
        'thit bo xao dau hu',
      );
    });
  });

  group('AppL10n locale lookup outside BuildContext', () {
    test('returns distinct Vietnamese and English strings across non-UI keys', () {
      final vi = AppL10n.forCode('vi');
      final en = AppL10n.forCode('en');

      expect(vi.localeName, 'vi');
      expect(en.localeName, 'en');
      expect(vi.errTimeout, contains('Timeout'));
      expect(en.errTimeout, contains('timed out'));
      expect(vi.storageFreezer, 'Ngăn đông');
      expect(en.storageFreezer, 'Freezer');
      expect(vi.difficultyHard, 'Khó');
      expect(en.difficultyHard, 'Hard');
      expect(vi.statusApproved, 'Đã duyệt');
      expect(en.statusApproved, 'Approved');
      expect(vi.errAiBusy, 'AI đang bận, thử lại sau nhé');
      expect(en.errAiBusy, 'AI is busy, please try again later');
    });
  });

  group('AppEnv multi-environment resolution', () {
    test('normalizes dev, staging, and prod environment names', () {
      expect(
        AppEnv.resolveEnvironment(compileTimeEnv: 'production'),
        AppEnvironment.prod,
      );
      expect(
        AppEnv.resolveEnvironment(compileTimeEnv: 'test'),
        AppEnvironment.staging,
      );
      expect(
        AppEnv.resolveEnvironment(envMap: {'APP_ENV': 'staging'}),
        AppEnvironment.staging,
      );
      expect(AppEnv.resolveEnvironment(), AppEnvironment.dev);
    });

    test('prioritizes compile-time BASE_URL and ENV overrides over .env defaults', () {
      final dotenvMap = {
        'APP_ENV': 'dev',
        'BASE_URL': 'http://10.0.2.2:3000/api/',
        'BASE_URL_DEV': 'http://10.0.2.2:3000/api',
        'BASE_URL_STAGING': 'http://10.0.2.2:3001/api',
        'BASE_URL_PROD': 'https://api.cookingrecipes.app/api/',
      };

      expect(
        AppEnv.resolveBaseUrl(
          compileTimeBaseUrl: 'https://override.example.com/api/',
          envMap: dotenvMap,
          isAndroid: true,
        ),
        'https://override.example.com/api',
      );
      expect(
        AppEnv.resolveBaseUrl(
          compileTimeEnv: 'prod',
          envMap: dotenvMap,
          isAndroid: true,
        ),
        'https://api.cookingrecipes.app/api',
      );
      expect(
        AppEnv.resolveBaseUrl(
          compileTimeEnv: 'staging',
          envMap: dotenvMap,
          isAndroid: true,
        ),
        'http://10.0.2.2:3001/api',
      );
      expect(
        AppEnv.resolveBaseUrl(envMap: dotenvMap, isAndroid: true),
        'http://10.0.2.2:3000/api',
      );
    });

    test('falls back cleanly to platform localhost when env map is empty', () {
      expect(
        AppEnv.resolveBaseUrl(envMap: const {}, isAndroid: true),
        'http://10.0.2.2:3000/api',
      );
      expect(
        AppEnv.resolveBaseUrl(envMap: const {}, isAndroid: false),
        'http://localhost:3000/api',
      );
    });
  });

  group('IngredientController serialization & listeners', () {
    test('normalizes legacy units, parses decimal commas, and notifies listeners', () {
      final ctrl = IngredientController.fromMap({
        'name': 'Ức gà',
        'quantity': '1,5',
        'weight': '250',
        'unit': 'gram',
      });
      expect(ctrl.isVerified, isTrue);
      expect(ctrl.unit, 'g');
      expect(ctrl.toRecipePayload(includeWeight: true), {
        'name': 'Ức gà',
        'quantity': 1.5,
        'weight': 250.0,
        'unit': 'g',
      });
      expect(ctrl.toRecipePayload(includeWeight: false), {
        'name': 'Ức gà',
        'quantity': 1.5,
        'unit': 'g',
      });

      int calls = 0;
      ctrl.addChangeListener(() => calls++);
      ctrl.weight.text = '300';
      expect(calls, 1);

      ctrl.dispose();
    });
  });
}
