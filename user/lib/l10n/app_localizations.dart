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
  /// **'Tìm, lưu những công thức ngon dành cho riêng bạn. Chia sẻ món ăn yêu thích với cộng đồng CookingRecipes.'**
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

  /// No description provided for @proPlanTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gói Thành Viên & AI'**
  String get proPlanTitle;

  /// No description provided for @proBadge.
  ///
  /// In vi, this message translates to:
  /// **'PRO • Không giới hạn AI'**
  String get proBadge;

  /// No description provided for @freeQuotaStatus.
  ///
  /// In vi, this message translates to:
  /// **'Free • Đã dùng {used}/{limit} lượt AI hôm nay'**
  String freeQuotaStatus(int used, int limit);

  /// No description provided for @paywallHeadline.
  ///
  /// In vi, this message translates to:
  /// **'Nâng cấp Chef Pro'**
  String get paywallHeadline;

  /// No description provided for @paywallSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở khóa trợ lý AI không giới hạn mỗi ngày cho căn bếp thông minh của bạn.'**
  String get paywallSubtitle;

  /// No description provided for @paywallQuotaReachedBanner.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã dùng hết lượt AI miễn phí hôm nay. Nâng cấp Pro hoặc quay lại vào ngày mai!'**
  String get paywallQuotaReachedBanner;

  /// No description provided for @paywallUpgradeCta.
  ///
  /// In vi, this message translates to:
  /// **'Nâng cấp lên Pro ngay (Demo)'**
  String get paywallUpgradeCta;

  /// No description provided for @paywallAlreadyPro.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang sử dụng gói Chef Pro'**
  String get paywallAlreadyPro;

  /// No description provided for @paywallUpgradeSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Chúc mừng! Tài khoản của bạn đã được nâng cấp lên Pro.'**
  String get paywallUpgradeSuccess;

  /// No description provided for @paywallFeatureUnlimitedAi.
  ///
  /// In vi, this message translates to:
  /// **'Quét nguyên liệu, mã vạch & gợi ý món AI không giới hạn'**
  String get paywallFeatureUnlimitedAi;

  /// No description provided for @paywallFeatureNutrition.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích dinh dưỡng chuyên sâu cho mọi công thức'**
  String get paywallFeatureNutrition;

  /// No description provided for @paywallFeatureMealPlan.
  ///
  /// In vi, this message translates to:
  /// **'Lập thực đơn cá nhân hóa bằng AI bất cứ lúc nào'**
  String get paywallFeatureMealPlan;

  /// No description provided for @paywallFeaturePriority.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ ưu tiên & trải nghiệm không giới hạn tốc độ'**
  String get paywallFeaturePriority;

  /// No description provided for @paywallTodayUsage.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức AI hôm nay'**
  String get paywallTodayUsage;

  /// No description provided for @paywallUnlimitedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Không giới hạn'**
  String get paywallUnlimitedLabel;

  /// No description provided for @paywallLoginRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đăng nhập để nâng cấp tài khoản.'**
  String get paywallLoginRequired;

  /// No description provided for @all.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get all;

  /// No description provided for @back.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// No description provided for @nextStepLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp theo'**
  String get nextStepLabel;

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @done.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get done;

  /// No description provided for @reset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại'**
  String get reset;

  /// No description provided for @refresh.
  ///
  /// In vi, this message translates to:
  /// **'Làm mới'**
  String get refresh;

  /// No description provided for @apply.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng'**
  String get apply;

  /// No description provided for @ok.
  ///
  /// In vi, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @orSeparator.
  ///
  /// In vi, this message translates to:
  /// **'- HOẶC -'**
  String get orSeparator;

  /// No description provided for @loading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải...'**
  String get loading;

  /// No description provided for @noData.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu'**
  String get noData;

  /// No description provided for @notUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật'**
  String get notUpdated;

  /// No description provided for @untitledDish.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt tên'**
  String get untitledDish;

  /// No description provided for @unnamedDish.
  ///
  /// In vi, this message translates to:
  /// **'Món ăn không tên'**
  String get unnamedDish;

  /// No description provided for @tastyDish.
  ///
  /// In vi, this message translates to:
  /// **'Món ngon'**
  String get tastyDish;

  /// No description provided for @tastyDishDesc.
  ///
  /// In vi, this message translates to:
  /// **'Món ngon dinh dưỡng.'**
  String get tastyDishDesc;

  /// No description provided for @everydayDelicious.
  ///
  /// In vi, this message translates to:
  /// **'Món ngon mỗi ngày'**
  String get everydayDelicious;

  /// No description provided for @defaultRecipeDesc.
  ///
  /// In vi, this message translates to:
  /// **'Món ăn thơm ngon, bổ dưỡng và dễ làm tại nhà.'**
  String get defaultRecipeDesc;

  /// No description provided for @editAction.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get editAction;

  /// No description provided for @viewAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get viewAll;

  /// No description provided for @plusTab.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get plusTab;

  /// No description provided for @myRecipesTab.
  ///
  /// In vi, this message translates to:
  /// **'Của tôi'**
  String get myRecipesTab;

  /// No description provided for @genericError.
  ///
  /// In vi, this message translates to:
  /// **'Có lỗi xảy ra'**
  String get genericError;

  /// No description provided for @unexpectedError.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi xảy ra'**
  String get unexpectedError;

  /// No description provided for @connectionError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối'**
  String get connectionError;

  /// No description provided for @errorPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi: {error}'**
  String errorPrefix(String error);

  /// No description provided for @connectionErrorDetail.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối: {error}'**
  String connectionErrorDetail(String error);

  /// No description provided for @servingsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} người'**
  String servingsCount(int count);

  /// No description provided for @shortMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{count}p'**
  String shortMinutes(int count);

  /// No description provided for @dishLabelFallback.
  ///
  /// In vi, this message translates to:
  /// **'Món ăn'**
  String get dishLabelFallback;

  /// No description provided for @errSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn'**
  String get errSessionExpired;

  /// No description provided for @errNoConnection.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng hoặc server không phản hồi'**
  String get errNoConnection;

  /// No description provided for @errCache.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi truy xuất bộ nhớ cục bộ'**
  String get errCache;

  /// No description provided for @errNetworkCheck.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng. Vui lòng kiểm tra lại.'**
  String get errNetworkCheck;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản hoặc mật khẩu không chính xác.'**
  String get errInvalidCredentials;

  /// No description provided for @errStorageFailure.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi lưu trữ dữ liệu.'**
  String get errStorageFailure;

  /// No description provided for @errServerGeneric.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi xảy ra trên máy chủ'**
  String get errServerGeneric;

  /// No description provided for @errTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối máy chủ quá hạn (Timeout). Vui lòng thử lại.'**
  String get errTimeout;

  /// No description provided for @errCannotConnect.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối đến máy chủ. Kiểm tra kết nối mạng của bạn.'**
  String get errCannotConnect;

  /// No description provided for @errRequestCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đã bị hủy.'**
  String get errRequestCancelled;

  /// No description provided for @errNetworkUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi mạng không xác định'**
  String get errNetworkUnknown;

  /// No description provided for @errInvalidData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu không hợp lệ'**
  String get errInvalidData;

  /// No description provided for @errInvalidRecipeData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu công thức không hợp lệ'**
  String get errInvalidRecipeData;

  /// No description provided for @errAiBusy.
  ///
  /// In vi, this message translates to:
  /// **'AI đang bận, thử lại sau nhé'**
  String get errAiBusy;

  /// No description provided for @errAiOverloaded.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối thất bại hoặc AI quá tải'**
  String get errAiOverloaded;

  /// No description provided for @errUpload.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi upload: {error}'**
  String errUpload(String error);

  /// No description provided for @errUploadMulti.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi upload nhiều ảnh: {error}'**
  String errUploadMulti(String error);

  /// No description provided for @errNetworkWithDetail.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi mạng: {error}'**
  String errNetworkWithDetail(String error);

  /// No description provided for @errServerOffline.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi mạng hoặc server offline: {error}'**
  String errServerOffline(String error);

  /// No description provided for @errCannotConnectServer.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối Server: {error}'**
  String errCannotConnectServer(String error);

  /// No description provided for @errGoogleSignInCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Hủy đăng nhập'**
  String get errGoogleSignInCancelled;

  /// No description provided for @errGoogleIdToken.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được Google ID Token'**
  String get errGoogleIdToken;

  /// No description provided for @errDeleteSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa thành công'**
  String get errDeleteSuccess;

  /// No description provided for @welcomeBack.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng trở lại!'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để khám phá hàng ngàn công thức ngon'**
  String get loginSubtitle;

  /// No description provided for @passwordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu của bạn'**
  String get passwordHint;

  /// No description provided for @noAccountQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có tài khoản? '**
  String get noAccountQuestion;

  /// No description provided for @registerNow.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký ngay'**
  String get registerNow;

  /// No description provided for @fillEmailPasswordError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập đầy đủ email và mật khẩu'**
  String get fillEmailPasswordError;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng email không hợp lệ'**
  String get invalidEmailFormat;

  /// No description provided for @invalidLoginData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đăng nhập không hợp lệ. Vui lòng thử lại.'**
  String get invalidLoginData;

  /// No description provided for @loginFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập thất bại. Vui lòng thử lại'**
  String get loginFailed;

  /// No description provided for @createNewAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản mới'**
  String get createNewAccount;

  /// No description provided for @signupSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tham gia cùng chúng tôi để tìm & lưu công thức ngon!'**
  String get signupSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get fullNameLabel;

  /// No description provided for @fullNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ và tên'**
  String get fullNameRequired;

  /// No description provided for @fullNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Nguyễn Văn A'**
  String get fullNameHint;

  /// No description provided for @emailRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email'**
  String get emailRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email không hợp lệ'**
  String get invalidEmail;

  /// No description provided for @phoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get phoneLabel;

  /// No description provided for @phoneRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập số điện thoại'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại không hợp lệ'**
  String get phoneInvalid;

  /// No description provided for @passwordMin6Error.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu tối thiểu 6 ký tự'**
  String get passwordMin6Error;

  /// No description provided for @passwordMin6Hint.
  ///
  /// In vi, this message translates to:
  /// **'Tối thiểu 6 ký tự'**
  String get passwordMin6Hint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordMismatchError.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu không khớp'**
  String get passwordMismatchError;

  /// No description provided for @reenterPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu ở trên'**
  String get reenterPasswordHint;

  /// No description provided for @registerAccountBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký tài khoản'**
  String get registerAccountBtn;

  /// No description provided for @alreadyHaveAccountQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã có tài khoản? '**
  String get alreadyHaveAccountQuestion;

  /// No description provided for @loginNow.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập ngay'**
  String get loginNow;

  /// No description provided for @otpSentEmail.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP đã được gửi! Vui lòng kiểm tra email.'**
  String get otpSentEmail;

  /// No description provided for @emailExistsOrError.
  ///
  /// In vi, this message translates to:
  /// **'Email này đã tồn tại hoặc có lỗi từ hệ thống.'**
  String get emailExistsOrError;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi sẽ gửi cho bạn một email có mã để đặt lại mật khẩu.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @emailAddressLabel.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ email...'**
  String get emailAddressLabel;

  /// No description provided for @enterEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email của bạn...'**
  String get enterEmailHint;

  /// No description provided for @sendCodeBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã'**
  String get sendCodeBtn;

  /// No description provided for @sendOtpFailed.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thất bại. Email không tồn tại hoặc lỗi server.'**
  String get sendOtpFailed;

  /// No description provided for @otpVerifyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực OTP'**
  String get otpVerifyTitle;

  /// No description provided for @registerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng Ký'**
  String get registerTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác thực đã gửi đến:'**
  String get otpSentTo;

  /// No description provided for @otpRequired6Digits.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập đủ 6 số OTP'**
  String get otpRequired6Digits;

  /// No description provided for @registerSuccessLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký thành công! Vui lòng đăng nhập.'**
  String get registerSuccessLogin;

  /// No description provided for @otpInvalidOrServerError.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP không đúng hoặc lỗi Server!'**
  String get otpInvalidOrServerError;

  /// No description provided for @resendOtpSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lại mã...'**
  String get resendOtpSending;

  /// No description provided for @resendOtpSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi mã mới qua Email!'**
  String get resendOtpSuccess;

  /// No description provided for @resendOtpFailed.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại thất bại. Vui lòng thử lại sau.'**
  String get resendOtpFailed;

  /// No description provided for @verifyAndRegisterBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận & Đăng ký'**
  String get verifyAndRegisterBtn;

  /// No description provided for @noCodeReceived.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không nhận được mã? '**
  String get noCodeReceived;

  /// No description provided for @resendNow.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại ngay'**
  String get resendNow;

  /// No description provided for @resendAfter.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại sau {timer}'**
  String resendAfter(String timer);

  /// No description provided for @resetPasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt Lại Mật Khẩu'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập mật khẩu mới cho tài khoản:'**
  String get resetPasswordSubtitle;

  /// No description provided for @newPasswordLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get newPasswordLabel;

  /// No description provided for @confirmAndLoginBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác Nhận & Đăng Nhập'**
  String get confirmAndLoginBtn;

  /// No description provided for @fillAllFieldsError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập đầy đủ thông tin'**
  String get fillAllFieldsError;

  /// No description provided for @confirmPasswordMismatchError.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu xác nhận không khớp'**
  String get confirmPasswordMismatchError;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu thành công! Đang vào trang chủ...'**
  String get resetPasswordSuccess;

  /// No description provided for @resetPasswordError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi hệ thống hoặc OTP hết hạn.'**
  String get resetPasswordError;

  /// No description provided for @personalProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ cá nhân'**
  String get personalProfileTitle;

  /// No description provided for @bodyStatsSection.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số cơ thể & Vóc dáng'**
  String get bodyStatsSection;

  /// No description provided for @contactInfoSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin liên hệ'**
  String get contactInfoSection;

  /// No description provided for @aiNutritionNotesSection.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú dinh dưỡng & AI'**
  String get aiNutritionNotesSection;

  /// No description provided for @savingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu...'**
  String get savingLabel;

  /// No description provided for @saveProfileChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi hồ sơ'**
  String get saveProfileChanges;

  /// No description provided for @chooseFromGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh từ thư viện'**
  String get chooseFromGallery;

  /// No description provided for @takePhotoCamera.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh mới bằng camera'**
  String get takePhotoCamera;

  /// No description provided for @avatarUpdateSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật ảnh đại diện thành công!'**
  String get avatarUpdateSuccess;

  /// No description provided for @avatarUpdateError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi cập nhật ảnh vào hồ sơ.'**
  String get avatarUpdateError;

  /// No description provided for @avatarUploadError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi upload ảnh lên server.'**
  String get avatarUploadError;

  /// No description provided for @profileUpdateSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật hồ sơ thành công!'**
  String get profileUpdateSuccess;

  /// No description provided for @profileUpdateError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi cập nhật hồ sơ từ máy chủ.'**
  String get profileUpdateError;

  /// No description provided for @ageYears.
  ///
  /// In vi, this message translates to:
  /// **'{age} tuổi'**
  String ageYears(String age);

  /// No description provided for @heightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao'**
  String get heightLabel;

  /// No description provided for @weightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khối lượng'**
  String get weightLabel;

  /// No description provided for @bmiLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số BMI'**
  String get bmiLabel;

  /// No description provided for @bmiInsufficientData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ số liệu'**
  String get bmiInsufficientData;

  /// No description provided for @bmiUnderweight.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu cân'**
  String get bmiUnderweight;

  /// No description provided for @bmiNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get bmiNormal;

  /// No description provided for @bmiBalanced.
  ///
  /// In vi, this message translates to:
  /// **'Cân đối'**
  String get bmiBalanced;

  /// No description provided for @bmiOverweight.
  ///
  /// In vi, this message translates to:
  /// **'Thừa cân'**
  String get bmiOverweight;

  /// No description provided for @bmiObese1.
  ///
  /// In vi, this message translates to:
  /// **'Béo phì loại 1'**
  String get bmiObese1;

  /// No description provided for @bmiObese2.
  ///
  /// In vi, this message translates to:
  /// **'Béo phì loại 2'**
  String get bmiObese2;

  /// No description provided for @bmiNeedWeightLoss.
  ///
  /// In vi, this message translates to:
  /// **'Cần giảm cân'**
  String get bmiNeedWeightLoss;

  /// No description provided for @healthFitnessGoalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu sức khỏe & Vóc dáng'**
  String get healthFitnessGoalLabel;

  /// No description provided for @loginEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email đăng nhập'**
  String get loginEmailLabel;

  /// No description provided for @healthConditionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng sức khỏe'**
  String get healthConditionLabel;

  /// No description provided for @allergiesAvoidLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng / Thực phẩm kiêng'**
  String get allergiesAvoidLabel;

  /// No description provided for @aiPersonalizedAdviceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lời khuyên cá nhân hóa từ AI'**
  String get aiPersonalizedAdviceLabel;

  /// No description provided for @deleteAccountConfirmRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập xác nhận'**
  String get deleteAccountConfirmRequired;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xóa tài khoản'**
  String get deleteAccountFailed;

  /// No description provided for @surveyEnterKitchen.
  ///
  /// In vi, this message translates to:
  /// **'Vào Bếp'**
  String get surveyEnterKitchen;

  /// No description provided for @surveyWelcomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chào Mừng tới CookingRecipes!'**
  String get surveyWelcomeTitle;

  /// No description provided for @surveyWelcomeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trước khi bắt đầu, hãy cá nhân hóa trải nghiệm của bạn.'**
  String get surveyWelcomeSubtitle;

  /// No description provided for @surveyGenderQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính của bạn?'**
  String get surveyGenderQuestion;

  /// No description provided for @surveyGenderSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều này giúp tính toán nhu cầu dinh dưỡng.'**
  String get surveyGenderSubtitle;

  /// No description provided for @genderLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get genderOther;

  /// No description provided for @chooseAnOption.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một tùy chọn'**
  String get chooseAnOption;

  /// No description provided for @surveyAgeQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Bạn bao nhiêu tuổi?'**
  String get surveyAgeQuestion;

  /// No description provided for @surveyAgeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tuổi tác giúp tùy chỉnh kế hoạch ăn uống.'**
  String get surveyAgeSubtitle;

  /// No description provided for @ageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tuổi'**
  String get ageLabel;

  /// No description provided for @ageHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: 25'**
  String get ageHint;

  /// No description provided for @ageRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tuổi'**
  String get ageRequired;

  /// No description provided for @surveyBodyStatsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số cơ thể'**
  String get surveyBodyStatsTitle;

  /// No description provided for @surveyBodyStatsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập chiều cao và cân nặng để tính BMI.'**
  String get surveyBodyStatsSubtitle;

  /// No description provided for @estimatedBmi.
  ///
  /// In vi, this message translates to:
  /// **'BMI Tạm tính'**
  String get estimatedBmi;

  /// No description provided for @surveyTargetWeightTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng mục tiêu?'**
  String get surveyTargetWeightTitle;

  /// No description provided for @surveyTargetWeightSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều này giúp chúng tôi đề xuất thực đơn phù hợp.'**
  String get surveyTargetWeightSubtitle;

  /// No description provided for @surveyHealthHabitsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe & Thói quen'**
  String get surveyHealthHabitsTitle;

  /// No description provided for @surveyHealthHabitsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn những mục phù hợp (nếu có).'**
  String get surveyHealthHabitsSubtitle;

  /// No description provided for @allergiesHabitsGroup.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng / Kiêng kị'**
  String get allergiesHabitsGroup;

  /// No description provided for @habitsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thói quen ăn uống'**
  String get habitsLabel;

  /// No description provided for @favoriteCuisinesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ẩm thực / Món các nước yêu thích'**
  String get favoriteCuisinesLabel;

  /// No description provided for @dietLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ ăn (Diet)'**
  String get dietLabel;

  /// No description provided for @dietQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Bạn theo chế độ nào?'**
  String get dietQuestion;

  /// No description provided for @vegetarianDetailsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết chay (Quan trọng)'**
  String get vegetarianDetailsLabel;

  /// No description provided for @vegetarianDetailsHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Kiêng hành tỏi...'**
  String get vegetarianDetailsHint;

  /// No description provided for @otherRestrictionsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng / gia vị kiêng khác (tùy chọn)'**
  String get otherRestrictionsLabel;

  /// No description provided for @otherRestrictionsHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Mắm tôm, nước mắm, hành ngò, ớt, nội tạng...'**
  String get otherRestrictionsHint;

  /// No description provided for @surveyCuisineAndDietTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thói quen & Khẩu vị'**
  String get surveyCuisineAndDietTitle;

  /// No description provided for @surveyCuisineAndDietSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Giúp AI ưu tiên món đúng vùng miền Việt Nam và chế độ ăn của bạn.'**
  String get surveyCuisineAndDietSubtitle;

  /// No description provided for @surveyGoalQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu dinh dưỡng?'**
  String get surveyGoalQuestion;

  /// No description provided for @surveyGoalSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hãy cho biết mục tiêu chính của bạn.'**
  String get surveyGoalSubtitle;

  /// No description provided for @noGoalData.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu mục tiêu'**
  String get noGoalData;

  /// No description provided for @goalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu'**
  String get goalLabel;

  /// No description provided for @chooseMainGoal.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mục tiêu chính'**
  String get chooseMainGoal;

  /// No description provided for @surveyAnalyzingAi.
  ///
  /// In vi, this message translates to:
  /// **'AI đang tính toán thực đơn...'**
  String get surveyAnalyzingAi;

  /// No description provided for @noAnalysisData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu phân tích'**
  String get noAnalysisData;

  /// No description provided for @aiNutritionAnalysisTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích Dinh dưỡng AI'**
  String get aiNutritionAnalysisTitle;

  /// No description provided for @analysisSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả phân tích dựa trên hồ sơ của bạn.'**
  String get analysisSubtitle;

  /// No description provided for @waterLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nước'**
  String get waterLabel;

  /// No description provided for @perDaySuffix.
  ///
  /// In vi, this message translates to:
  /// **'/ngày'**
  String get perDaySuffix;

  /// No description provided for @kcalPerDay.
  ///
  /// In vi, this message translates to:
  /// **'kcal/ngày'**
  String get kcalPerDay;

  /// No description provided for @macrosRatioTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ lệ dinh dưỡng (Macros)'**
  String get macrosRatioTitle;

  /// No description provided for @sampleMacrosNote.
  ///
  /// In vi, this message translates to:
  /// **'(Dữ liệu mẫu do AI chưa cung cấp chi tiết macros)'**
  String get sampleMacrosNote;

  /// No description provided for @expertAdviceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lời khuyên từ chuyên gia'**
  String get expertAdviceTitle;

  /// No description provided for @shouldDoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nên làm:'**
  String get shouldDoLabel;

  /// No description provided for @shouldAvoidLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nên tránh:'**
  String get shouldAvoidLabel;

  /// No description provided for @surveyDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất!'**
  String get surveyDoneTitle;

  /// No description provided for @surveyDoneSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã được lưu. Hãy bắt đầu nấu ăn!'**
  String get surveyDoneSubtitle;

  /// No description provided for @foundRecipesForYou.
  ///
  /// In vi, this message translates to:
  /// **'Đã tìm thấy {count} món ăn cho bạn!'**
  String foundRecipesForYou(int count);

  /// No description provided for @pleaseFillAllRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng điền đầy đủ thông tin'**
  String get pleaseFillAllRequired;

  /// No description provided for @serverConnectionRetry.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối Server. Vui lòng thử lại!'**
  String get serverConnectionRetry;

  /// No description provided for @personalizedMenuBanner.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn được cá nhân hóa cho bạn'**
  String get personalizedMenuBanner;

  /// No description provided for @helloGreeting.
  ///
  /// In vi, this message translates to:
  /// **'Xin chào,'**
  String get helloGreeting;

  /// No description provided for @aiMenuTodayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn hôm nay (AI)'**
  String get aiMenuTodayTitle;

  /// No description provided for @suggestionTag.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý'**
  String get suggestionTag;

  /// No description provided for @suggestionForMeal.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý cho {meal}'**
  String suggestionForMeal(String meal);

  /// No description provided for @homeSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm món ăn (Việt, Hàn, Nhật, Ý...)...'**
  String get homeSearchHint;

  /// No description provided for @shoppingBagMenu.
  ///
  /// In vi, this message translates to:
  /// **'Giỏ đi chợ'**
  String get shoppingBagMenu;

  /// No description provided for @dishNotFoundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy món ăn'**
  String get dishNotFoundTitle;

  /// No description provided for @dishNotFoundDesc.
  ///
  /// In vi, this message translates to:
  /// **'Không có công thức nào phù hợp với \"{query}\". Hãy thử tìm món khác nhé!'**
  String dishNotFoundDesc(String query);

  /// No description provided for @clearSearch.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tìm kiếm'**
  String get clearSearch;

  /// No description provided for @noRecipesYetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có công thức nào'**
  String get noRecipesYetTitle;

  /// No description provided for @noFilteredRecipesDesc.
  ///
  /// In vi, this message translates to:
  /// **'Không có công thức nào phù hợp với bộ lọc đã chọn.'**
  String get noFilteredRecipesDesc;

  /// No description provided for @noSharedRecipesDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có công thức nấu ăn nào được chia sẻ.'**
  String get noSharedRecipesDesc;

  /// No description provided for @resetFilterBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại bộ lọc'**
  String get resetFilterBtn;

  /// No description provided for @reloadListBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại danh sách'**
  String get reloadListBtn;

  /// No description provided for @communitySharedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cộng đồng chia sẻ'**
  String get communitySharedTitle;

  /// No description provided for @savedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu!'**
  String get savedToast;

  /// No description provided for @unsavedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ lưu'**
  String get unsavedToast;

  /// No description provided for @searchFilterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc tìm kiếm'**
  String get searchFilterTitle;

  /// No description provided for @difficultyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Độ khó'**
  String get difficultyLabel;

  /// No description provided for @mealTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ ăn'**
  String get mealTimeLabel;

  /// No description provided for @dietFilterLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ ăn kiêng'**
  String get dietFilterLabel;

  /// No description provided for @cuisineRegionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ẩm thực / Vùng miền'**
  String get cuisineRegionLabel;

  /// No description provided for @cookingMethodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cách chế biến'**
  String get cookingMethodLabel;

  /// No description provided for @updatingText.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật...'**
  String get updatingText;

  /// No description provided for @viewResultsCount.
  ///
  /// In vi, this message translates to:
  /// **'Xem ({count}) kết quả'**
  String viewResultsCount(int count);

  /// No description provided for @notificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In vi, this message translates to:
  /// **'Đã đọc tất cả'**
  String get markAllRead;

  /// No description provided for @allNotificationsMarkedRead.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu tất cả là đã đọc'**
  String get allNotificationsMarkedRead;

  /// No description provided for @unreadTab.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get unreadTab;

  /// No description provided for @noNotificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào'**
  String get noNotificationsTitle;

  /// No description provided for @noUnreadNotificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông báo mới'**
  String get noUnreadNotificationsTitle;

  /// No description provided for @noNotificationsDesc.
  ///
  /// In vi, this message translates to:
  /// **'Mọi tin tức mới về công thức nấu ăn và mẹo đứng bếp sẽ xuất hiện tại đây.'**
  String get noNotificationsDesc;

  /// No description provided for @noUnreadNotificationsDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xem hết toàn bộ thông báo rồi!'**
  String get noUnreadNotificationsDesc;

  /// No description provided for @newNotificationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo mới'**
  String get newNotificationTitle;

  /// No description provided for @justNow.
  ///
  /// In vi, this message translates to:
  /// **'Vừa xong'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In vi, this message translates to:
  /// **'{count} phút trước'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In vi, this message translates to:
  /// **'{count} giờ trước'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày trước'**
  String daysAgo(int count);

  /// No description provided for @recipeDetailNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy thông tin chi tiết bài viết.'**
  String get recipeDetailNotFound;

  /// No description provided for @aboutSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý nấu ăn thông minh cho mọi gian bếp'**
  String get aboutSubtitle;

  /// No description provided for @ourStoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Câu chuyện của chúng tôi'**
  String get ourStoryTitle;

  /// No description provided for @ourStoryP1.
  ///
  /// In vi, this message translates to:
  /// **'Ra đời vào năm 2025, Cooking Recipes được xây dựng với mục tiêu giúp việc nấu ăn mỗi ngày trở nên dễ dàng, khoa học và tràn đầy cảm hứng từ nguyên liệu sẵn có trong tủ lạnh.'**
  String get ourStoryP1;

  /// No description provided for @ourStoryP2.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi kết hợp công nghệ nhận diện nguyên liệu AI, phân tích dinh dưỡng chuẩn xác và kho công thức đa dạng từ ẩm thực Việt đến quốc tế.'**
  String get ourStoryP2;

  /// No description provided for @ourValuesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị cốt lõi'**
  String get ourValuesTitle;

  /// No description provided for @valueInnovationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mới sáng tạo'**
  String get valueInnovationTitle;

  /// No description provided for @valueInnovationDesc.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng AI để gợi ý món ăn cá nhân hóa và giảm lãng phí thực phẩm.'**
  String get valueInnovationDesc;

  /// No description provided for @valueCustomerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người dùng là trọng tâm'**
  String get valueCustomerTitle;

  /// No description provided for @valueCustomerDesc.
  ///
  /// In vi, this message translates to:
  /// **'Mọi tính năng đều hướng đến sự tiện lợi và sức khỏe bữa cơm gia đình.'**
  String get valueCustomerDesc;

  /// No description provided for @valueCollabTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cộng đồng sẻ chia'**
  String get valueCollabTitle;

  /// No description provided for @valueCollabDesc.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối những người yêu bếp cùng lưu giữ và lan tỏa công thức ngon.'**
  String get valueCollabDesc;

  /// No description provided for @contactHeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hãy Liên Hệ Với Chúng Tôi'**
  String get contactHeadline;

  /// No description provided for @contactIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi rất vui được lắng nghe ý kiến và phản hồi từ bạn. Hãy gửi cho chúng tôi bất kỳ câu hỏi hoặc đề xuất nào về ứng dụng Cooking Recipes. Đội ngũ hỗ trợ sẽ phản hồi bạn sớm nhất có thể.'**
  String get contactIntro;

  /// No description provided for @contactFormTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hãy gửi cho chúng tôi lời nhắn'**
  String get contactFormTitle;

  /// No description provided for @yourNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên của bạn'**
  String get yourNameLabel;

  /// No description provided for @yourNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên của bạn'**
  String get yourNameHint;

  /// No description provided for @yourNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên của bạn'**
  String get yourNameRequired;

  /// No description provided for @yourEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email của bạn'**
  String get yourEmailLabel;

  /// No description provided for @yourEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email của bạn'**
  String get yourEmailHint;

  /// No description provided for @yourEmailRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email của bạn'**
  String get yourEmailRequired;

  /// No description provided for @yourEmailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập địa chỉ email hợp lệ'**
  String get yourEmailInvalid;

  /// No description provided for @yourMessageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get yourMessageLabel;

  /// No description provided for @yourMessageHint.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập tin nhắn của bạn ở đây...'**
  String get yourMessageHint;

  /// No description provided for @yourMessageRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tin nhắn của bạn'**
  String get yourMessageRequired;

  /// No description provided for @sendMessageBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi tin nhắn'**
  String get sendMessageBtn;

  /// No description provided for @messageSentSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi tin nhắn thành công!'**
  String get messageSentSuccess;

  /// No description provided for @privacyLastUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật lần cuối: 15 tháng 12, 2024'**
  String get privacyLastUpdated;

  /// No description provided for @privacyS1Title.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chúng tôi thu thập'**
  String get privacyS1Title;

  /// No description provided for @privacyS1Body.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi thu thập thông tin bạn cung cấp trực tiếp như khi tạo tài khoản, cập nhật hồ sơ sức khỏe, lưu nguyên liệu tủ lạnh hoặc liên hệ với chúng tôi.'**
  String get privacyS1Body;

  /// No description provided for @privacyS2Title.
  ///
  /// In vi, this message translates to:
  /// **'Cách chúng tôi sử dụng thông tin'**
  String get privacyS2Title;

  /// No description provided for @privacyS2Body.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi sử dụng thông tin để vận hành, cải thiện trải nghiệm gợi ý món ăn AI, phân tích dinh dưỡng và hỗ trợ tài khoản của bạn.'**
  String get privacyS2Body;

  /// No description provided for @privacyS3Title.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ thông tin'**
  String get privacyS3Title;

  /// No description provided for @privacyS3Body.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi không bán, trao đổi hay chuyển giao thông tin cá nhân định danh của bạn cho bên thứ ba khi chưa có sự đồng ý.'**
  String get privacyS3Body;

  /// No description provided for @privacyS4Title.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật dữ liệu'**
  String get privacyS4Title;

  /// No description provided for @privacyS4Body.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi áp dụng các biện pháp kỹ thuật và mã hóa phù hợp để bảo vệ dữ liệu cá nhân khỏi truy cập trái phép hoặc mất mát.'**
  String get privacyS4Body;

  /// No description provided for @privacyS5Title.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của bạn'**
  String get privacyS5Title;

  /// No description provided for @privacyS5Body.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có quyền xem, chỉnh sửa hoặc xóa vĩnh viễn tài khoản và dữ liệu cá nhân của mình bất kỳ lúc nào ngay trong phần Cài đặt.'**
  String get privacyS5Body;

  /// No description provided for @privacyS6Title.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ cục bộ & Phiên đăng nhập'**
  String get privacyS6Title;

  /// No description provided for @privacyS6Body.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng sử dụng bộ nhớ cục bộ an toàn để duy trì phiên đăng nhập, tùy chọn ngôn ngữ và danh sách đi chợ.'**
  String get privacyS6Body;

  /// No description provided for @privacyS7Title.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư trẻ em'**
  String get privacyS7Title;

  /// No description provided for @privacyS7Body.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ không hướng tới người dùng dưới 13 tuổi và chúng tôi không cố ý thu thập thông tin cá nhân từ trẻ em dưới độ tuổi này.'**
  String get privacyS7Body;

  /// No description provided for @privacyS8Title.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chính sách'**
  String get privacyS8Title;

  /// No description provided for @privacyS8Body.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi có thể cập nhật chính sách bảo mật theo thời gian và sẽ thông báo trực tiếp tại trang này kèm ngày cập nhật mới nhất.'**
  String get privacyS8Body;

  /// No description provided for @privacyContactIntro.
  ///
  /// In vi, this message translates to:
  /// **'Nếu bạn có bất kỳ câu hỏi nào về Chính sách Bảo mật này, vui lòng liên hệ:'**
  String get privacyContactIntro;

  /// No description provided for @difficultyEasy.
  ///
  /// In vi, this message translates to:
  /// **'Dễ'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In vi, this message translates to:
  /// **'Khó'**
  String get difficultyHard;

  /// No description provided for @statusApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt'**
  String get statusApproved;

  /// No description provided for @statusPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt'**
  String get statusPending;

  /// No description provided for @statusRejected.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get statusRejected;

  /// No description provided for @timeUnder15.
  ///
  /// In vi, this message translates to:
  /// **'Dưới 15 phút'**
  String get timeUnder15;

  /// No description provided for @time15to30.
  ///
  /// In vi, this message translates to:
  /// **'15-30 phút'**
  String get time15to30;

  /// No description provided for @time30to60.
  ///
  /// In vi, this message translates to:
  /// **'30-60 phút'**
  String get time30to60;

  /// No description provided for @timeOver60.
  ///
  /// In vi, this message translates to:
  /// **'Trên 1 giờ'**
  String get timeOver60;

  /// No description provided for @createRecipeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo Công Thức'**
  String get createRecipeTitle;

  /// No description provided for @editRecipeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa công thức'**
  String get editRecipeTitle;

  /// No description provided for @dishNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên món ăn'**
  String get dishNameLabel;

  /// No description provided for @dishNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Phở bò tái'**
  String get dishNameHint;

  /// No description provided for @enterDishNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên món'**
  String get enterDishNameHint;

  /// No description provided for @shortDescLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả ngắn'**
  String get shortDescLabel;

  /// No description provided for @shortDescHint.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu đôi nét về món ăn này...'**
  String get shortDescHint;

  /// No description provided for @timeFieldLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get timeFieldLabel;

  /// No description provided for @tagsCategoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân loại (Tags)'**
  String get tagsCategoryTitle;

  /// No description provided for @addRowBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thêm dòng'**
  String get addRowBtn;

  /// No description provided for @stepsMethodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cách làm (Các bước)'**
  String get stepsMethodLabel;

  /// No description provided for @stepsHint.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi bước 1 dòng.\nVD:\nB1: Rửa rau\nB2: Luộc thịt...'**
  String get stepsHint;

  /// No description provided for @stepsEditLabel.
  ///
  /// In vi, this message translates to:
  /// **'Các bước làm'**
  String get stepsEditLabel;

  /// No description provided for @stepsEditHint.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi bước 1 dòng...'**
  String get stepsEditHint;

  /// No description provided for @tutorialVideoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Video hướng dẫn'**
  String get tutorialVideoLabel;

  /// No description provided for @tapSelectCoverImage.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để chọn ảnh bìa'**
  String get tapSelectCoverImage;

  /// No description provided for @videoSelectedFromDevice.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn video từ máy'**
  String get videoSelectedFromDevice;

  /// No description provided for @newVideoSelected.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn video mới'**
  String get newVideoSelected;

  /// No description provided for @uploadVideoFromGallery.
  ///
  /// In vi, this message translates to:
  /// **'Tải video lên từ thư viện'**
  String get uploadVideoFromGallery;

  /// No description provided for @changeVideoFromDevice.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi video (Tải lên từ máy)'**
  String get changeVideoFromDevice;

  /// No description provided for @tapSelectVideoReplaceYoutube.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để chọn (sẽ xoá link Youtube nếu có)'**
  String get tapSelectVideoReplaceYoutube;

  /// No description provided for @tapSelectVideoKeepOld.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để chọn (Giữ nguyên nếu không chọn)'**
  String get tapSelectVideoKeepOld;

  /// No description provided for @youtubeTiktokLinkLabel.
  ///
  /// In vi, this message translates to:
  /// **'Link YouTube/TikTok'**
  String get youtubeTiktokLinkLabel;

  /// No description provided for @ingredientNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nguyên liệu này!'**
  String get ingredientNotFound;

  /// No description provided for @ingredientNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên nguyên liệu'**
  String get ingredientNameLabel;

  /// No description provided for @ingredientShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get ingredientShortLabel;

  /// No description provided for @ingredientHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Thịt gà'**
  String get ingredientHint;

  /// No description provided for @qtyShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'SL'**
  String get qtyShortLabel;

  /// No description provided for @unitLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị'**
  String get unitLabel;

  /// No description provided for @mealSectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bữa ăn'**
  String get mealSectionLabel;

  /// No description provided for @dietSectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ ăn'**
  String get dietSectionLabel;

  /// No description provided for @requiredFieldMsg.
  ///
  /// In vi, this message translates to:
  /// **'Nhập thông tin'**
  String get requiredFieldMsg;

  /// No description provided for @enterFieldMsg.
  ///
  /// In vi, this message translates to:
  /// **'Nhập {label}'**
  String enterFieldMsg(String label);

  /// No description provided for @publishRecipeBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng công thức'**
  String get publishRecipeBtn;

  /// No description provided for @saveChangesBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get saveChangesBtn;

  /// No description provided for @loadTagsError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách thẻ: {error}'**
  String loadTagsError(String error);

  /// No description provided for @selectValidIngredientError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn nguyên liệu hợp lệ từ danh sách gợi ý!'**
  String get selectValidIngredientError;

  /// No description provided for @addAtLeastOneIngredientError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập ít nhất 1 nguyên liệu'**
  String get addAtLeastOneIngredientError;

  /// No description provided for @enterIngredientsToAnalyze.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập nguyên liệu để phân tích'**
  String get enterIngredientsToAnalyze;

  /// No description provided for @nutritionAnalyzedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã phân tích xong!'**
  String get nutritionAnalyzedSuccess;

  /// No description provided for @nutritionUpdatedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật dinh dưỡng mới!'**
  String get nutritionUpdatedSuccess;

  /// No description provided for @analyzeFailedError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi phân tích: {error}'**
  String analyzeFailedError(String error);

  /// No description provided for @aiConnectionError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối AI: {error}'**
  String aiConnectionError(String error);

  /// No description provided for @checkInputsError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra lại các ô nhập liệu'**
  String get checkInputsError;

  /// No description provided for @selectDishImageError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ảnh món ăn'**
  String get selectDishImageError;

  /// No description provided for @analyzeNutritionBeforePostError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhấn \'Phân tích Dinh dưỡng\' trước khi đăng!'**
  String get analyzeNutritionBeforePostError;

  /// No description provided for @uploadingRecipeText.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải công thức lên...'**
  String get uploadingRecipeText;

  /// No description provided for @uploadingVideoText.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải video lên...'**
  String get uploadingVideoText;

  /// No description provided for @uploadVideoFailedError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải video lên server'**
  String get uploadVideoFailedError;

  /// No description provided for @createRecipeSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Tạo công thức thành công!'**
  String get createRecipeSuccess;

  /// No description provided for @updateRecipeSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thành công!'**
  String get updateRecipeSuccess;

  /// No description provided for @reanalyzeNutritionBtn.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích lại dinh dưỡng (AI)'**
  String get reanalyzeNutritionBtn;

  /// No description provided for @nutritionAnalyzedBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đã phân tích (Nhấn để làm lại)'**
  String get nutritionAnalyzedBtn;

  /// No description provided for @analyzeNutritionBtn.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích Dinh dưỡng (AI)'**
  String get analyzeNutritionBtn;

  /// No description provided for @analysisResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả phân tích'**
  String get analysisResultTitle;

  /// No description provided for @dividedByServings.
  ///
  /// In vi, this message translates to:
  /// **'Đang chia cho {count} người'**
  String dividedByServings(int count);

  /// No description provided for @totalPotLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng (Nồi)'**
  String get totalPotLabel;

  /// No description provided for @oneServingLabel.
  ///
  /// In vi, this message translates to:
  /// **'1 Người'**
  String get oneServingLabel;

  /// No description provided for @otherNutritionDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết khác (Đường, Muối...)'**
  String get otherNutritionDetails;

  /// No description provided for @sugarLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường'**
  String get sugarLabel;

  /// No description provided for @sodiumLabel.
  ///
  /// In vi, this message translates to:
  /// **'Muối'**
  String get sodiumLabel;

  /// No description provided for @sugarFullLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường (Sugar)'**
  String get sugarFullLabel;

  /// No description provided for @sodiumFullLabel.
  ///
  /// In vi, this message translates to:
  /// **'Muối (Sodium)'**
  String get sodiumFullLabel;

  /// No description provided for @myRecipesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Công thức của tôi'**
  String get myRecipesTitle;

  /// No description provided for @noMyRecipesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có công thức nào'**
  String get noMyRecipesTitle;

  /// No description provided for @noMyRecipesDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chia sẻ công thức nấu ăn tâm đắc của bạn với cộng đồng nhé!'**
  String get noMyRecipesDesc;

  /// No description provided for @createRecipeNowBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo công thức ngay'**
  String get createRecipeNowBtn;

  /// No description provided for @recipeUpdatedMsg.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật bài viết'**
  String get recipeUpdatedMsg;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận xóa'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteRecipeMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn xóa công thức này không?'**
  String get confirmDeleteRecipeMsg;

  /// No description provided for @collectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bộ Sưu Tập'**
  String get collectionTitle;

  /// No description provided for @searchSavedHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm công thức đã lưu...'**
  String get searchSavedHint;

  /// No description provided for @noSavedRecipesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu món nào'**
  String get noSavedRecipesTitle;

  /// No description provided for @noSavedRecipesDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hãy lưu lại các công thức bạn thích nhé!'**
  String get noSavedRecipesDesc;

  /// No description provided for @savedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get savedBadge;

  /// No description provided for @removedFromSavedMsg.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa khỏi danh sách đã lưu'**
  String get removedFromSavedMsg;

  /// No description provided for @recipeNotSyncedError.
  ///
  /// In vi, this message translates to:
  /// **'Món này chưa được đồng bộ ID. Vui lòng thử lại sau.'**
  String get recipeNotSyncedError;

  /// No description provided for @savedToCollectionMsg.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu vào bộ sưu tập'**
  String get savedToCollectionMsg;

  /// No description provided for @actionErrorMsg.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi thao tác'**
  String get actionErrorMsg;

  /// No description provided for @startCookingNowBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu nấu ngay'**
  String get startCookingNowBtn;

  /// No description provided for @editFeatureUpdatingMsg.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng sửa đang cập nhật'**
  String get editFeatureUpdatingMsg;

  /// No description provided for @deleteRecipeQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xóa công thức?'**
  String get deleteRecipeQuestion;

  /// No description provided for @cannotUndoWarning.
  ///
  /// In vi, this message translates to:
  /// **'Hành động này không thể hoàn tác.'**
  String get cannotUndoWarning;

  /// No description provided for @introSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu'**
  String get introSectionTitle;

  /// No description provided for @difficultyValueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Độ khó: {value}'**
  String difficultyValueLabel(String value);

  /// No description provided for @classificationInfoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin phân loại'**
  String get classificationInfoTitle;

  /// No description provided for @chefTipsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mẹo đầu bếp: {tips}'**
  String chefTipsLabel(String tips);

  /// No description provided for @videoGuideTitle.
  ///
  /// In vi, this message translates to:
  /// **'Video Hướng Dẫn'**
  String get videoGuideTitle;

  /// No description provided for @addToShoppingListTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào giỏ đi chợ'**
  String get addToShoppingListTooltip;

  /// No description provided for @addedToShoppingListMsg.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm {count} nguyên liệu vào Giỏ đi chợ!'**
  String addedToShoppingListMsg(int count);

  /// No description provided for @alreadyInShoppingListMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các nguyên liệu đã có sẵn trong Giỏ đi chợ!'**
  String get alreadyInShoppingListMsg;

  /// No description provided for @viewCartAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem giỏ'**
  String get viewCartAction;

  /// No description provided for @deselectAll.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chọn tất cả'**
  String get deselectAll;

  /// No description provided for @selectAll.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tất cả'**
  String get selectAll;

  /// No description provided for @directionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cách Làm'**
  String get directionsTitle;

  /// No description provided for @stepTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bước {step}: {time}'**
  String stepTimeLabel(int step, String time);

  /// No description provided for @setTimerLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hẹn giờ: {time}'**
  String setTimerLabel(String time);

  /// No description provided for @stepDefaultNoDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bước không có mô tả'**
  String get stepDefaultNoDesc;

  /// No description provided for @instructionsUpdating.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn đang cập nhật...'**
  String get instructionsUpdating;

  /// No description provided for @ingredientsUpdating.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật nguyên liệu...'**
  String get ingredientsUpdating;

  /// No description provided for @cookingModeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ Nấu ăn'**
  String get cookingModeTitle;

  /// No description provided for @stepProgress.
  ///
  /// In vi, this message translates to:
  /// **'Bước {current} / {total}'**
  String stepProgress(int current, int total);

  /// No description provided for @viewIngredientsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Xem nguyên liệu'**
  String get viewIngredientsTooltip;

  /// No description provided for @neededIngredientsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nguyên liệu cần dùng'**
  String get neededIngredientsTitle;

  /// No description provided for @noIngredientsInfo.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin nguyên liệu'**
  String get noIngredientsInfo;

  /// No description provided for @noInstructionsInfo.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hướng dẫn thực hiện'**
  String get noInstructionsInfo;

  /// No description provided for @stepBadge.
  ///
  /// In vi, this message translates to:
  /// **'BƯỚC {step}'**
  String stepBadge(int step);

  /// No description provided for @timerForStep.
  ///
  /// In vi, this message translates to:
  /// **'Hẹn giờ cho bước này'**
  String get timerForStep;

  /// No description provided for @suggestedTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian đề xuất: {time}'**
  String suggestedTimeLabel(String time);

  /// No description provided for @prevStepBtn.
  ///
  /// In vi, this message translates to:
  /// **'Trước'**
  String get prevStepBtn;

  /// No description provided for @finishDishBtn.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành món ăn 🎉'**
  String get finishDishBtn;

  /// No description provided for @nextStepBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bước tiếp theo'**
  String get nextStepBtn;

  /// No description provided for @dishCompletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Món ăn đã hoàn thành!'**
  String get dishCompletedTitle;

  /// No description provided for @dishCompletedDesc.
  ///
  /// In vi, this message translates to:
  /// **'Chúc mừng bạn đã hoàn tất \"{title}\". Chúc bạn có một bữa ăn ngon miệng và ấm cúng!'**
  String dishCompletedDesc(String title);

  /// No description provided for @backToRecipeBtn.
  ///
  /// In vi, this message translates to:
  /// **'Trở về công thức'**
  String get backToRecipeBtn;

  /// No description provided for @kitchenTimerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bộ hẹn giờ đứng bếp'**
  String get kitchenTimerTitle;

  /// No description provided for @timerFinished.
  ///
  /// In vi, this message translates to:
  /// **'🔔 ĐÃ HẾT GIỜ!'**
  String get timerFinished;

  /// No description provided for @timerRunning.
  ///
  /// In vi, this message translates to:
  /// **'Đang đếm ngược...'**
  String get timerRunning;

  /// No description provided for @timerPaused.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng'**
  String get timerPaused;

  /// No description provided for @minusOneMin.
  ///
  /// In vi, this message translates to:
  /// **'-1 phút'**
  String get minusOneMin;

  /// No description provided for @plusOneMin.
  ///
  /// In vi, this message translates to:
  /// **'+1 phút'**
  String get plusOneMin;

  /// No description provided for @plusFiveMin.
  ///
  /// In vi, this message translates to:
  /// **'+5 phút'**
  String get plusFiveMin;

  /// No description provided for @shoppingListTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách Đi chợ'**
  String get shoppingListTitle;

  /// No description provided for @itemsToBuyCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} món cần mua'**
  String itemsToBuyCount(int count);

  /// No description provided for @clearBoughtItems.
  ///
  /// In vi, this message translates to:
  /// **'Xóa các món đã mua'**
  String get clearBoughtItems;

  /// No description provided for @clearAllCart.
  ///
  /// In vi, this message translates to:
  /// **'Xóa toàn bộ giỏ'**
  String get clearAllCart;

  /// No description provided for @ingredientInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên nguyên liệu...'**
  String get ingredientInputHint;

  /// No description provided for @qtyHintExample.
  ///
  /// In vi, this message translates to:
  /// **'SL (vd: 500g)'**
  String get qtyHintExample;

  /// No description provided for @emptyShoppingListTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giỏ đi chợ đang trống'**
  String get emptyShoppingListTitle;

  /// No description provided for @emptyShoppingListDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể thêm nguyên liệu còn thiếu từ bất kỳ công thức nấu ăn nào hoặc gõ nhanh ở ô phía trên.'**
  String get emptyShoppingListDesc;

  /// No description provided for @toBuySection.
  ///
  /// In vi, this message translates to:
  /// **'CẦN MUA ({count})'**
  String toBuySection(int count);

  /// No description provided for @boughtSection.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ MUA ({count})'**
  String boughtSection(int count);

  /// No description provided for @savingToPantry.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu vào tủ lạnh...'**
  String get savingToPantry;

  /// No description provided for @moveBoughtToPantryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển {count} món đã mua vào Tủ lạnh'**
  String moveBoughtToPantryBtn(int count);

  /// No description provided for @transferPantryDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển vào Tủ lạnh?'**
  String get transferPantryDialogTitle;

  /// No description provided for @transferPantryDialogMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống sẽ thêm {count} món đã mua vào Tủ lạnh với hạn sử dụng mặc định là 5 ngày tới.'**
  String transferPantryDialogMsg(int count);

  /// No description provided for @transferPantrySuccess.
  ///
  /// In vi, this message translates to:
  /// **'🎉 Đã chuyển {count} nguyên liệu vào Tủ lạnh thành công!'**
  String transferPantrySuccess(int count);

  /// No description provided for @fromDishLabel.
  ///
  /// In vi, this message translates to:
  /// **'Từ món: {name}'**
  String fromDishLabel(String name);

  /// No description provided for @myPantryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ lạnh của tôi'**
  String get myPantryTitle;

  /// No description provided for @shoppingListTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách đi chợ'**
  String get shoppingListTooltip;

  /// No description provided for @suggestDishesBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý món ăn'**
  String get suggestDishesBtn;

  /// No description provided for @thinkingText.
  ///
  /// In vi, this message translates to:
  /// **'Đang suy nghĩ...'**
  String get thinkingText;

  /// No description provided for @emptyPantryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ lạnh đang trống trơn!'**
  String get emptyPantryTitle;

  /// No description provided for @emptyPantryDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hãy quét mã vạch hoặc chụp ảnh các nguyên liệu bạn có để nhận gợi ý món ngon nhé.'**
  String get emptyPantryDesc;

  /// No description provided for @addIngredientBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thêm nguyên liệu'**
  String get addIngredientBtn;

  /// No description provided for @noExpiringItemsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có đồ sắp hết hạn'**
  String get noExpiringItemsTitle;

  /// No description provided for @emptyFreezerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngăn đông đang trống'**
  String get emptyFreezerTitle;

  /// No description provided for @emptyCoolerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngăn mát đang trống'**
  String get emptyCoolerTitle;

  /// No description provided for @noExpiringItemsDesc.
  ///
  /// In vi, this message translates to:
  /// **'Tuyệt vời! Thực phẩm của bạn đều đang còn hạn sử dụng an toàn.'**
  String get noExpiringItemsDesc;

  /// No description provided for @emptyCategoryDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có thực phẩm nào trong danh mục này.'**
  String get emptyCategoryDesc;

  /// No description provided for @addItemFab.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đồ'**
  String get addItemFab;

  /// No description provided for @addNewIngredientTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm nguyên liệu mới'**
  String get addNewIngredientTitle;

  /// No description provided for @scanBarcodeMenu.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã vạch'**
  String get scanBarcodeMenu;

  /// No description provided for @scanIngredientAiMenu.
  ///
  /// In vi, this message translates to:
  /// **'Quét nguyên liệu (AI)'**
  String get scanIngredientAiMenu;

  /// No description provided for @storageFreezer.
  ///
  /// In vi, this message translates to:
  /// **'Ngăn đông'**
  String get storageFreezer;

  /// No description provided for @storageFridge.
  ///
  /// In vi, this message translates to:
  /// **'Ngăn mát'**
  String get storageFridge;

  /// No description provided for @storagePantry.
  ///
  /// In vi, this message translates to:
  /// **'Tủ bếp'**
  String get storagePantry;

  /// No description provided for @expiringSoonTab.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết hạn'**
  String get expiringSoonTab;

  /// No description provided for @editInfoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa thông tin'**
  String get editInfoTitle;

  /// No description provided for @dishItemNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên món'**
  String get dishItemNameLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng'**
  String get quantityLabel;

  /// No description provided for @convertedWeightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trọng lượng quy đổi'**
  String get convertedWeightLabel;

  /// No description provided for @expiryDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn sử dụng'**
  String get expiryDateLabel;

  /// No description provided for @expiryDateColonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn sử dụng:'**
  String get expiryDateColonLabel;

  /// No description provided for @storageFreezerEmoji.
  ///
  /// In vi, this message translates to:
  /// **'❄️ Ngăn đông'**
  String get storageFreezerEmoji;

  /// No description provided for @storageFridgeEmoji.
  ///
  /// In vi, this message translates to:
  /// **'🌱 Ngăn mát'**
  String get storageFridgeEmoji;

  /// No description provided for @pantryEmptyToast.
  ///
  /// In vi, this message translates to:
  /// **'Tủ lạnh trống trơn!'**
  String get pantryEmptyToast;

  /// No description provided for @aiChefThinkingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đầu bếp AI đang suy nghĩ...'**
  String get aiChefThinkingTitle;

  /// No description provided for @aiChefThinkingDesc.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết hợp các nguyên liệu trong tủ lạnh của bạn...'**
  String get aiChefThinkingDesc;

  /// No description provided for @aiNoDishesError.
  ///
  /// In vi, this message translates to:
  /// **'AI chưa nghĩ ra món nào...'**
  String get aiNoDishesError;

  /// No description provided for @todaySuggestionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý cho bạn hôm nay'**
  String get todaySuggestionsTitle;

  /// No description provided for @suggestionHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử Gợi ý'**
  String get suggestionHistoryTitle;

  /// No description provided for @deletedItemsCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa {count} mục'**
  String deletedItemsCount(int count);

  /// No description provided for @deleteCountBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ({count})'**
  String deleteCountBtn(int count);

  /// No description provided for @selectToDeleteTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Chọn để xóa'**
  String get selectToDeleteTooltip;

  /// No description provided for @historyLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải lịch sử'**
  String get historyLoadError;

  /// No description provided for @noHistoryYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử nào'**
  String get noHistoryYet;

  /// No description provided for @dishesSuggestedCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} món được gợi ý'**
  String dishesSuggestedCount(int count);

  /// No description provided for @confirmDeleteQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận xóa?'**
  String get confirmDeleteQuestion;

  /// No description provided for @confirmDeleteItemMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn xóa \'{name}\'?'**
  String confirmDeleteItemMsg(String name);

  /// No description provided for @deleteItemErrorMsg.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi xóa món ăn: {error}'**
  String deleteItemErrorMsg(String error);

  /// No description provided for @dataLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải dữ liệu'**
  String get dataLoadError;

  /// No description provided for @updateSuccessMsg.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thành công!'**
  String get updateSuccessMsg;

  /// No description provided for @expiredStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã hết hạn'**
  String get expiredStatus;

  /// No description provided for @expiresTodayStatus.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn hôm nay'**
  String get expiresTodayStatus;

  /// No description provided for @daysLeftStatus.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày'**
  String daysLeftStatus(int days);

  /// No description provided for @expDateShortPrefix.
  ///
  /// In vi, this message translates to:
  /// **'HSD: {date}'**
  String expDateShortPrefix(String date);

  /// No description provided for @unnamedItem.
  ///
  /// In vi, this message translates to:
  /// **'Món không tên'**
  String get unnamedItem;

  /// No description provided for @barcodeScannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quét Mã Vạch'**
  String get barcodeScannerTitle;

  /// No description provided for @placeBarcodeInFrame.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mã vạch vào khung hình vuông'**
  String get placeBarcodeInFrame;

  /// No description provided for @galleryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện'**
  String get galleryLabel;

  /// No description provided for @barcodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã vạch'**
  String get barcodeLabel;

  /// No description provided for @scanAiLabel.
  ///
  /// In vi, this message translates to:
  /// **'Soi AI'**
  String get scanAiLabel;

  /// No description provided for @noBarcodeFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy mã vạch nào'**
  String get noBarcodeFound;

  /// No description provided for @cameraError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi Camera'**
  String get cameraError;

  /// No description provided for @aiFoodScannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Soi Thực Phẩm AI'**
  String get aiFoodScannerTitle;

  /// No description provided for @aiAnalyzingMsg.
  ///
  /// In vi, this message translates to:
  /// **'AI đang phân tích...'**
  String get aiAnalyzingMsg;

  /// No description provided for @takeNewPhotoBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chụp Ảnh Mới'**
  String get takeNewPhotoBtn;

  /// No description provided for @pickFromGalleryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chọn Từ Thư Viện'**
  String get pickFromGalleryBtn;

  /// No description provided for @imageAnalyzeError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi phân tích ảnh'**
  String get imageAnalyzeError;

  /// No description provided for @scanResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả Quét'**
  String get scanResultTitle;

  /// No description provided for @productNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy sản phẩm này'**
  String get productNotFound;

  /// No description provided for @notificationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notificationTitle;

  /// No description provided for @goBackBtn.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get goBackBtn;

  /// No description provided for @barcodeProductFallback.
  ///
  /// In vi, this message translates to:
  /// **'Sản phẩm mã vạch'**
  String get barcodeProductFallback;

  /// No description provided for @packagedGoodsCategory.
  ///
  /// In vi, this message translates to:
  /// **'Đồ đóng gói'**
  String get packagedGoodsCategory;

  /// No description provided for @otherCategory.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get otherCategory;

  /// No description provided for @addedToStorageMsg.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm {name} vào {storage}!'**
  String addedToStorageMsg(String name, String storage);

  /// No description provided for @nutritionPer100Title.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị dinh dưỡng (trên 100g/ml)'**
  String get nutritionPer100Title;

  /// No description provided for @descriptionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả'**
  String get descriptionTitle;

  /// No description provided for @noDescriptionText.
  ///
  /// In vi, this message translates to:
  /// **'Không có mô tả.'**
  String get noDescriptionText;

  /// No description provided for @storeAtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lưu tại'**
  String get storeAtLabel;

  /// No description provided for @selectDateHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get selectDateHint;

  /// No description provided for @addToPantryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào tủ lạnh'**
  String get addToPantryBtn;

  /// No description provided for @unitWeightExampleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị (củ/g)'**
  String get unitWeightExampleLabel;

  /// No description provided for @convertedWeightGramsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trọng lượng quy đổi (g)'**
  String get convertedWeightGramsLabel;

  /// No description provided for @savedPantryCountMsg.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu {saved}/{total} món vào tủ!'**
  String savedPantryCountMsg(int saved, int total);

  /// No description provided for @saveToPantryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu Vào Tủ Lạnh'**
  String get saveToPantryBtn;

  /// No description provided for @productNameFallback.
  ///
  /// In vi, this message translates to:
  /// **'Tên sản phẩm'**
  String get productNameFallback;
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
