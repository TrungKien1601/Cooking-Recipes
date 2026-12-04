import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cooking Recipes'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settings;

  /// No description provided for @account.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get account;

  /// No description provided for @profile.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get profile;

  /// No description provided for @profileSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa thông tin hồ sơ và sở thích'**
  String get profileSubtitle;

  /// No description provided for @editProfile.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa thông tin'**
  String get editProfile;

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ'**
  String get selectLanguage;

  /// No description provided for @vietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get vietnamese;

  /// No description provided for @english.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Anh'**
  String get english;

  /// No description provided for @logout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tài khoản'**
  String get logout;

  /// No description provided for @logoutSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất khỏi tài khoản của bạn'**
  String get logoutSubtitle;

  /// No description provided for @logoutConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn đăng xuất không?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get delete;

  /// No description provided for @search.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get search;

  /// No description provided for @searchRecipes.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm công thức...'**
  String get searchRecipes;

  /// No description provided for @appInformation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin ứng dụng'**
  String get appInformation;

  /// No description provided for @addRecipe.
  ///
  /// In vi, this message translates to:
  /// **'Thêm công thức'**
  String get addRecipe;

  /// No description provided for @savedRecipes.
  ///
  /// In vi, this message translates to:
  /// **'Bộ sưu tập'**
  String get savedRecipes;

  /// No description provided for @privacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách và điều khoản'**
  String get privacyPolicy;

  /// No description provided for @aboutUs.
  ///
  /// In vi, this message translates to:
  /// **'Về chúng tôi'**
  String get aboutUs;

  /// No description provided for @contactUs.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ'**
  String get contactUs;

  /// No description provided for @accountAndSecurity.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản và bảo mật'**
  String get accountAndSecurity;

  /// No description provided for @login.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get login;

  /// No description provided for @signup.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get signup;

  /// No description provided for @email.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get forgotPassword;

  /// No description provided for @home.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get home;

  /// No description provided for @pantry.
  ///
  /// In vi, this message translates to:
  /// **'Tủ lạnh'**
  String get pantry;

  /// No description provided for @scan.
  ///
  /// In vi, this message translates to:
  /// **'Quét nguyên liệu'**
  String get scan;

  /// No description provided for @recipes.
  ///
  /// In vi, this message translates to:
  /// **'Công thức'**
  String get recipes;

  /// No description provided for @favorites.
  ///
  /// In vi, this message translates to:
  /// **'Yêu thích'**
  String get favorites;

  /// No description provided for @cookingTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian nấu'**
  String get cookingTime;

  /// No description provided for @servings.
  ///
  /// In vi, this message translates to:
  /// **'Khẩu phần'**
  String get servings;

  /// No description provided for @ingredients.
  ///
  /// In vi, this message translates to:
  /// **'Nguyên liệu'**
  String get ingredients;

  /// No description provided for @instructions.
  ///
  /// In vi, this message translates to:
  /// **'Các bước thực hiện'**
  String get instructions;

  /// No description provided for @nutrition.
  ///
  /// In vi, this message translates to:
  /// **'Dinh dưỡng'**
  String get nutrition;

  /// No description provided for @calories.
  ///
  /// In vi, this message translates to:
  /// **'Calo'**
  String get calories;

  /// No description provided for @minutes.
  ///
  /// In vi, this message translates to:
  /// **'{count} phút'**
  String minutes(int count);

  /// No description provided for @onboardingTitle1.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá ẩm thực Việt Nam khắp các vùng miền'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In vi, this message translates to:
  /// **'Tìm, lưu những công thức ngon dành cho riêng bạn. Chia sẻ món ăn yêu thích với cộng đồng CookBook.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý những món ăn phù hợp với bạn'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In vi, this message translates to:
  /// **'Hãy đổi khẩu vị mỗi ngày với các đề xuất món ăn được cá nhân hóa dựa trên sở thích và thói quen của bạn.'**
  String get onboardingDesc2;

  /// No description provided for @next.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get next;

  /// No description provided for @deleteAccount.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa vĩnh viễn tài khoản và toàn bộ dữ liệu'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In vi, this message translates to:
  /// **'Hành động này không thể hoàn tác. Toàn bộ công thức, tủ lạnh và hồ sơ của bạn sẽ bị xóa vĩnh viễn.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu của bạn (hoặc gõ DELETE nếu dùng tài khoản Google) để xác nhận:'**
  String get deleteAccountPrompt;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn đã được xóa.'**
  String get deleteAccountSuccess;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
