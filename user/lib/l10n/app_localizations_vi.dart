// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Cooking Recipes';

  @override
  String get settings => 'Cài đặt';

  @override
  String get account => 'Tài khoản';

  @override
  String get profile => 'Thông tin cá nhân';

  @override
  String get profileSubtitle => 'Chỉnh sửa thông tin hồ sơ và sở thích';

  @override
  String get editProfile => 'Chỉnh sửa thông tin';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get selectLanguage => 'Chọn ngôn ngữ';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get english => 'Tiếng Anh';

  @override
  String get logout => 'Đăng xuất tài khoản';

  @override
  String get logoutSubtitle => 'Đăng xuất khỏi tài khoản của bạn';

  @override
  String get logoutConfirm => 'Bạn có chắc chắn muốn đăng xuất không?';

  @override
  String get cancel => 'Hủy';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get save => 'Lưu';

  @override
  String get edit => 'Chỉnh sửa';

  @override
  String get delete => 'Xóa';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get searchRecipes => 'Tìm kiếm công thức...';

  @override
  String get appInformation => 'Thông tin ứng dụng';

  @override
  String get addRecipe => 'Thêm công thức';

  @override
  String get savedRecipes => 'Bộ sưu tập';

  @override
  String get privacyPolicy => 'Chính sách và điều khoản';

  @override
  String get aboutUs => 'Về chúng tôi';

  @override
  String get contactUs => 'Liên hệ';

  @override
  String get accountAndSecurity => 'Tài khoản và bảo mật';

  @override
  String get login => 'Đăng nhập';

  @override
  String get signup => 'Đăng ký';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mật khẩu';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get home => 'Trang chủ';

  @override
  String get pantry => 'Tủ lạnh';

  @override
  String get scan => 'Quét nguyên liệu';

  @override
  String get recipes => 'Công thức';

  @override
  String get favorites => 'Yêu thích';

  @override
  String get cookingTime => 'Thời gian nấu';

  @override
  String get servings => 'Khẩu phần';

  @override
  String get ingredients => 'Nguyên liệu';

  @override
  String get instructions => 'Các bước thực hiện';

  @override
  String get nutrition => 'Dinh dưỡng';

  @override
  String get calories => 'Calo';

  @override
  String minutes(int count) {
    return '$count phút';
  }

  @override
  String get onboardingTitle1 => 'Khám phá ẩm thực Việt Nam khắp các vùng miền';

  @override
  String get onboardingDesc1 =>
      'Tìm, lưu những công thức ngon dành cho riêng bạn. Chia sẻ món ăn yêu thích với cộng đồng CookingRecipes.';

  @override
  String get onboardingTitle2 => 'Gợi ý những món ăn phù hợp với bạn';

  @override
  String get onboardingDesc2 =>
      'Hãy đổi khẩu vị mỗi ngày với các đề xuất món ăn được cá nhân hóa dựa trên sở thích và thói quen của bạn.';

  @override
  String get next => 'Tiếp tục';

  @override
  String get deleteAccount => 'Xóa tài khoản';

  @override
  String get deleteAccountSubtitle =>
      'Xóa vĩnh viễn tài khoản và toàn bộ dữ liệu';

  @override
  String get deleteAccountWarning =>
      'Hành động này không thể hoàn tác. Toàn bộ công thức, tủ lạnh và hồ sơ của bạn sẽ bị xóa vĩnh viễn.';

  @override
  String get deleteAccountPrompt =>
      'Nhập mật khẩu của bạn (hoặc gõ DELETE nếu dùng tài khoản Google) để xác nhận:';

  @override
  String get deleteAccountSuccess => 'Tài khoản của bạn đã được xóa.';

  @override
  String get proPlanTitle => 'Gói Thành Viên & AI';

  @override
  String get proBadge => 'PRO • Không giới hạn AI';

  @override
  String freeQuotaStatus(int used, int limit) {
    return 'Free • Đã dùng $used/$limit lượt AI hôm nay';
  }

  @override
  String get paywallHeadline => 'Nâng cấp Chef Pro';

  @override
  String get paywallSubtitle =>
      'Mở khóa trợ lý AI không giới hạn mỗi ngày cho căn bếp thông minh của bạn.';

  @override
  String get paywallQuotaReachedBanner =>
      'Bạn đã dùng hết lượt AI miễn phí hôm nay. Nâng cấp Pro hoặc quay lại vào ngày mai!';

  @override
  String get paywallUpgradeCta => 'Nâng cấp lên Pro ngay (Demo)';

  @override
  String get paywallAlreadyPro => 'Bạn đang sử dụng gói Chef Pro';

  @override
  String get paywallUpgradeSuccess =>
      'Chúc mừng! Tài khoản của bạn đã được nâng cấp lên Pro.';

  @override
  String get paywallFeatureUnlimitedAi =>
      'Quét nguyên liệu, mã vạch & gợi ý món AI không giới hạn';

  @override
  String get paywallFeatureNutrition =>
      'Phân tích dinh dưỡng chuyên sâu cho mọi công thức';

  @override
  String get paywallFeatureMealPlan =>
      'Lập thực đơn cá nhân hóa bằng AI bất cứ lúc nào';

  @override
  String get paywallFeaturePriority =>
      'Hỗ trợ ưu tiên & trải nghiệm không giới hạn tốc độ';

  @override
  String get paywallTodayUsage => 'Hạn mức AI hôm nay';

  @override
  String get paywallUnlimitedLabel => 'Không giới hạn';

  @override
  String get paywallLoginRequired =>
      'Vui lòng đăng nhập để nâng cấp tài khoản.';

  @override
  String get all => 'Tất cả';

  @override
  String get back => 'Quay lại';

  @override
  String get nextStepLabel => 'Tiếp theo';

  @override
  String get close => 'Đóng';

  @override
  String get done => 'Xong';

  @override
  String get reset => 'Đặt lại';

  @override
  String get refresh => 'Làm mới';

  @override
  String get apply => 'Áp dụng';

  @override
  String get ok => 'OK';

  @override
  String get orSeparator => '- HOẶC -';

  @override
  String get loading => 'Đang tải...';

  @override
  String get noData => 'Không có dữ liệu';

  @override
  String get notUpdated => 'Chưa cập nhật';

  @override
  String get untitledDish => 'Chưa đặt tên';

  @override
  String get unnamedDish => 'Món ăn không tên';

  @override
  String get tastyDish => 'Món ngon';

  @override
  String get tastyDishDesc => 'Món ngon dinh dưỡng.';

  @override
  String get everydayDelicious => 'Món ngon mỗi ngày';

  @override
  String get defaultRecipeDesc =>
      'Món ăn thơm ngon, bổ dưỡng và dễ làm tại nhà.';

  @override
  String get editAction => 'Sửa';

  @override
  String get viewAll => 'Xem tất cả';

  @override
  String get plusTab => 'Thêm';

  @override
  String get myRecipesTab => 'Của tôi';

  @override
  String get genericError => 'Có lỗi xảy ra';

  @override
  String get unexpectedError => 'Đã có lỗi xảy ra';

  @override
  String get connectionError => 'Lỗi kết nối';

  @override
  String errorPrefix(String error) {
    return 'Lỗi: $error';
  }

  @override
  String connectionErrorDetail(String error) {
    return 'Lỗi kết nối: $error';
  }

  @override
  String servingsCount(int count) {
    return '$count người';
  }

  @override
  String shortMinutes(int count) {
    return '${count}p';
  }

  @override
  String get dishLabelFallback => 'Món ăn';

  @override
  String get errSessionExpired => 'Phiên đăng nhập đã hết hạn';

  @override
  String get errNoConnection =>
      'Không có kết nối mạng hoặc server không phản hồi';

  @override
  String get errCache => 'Lỗi truy xuất bộ nhớ cục bộ';

  @override
  String get errNetworkCheck => 'Không có kết nối mạng. Vui lòng kiểm tra lại.';

  @override
  String get errInvalidCredentials =>
      'Tài khoản hoặc mật khẩu không chính xác.';

  @override
  String get errStorageFailure => 'Lỗi lưu trữ dữ liệu.';

  @override
  String get errServerGeneric => 'Đã có lỗi xảy ra trên máy chủ';

  @override
  String get errTimeout =>
      'Kết nối máy chủ quá hạn (Timeout). Vui lòng thử lại.';

  @override
  String get errCannotConnect =>
      'Không thể kết nối đến máy chủ. Kiểm tra kết nối mạng của bạn.';

  @override
  String get errRequestCancelled => 'Yêu cầu đã bị hủy.';

  @override
  String get errNetworkUnknown => 'Lỗi mạng không xác định';

  @override
  String get errInvalidData => 'Dữ liệu không hợp lệ';

  @override
  String get errInvalidRecipeData => 'Dữ liệu công thức không hợp lệ';

  @override
  String get errAiBusy => 'AI đang bận, thử lại sau nhé';

  @override
  String get errAiOverloaded => 'Kết nối thất bại hoặc AI quá tải';

  @override
  String errUpload(String error) {
    return 'Lỗi upload: $error';
  }

  @override
  String errUploadMulti(String error) {
    return 'Lỗi upload nhiều ảnh: $error';
  }

  @override
  String errNetworkWithDetail(String error) {
    return 'Lỗi mạng: $error';
  }

  @override
  String errServerOffline(String error) {
    return 'Lỗi mạng hoặc server offline: $error';
  }

  @override
  String errCannotConnectServer(String error) {
    return 'Không thể kết nối Server: $error';
  }

  @override
  String get errGoogleSignInCancelled => 'Hủy đăng nhập';

  @override
  String get errGoogleIdToken => 'Không lấy được Google ID Token';

  @override
  String get errDeleteSuccess => 'Đã xóa thành công';

  @override
  String get welcomeBack => 'Chào mừng trở lại!';

  @override
  String get loginSubtitle => 'Đăng nhập để khám phá hàng ngàn công thức ngon';

  @override
  String get passwordHint => 'Nhập mật khẩu của bạn';

  @override
  String get noAccountQuestion => 'Bạn chưa có tài khoản? ';

  @override
  String get registerNow => 'Đăng ký ngay';

  @override
  String get fillEmailPasswordError => 'Vui lòng nhập đầy đủ email và mật khẩu';

  @override
  String get invalidEmailFormat => 'Định dạng email không hợp lệ';

  @override
  String get invalidLoginData =>
      'Dữ liệu đăng nhập không hợp lệ. Vui lòng thử lại.';

  @override
  String get loginFailed => 'Đăng nhập thất bại. Vui lòng thử lại';

  @override
  String get createNewAccount => 'Tạo tài khoản mới';

  @override
  String get signupSubtitle =>
      'Tham gia cùng chúng tôi để tìm & lưu công thức ngon!';

  @override
  String get fullNameLabel => 'Họ và tên';

  @override
  String get fullNameRequired => 'Vui lòng nhập họ và tên';

  @override
  String get fullNameHint => 'Nguyễn Văn A';

  @override
  String get emailRequired => 'Vui lòng nhập email';

  @override
  String get invalidEmail => 'Email không hợp lệ';

  @override
  String get phoneLabel => 'Số điện thoại';

  @override
  String get phoneRequired => 'Vui lòng nhập số điện thoại';

  @override
  String get phoneInvalid => 'Số điện thoại không hợp lệ';

  @override
  String get passwordMin6Error => 'Mật khẩu tối thiểu 6 ký tự';

  @override
  String get passwordMin6Hint => 'Tối thiểu 6 ký tự';

  @override
  String get confirmPasswordLabel => 'Xác nhận mật khẩu';

  @override
  String get passwordMismatchError => 'Mật khẩu không khớp';

  @override
  String get reenterPasswordHint => 'Nhập lại mật khẩu ở trên';

  @override
  String get registerAccountBtn => 'Đăng ký tài khoản';

  @override
  String get alreadyHaveAccountQuestion => 'Bạn đã có tài khoản? ';

  @override
  String get loginNow => 'Đăng nhập ngay';

  @override
  String get otpSentEmail => 'Mã OTP đã được gửi! Vui lòng kiểm tra email.';

  @override
  String get emailExistsOrError =>
      'Email này đã tồn tại hoặc có lỗi từ hệ thống.';

  @override
  String get forgotPasswordTitle => 'Quên mật khẩu';

  @override
  String get forgotPasswordSubtitle =>
      'Chúng tôi sẽ gửi cho bạn một email có mã để đặt lại mật khẩu.';

  @override
  String get emailAddressLabel => 'Địa chỉ email...';

  @override
  String get enterEmailHint => 'Nhập email của bạn...';

  @override
  String get sendCodeBtn => 'Gửi mã';

  @override
  String get sendOtpFailed =>
      'Gửi thất bại. Email không tồn tại hoặc lỗi server.';

  @override
  String get otpVerifyTitle => 'Xác thực OTP';

  @override
  String get registerTitle => 'Đăng Ký';

  @override
  String get otpSentTo => 'Mã xác thực đã gửi đến:';

  @override
  String get otpRequired6Digits => 'Vui lòng nhập đủ 6 số OTP';

  @override
  String get registerSuccessLogin => 'Đăng ký thành công! Vui lòng đăng nhập.';

  @override
  String get otpInvalidOrServerError => 'Mã OTP không đúng hoặc lỗi Server!';

  @override
  String get resendOtpSending => 'Đang gửi lại mã...';

  @override
  String get resendOtpSuccess => 'Đã gửi mã mới qua Email!';

  @override
  String get resendOtpFailed => 'Gửi lại thất bại. Vui lòng thử lại sau.';

  @override
  String get verifyAndRegisterBtn => 'Xác nhận & Đăng ký';

  @override
  String get noCodeReceived => 'Bạn không nhận được mã? ';

  @override
  String get resendNow => 'Gửi lại ngay';

  @override
  String resendAfter(String timer) {
    return 'Gửi lại sau $timer';
  }

  @override
  String get resetPasswordTitle => 'Đặt Lại Mật Khẩu';

  @override
  String get resetPasswordSubtitle => 'Thiết lập mật khẩu mới cho tài khoản:';

  @override
  String get newPasswordLabel => 'Mật khẩu mới';

  @override
  String get confirmAndLoginBtn => 'Xác Nhận & Đăng Nhập';

  @override
  String get fillAllFieldsError => 'Vui lòng nhập đầy đủ thông tin';

  @override
  String get confirmPasswordMismatchError => 'Mật khẩu xác nhận không khớp';

  @override
  String get resetPasswordSuccess =>
      'Đổi mật khẩu thành công! Đang vào trang chủ...';

  @override
  String get resetPasswordError => 'Lỗi hệ thống hoặc OTP hết hạn.';

  @override
  String get personalProfileTitle => 'Hồ sơ cá nhân';

  @override
  String get bodyStatsSection => 'Chỉ số cơ thể & Vóc dáng';

  @override
  String get contactInfoSection => 'Thông tin liên hệ';

  @override
  String get aiNutritionNotesSection => 'Ghi chú dinh dưỡng & AI';

  @override
  String get savingLabel => 'Đang lưu...';

  @override
  String get saveProfileChanges => 'Lưu thay đổi hồ sơ';

  @override
  String get chooseFromGallery => 'Chọn ảnh từ thư viện';

  @override
  String get takePhotoCamera => 'Chụp ảnh mới bằng camera';

  @override
  String get avatarUpdateSuccess => 'Cập nhật ảnh đại diện thành công!';

  @override
  String get avatarUpdateError => 'Lỗi cập nhật ảnh vào hồ sơ.';

  @override
  String get avatarUploadError => 'Lỗi upload ảnh lên server.';

  @override
  String get profileUpdateSuccess => 'Đã cập nhật hồ sơ thành công!';

  @override
  String get profileUpdateError => 'Lỗi cập nhật hồ sơ từ máy chủ.';

  @override
  String ageYears(String age) {
    return '$age tuổi';
  }

  @override
  String get heightLabel => 'Chiều cao';

  @override
  String get weightLabel => 'Khối lượng';

  @override
  String get bmiLabel => 'Chỉ số BMI';

  @override
  String get bmiInsufficientData => 'Chưa đủ số liệu';

  @override
  String get bmiUnderweight => 'Thiếu cân';

  @override
  String get bmiNormal => 'Bình thường';

  @override
  String get bmiBalanced => 'Cân đối';

  @override
  String get bmiOverweight => 'Thừa cân';

  @override
  String get bmiObese1 => 'Béo phì loại 1';

  @override
  String get bmiObese2 => 'Béo phì loại 2';

  @override
  String get bmiNeedWeightLoss => 'Cần giảm cân';

  @override
  String get healthFitnessGoalLabel => 'Mục tiêu sức khỏe & Vóc dáng';

  @override
  String get loginEmailLabel => 'Email đăng nhập';

  @override
  String get healthConditionLabel => 'Tình trạng sức khỏe';

  @override
  String get allergiesAvoidLabel => 'Dị ứng / Thực phẩm kiêng';

  @override
  String get aiPersonalizedAdviceLabel => 'Lời khuyên cá nhân hóa từ AI';

  @override
  String get deleteAccountConfirmRequired => 'Vui lòng nhập xác nhận';

  @override
  String get deleteAccountFailed => 'Không thể xóa tài khoản';

  @override
  String get surveyEnterKitchen => 'Vào Bếp';

  @override
  String get surveyWelcomeTitle => 'Chào Mừng tới CookingRecipes!';

  @override
  String get surveyWelcomeSubtitle =>
      'Trước khi bắt đầu, hãy cá nhân hóa trải nghiệm của bạn.';

  @override
  String get surveyGenderQuestion => 'Giới tính của bạn?';

  @override
  String get surveyGenderSubtitle =>
      'Điều này giúp tính toán nhu cầu dinh dưỡng.';

  @override
  String get genderLabel => 'Giới tính';

  @override
  String get genderMale => 'Nam';

  @override
  String get genderFemale => 'Nữ';

  @override
  String get genderOther => 'Khác';

  @override
  String get chooseAnOption => 'Chọn một tùy chọn';

  @override
  String get surveyAgeQuestion => 'Bạn bao nhiêu tuổi?';

  @override
  String get surveyAgeSubtitle => 'Tuổi tác giúp tùy chỉnh kế hoạch ăn uống.';

  @override
  String get ageLabel => 'Tuổi';

  @override
  String get ageHint => 'VD: 25';

  @override
  String get ageRequired => 'Vui lòng nhập tuổi';

  @override
  String get surveyBodyStatsTitle => 'Chỉ số cơ thể';

  @override
  String get surveyBodyStatsSubtitle =>
      'Nhập chiều cao và cân nặng để tính BMI.';

  @override
  String get estimatedBmi => 'BMI Tạm tính';

  @override
  String get surveyTargetWeightTitle => 'Cân nặng mục tiêu?';

  @override
  String get surveyTargetWeightSubtitle =>
      'Điều này giúp chúng tôi đề xuất thực đơn phù hợp.';

  @override
  String get surveyHealthHabitsTitle => 'Sức khỏe & Thói quen';

  @override
  String get surveyHealthHabitsSubtitle => 'Chọn những mục phù hợp (nếu có).';

  @override
  String get allergiesHabitsGroup => 'Dị ứng / Kiêng kị';

  @override
  String get habitsLabel => 'Thói quen ăn uống';

  @override
  String get favoriteCuisinesLabel => 'Ẩm thực / Món các nước yêu thích';

  @override
  String get dietLabel => 'Chế độ ăn (Diet)';

  @override
  String get dietQuestion => 'Bạn theo chế độ nào?';

  @override
  String get vegetarianDetailsLabel => 'Chi tiết chay (Quan trọng)';

  @override
  String get vegetarianDetailsHint => 'VD: Kiêng hành tỏi...';

  @override
  String get otherRestrictionsLabel => 'Dị ứng / gia vị kiêng khác (tùy chọn)';

  @override
  String get otherRestrictionsHint =>
      'VD: Mắm tôm, nước mắm, hành ngò, ớt, nội tạng...';

  @override
  String get surveyCuisineAndDietTitle => 'Thói quen & Khẩu vị';

  @override
  String get surveyCuisineAndDietSubtitle =>
      'Giúp AI ưu tiên món đúng vùng miền Việt Nam và chế độ ăn của bạn.';

  @override
  String get surveyGoalQuestion => 'Mục tiêu dinh dưỡng?';

  @override
  String get surveyGoalSubtitle => 'Hãy cho biết mục tiêu chính của bạn.';

  @override
  String get noGoalData => 'Không có dữ liệu mục tiêu';

  @override
  String get goalLabel => 'Mục tiêu';

  @override
  String get chooseMainGoal => 'Chọn mục tiêu chính';

  @override
  String get surveyAnalyzingAi => 'AI đang tính toán thực đơn...';

  @override
  String get noAnalysisData => 'Chưa có dữ liệu phân tích';

  @override
  String get aiNutritionAnalysisTitle => 'Phân tích Dinh dưỡng AI';

  @override
  String get analysisSubtitle => 'Kết quả phân tích dựa trên hồ sơ của bạn.';

  @override
  String get waterLabel => 'Nước';

  @override
  String get perDaySuffix => '/ngày';

  @override
  String get kcalPerDay => 'kcal/ngày';

  @override
  String get macrosRatioTitle => 'Tỷ lệ dinh dưỡng (Macros)';

  @override
  String get sampleMacrosNote =>
      '(Dữ liệu mẫu do AI chưa cung cấp chi tiết macros)';

  @override
  String get expertAdviceTitle => 'Lời khuyên từ chuyên gia';

  @override
  String get shouldDoLabel => 'Nên làm:';

  @override
  String get shouldAvoidLabel => 'Nên tránh:';

  @override
  String get surveyDoneTitle => 'Hoàn tất!';

  @override
  String get surveyDoneSubtitle => 'Hồ sơ đã được lưu. Hãy bắt đầu nấu ăn!';

  @override
  String foundRecipesForYou(int count) {
    return 'Đã tìm thấy $count món ăn cho bạn!';
  }

  @override
  String get pleaseFillAllRequired => 'Vui lòng điền đầy đủ thông tin';

  @override
  String get serverConnectionRetry => 'Lỗi kết nối Server. Vui lòng thử lại!';

  @override
  String get personalizedMenuBanner => 'Thực đơn được cá nhân hóa cho bạn';

  @override
  String get helloGreeting => 'Xin chào,';

  @override
  String get aiMenuTodayTitle => 'Thực đơn hôm nay (AI)';

  @override
  String get suggestionTag => 'Gợi ý';

  @override
  String suggestionForMeal(String meal) {
    return 'Gợi ý cho $meal';
  }

  @override
  String get homeSearchHint => 'Tìm món ăn (Việt, Hàn, Nhật, Ý...)...';

  @override
  String get shoppingBagMenu => 'Giỏ đi chợ';

  @override
  String get dishNotFoundTitle => 'Không tìm thấy món ăn';

  @override
  String dishNotFoundDesc(String query) {
    return 'Không có công thức nào phù hợp với \"$query\". Hãy thử tìm món khác nhé!';
  }

  @override
  String get clearSearch => 'Xóa tìm kiếm';

  @override
  String get noRecipesYetTitle => 'Chưa có công thức nào';

  @override
  String get noFilteredRecipesDesc =>
      'Không có công thức nào phù hợp với bộ lọc đã chọn.';

  @override
  String get noSharedRecipesDesc =>
      'Hiện chưa có công thức nấu ăn nào được chia sẻ.';

  @override
  String get resetFilterBtn => 'Đặt lại bộ lọc';

  @override
  String get reloadListBtn => 'Tải lại danh sách';

  @override
  String get communitySharedTitle => 'Cộng đồng chia sẻ';

  @override
  String get savedToast => 'Đã lưu!';

  @override
  String get unsavedToast => 'Đã bỏ lưu';

  @override
  String get searchFilterTitle => 'Bộ lọc tìm kiếm';

  @override
  String get difficultyLabel => 'Độ khó';

  @override
  String get mealTimeLabel => 'Giờ ăn';

  @override
  String get dietFilterLabel => 'Chế độ ăn kiêng';

  @override
  String get cuisineRegionLabel => 'Ẩm thực / Vùng miền';

  @override
  String get cookingMethodLabel => 'Cách chế biến';

  @override
  String get updatingText => 'Đang cập nhật...';

  @override
  String viewResultsCount(int count) {
    return 'Xem ($count) kết quả';
  }

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get markAllRead => 'Đã đọc tất cả';

  @override
  String get allNotificationsMarkedRead => 'Đã đánh dấu tất cả là đã đọc';

  @override
  String get unreadTab => 'Chưa đọc';

  @override
  String get noNotificationsTitle => 'Chưa có thông báo nào';

  @override
  String get noUnreadNotificationsTitle => 'Không có thông báo mới';

  @override
  String get noNotificationsDesc =>
      'Mọi tin tức mới về công thức nấu ăn và mẹo đứng bếp sẽ xuất hiện tại đây.';

  @override
  String get noUnreadNotificationsDesc =>
      'Bạn đã xem hết toàn bộ thông báo rồi!';

  @override
  String get newNotificationTitle => 'Thông báo mới';

  @override
  String get justNow => 'Vừa xong';

  @override
  String minutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String hoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String daysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String get recipeDetailNotFound =>
      'Không tìm thấy thông tin chi tiết bài viết.';

  @override
  String get aboutSubtitle => 'Trợ lý nấu ăn thông minh cho mọi gian bếp';

  @override
  String get ourStoryTitle => 'Câu chuyện của chúng tôi';

  @override
  String get ourStoryP1 =>
      'Ra đời vào năm 2025, Cooking Recipes được xây dựng với mục tiêu giúp việc nấu ăn mỗi ngày trở nên dễ dàng, khoa học và tràn đầy cảm hứng từ nguyên liệu sẵn có trong tủ lạnh.';

  @override
  String get ourStoryP2 =>
      'Chúng tôi kết hợp công nghệ nhận diện nguyên liệu AI, phân tích dinh dưỡng chuẩn xác và kho công thức đa dạng từ ẩm thực Việt đến quốc tế.';

  @override
  String get ourValuesTitle => 'Giá trị cốt lõi';

  @override
  String get valueInnovationTitle => 'Đổi mới sáng tạo';

  @override
  String get valueInnovationDesc =>
      'Ứng dụng AI để gợi ý món ăn cá nhân hóa và giảm lãng phí thực phẩm.';

  @override
  String get valueCustomerTitle => 'Người dùng là trọng tâm';

  @override
  String get valueCustomerDesc =>
      'Mọi tính năng đều hướng đến sự tiện lợi và sức khỏe bữa cơm gia đình.';

  @override
  String get valueCollabTitle => 'Cộng đồng sẻ chia';

  @override
  String get valueCollabDesc =>
      'Kết nối những người yêu bếp cùng lưu giữ và lan tỏa công thức ngon.';

  @override
  String get contactHeadline => 'Hãy Liên Hệ Với Chúng Tôi';

  @override
  String get contactIntro =>
      'Chúng tôi rất vui được lắng nghe ý kiến và phản hồi từ bạn. Hãy gửi cho chúng tôi bất kỳ câu hỏi hoặc đề xuất nào về ứng dụng Cooking Recipes. Đội ngũ hỗ trợ sẽ phản hồi bạn sớm nhất có thể.';

  @override
  String get contactFormTitle => 'Hãy gửi cho chúng tôi lời nhắn';

  @override
  String get yourNameLabel => 'Tên của bạn';

  @override
  String get yourNameHint => 'Nhập tên của bạn';

  @override
  String get yourNameRequired => 'Vui lòng nhập tên của bạn';

  @override
  String get yourEmailLabel => 'Email của bạn';

  @override
  String get yourEmailHint => 'Nhập email của bạn';

  @override
  String get yourEmailRequired => 'Vui lòng nhập email của bạn';

  @override
  String get yourEmailInvalid => 'Vui lòng nhập địa chỉ email hợp lệ';

  @override
  String get yourMessageLabel => 'Tin nhắn';

  @override
  String get yourMessageHint => 'Hãy nhập tin nhắn của bạn ở đây...';

  @override
  String get yourMessageRequired => 'Vui lòng nhập tin nhắn của bạn';

  @override
  String get sendMessageBtn => 'Gửi tin nhắn';

  @override
  String get messageSentSuccess => 'Đã gửi tin nhắn thành công!';

  @override
  String get privacyLastUpdated => 'Cập nhật lần cuối: 15 tháng 12, 2024';

  @override
  String get privacyS1Title => 'Thông tin chúng tôi thu thập';

  @override
  String get privacyS1Body =>
      'Chúng tôi thu thập thông tin bạn cung cấp trực tiếp như khi tạo tài khoản, cập nhật hồ sơ sức khỏe, lưu nguyên liệu tủ lạnh hoặc liên hệ với chúng tôi.';

  @override
  String get privacyS2Title => 'Cách chúng tôi sử dụng thông tin';

  @override
  String get privacyS2Body =>
      'Chúng tôi sử dụng thông tin để vận hành, cải thiện trải nghiệm gợi ý món ăn AI, phân tích dinh dưỡng và hỗ trợ tài khoản của bạn.';

  @override
  String get privacyS3Title => 'Chia sẻ thông tin';

  @override
  String get privacyS3Body =>
      'Chúng tôi không bán, trao đổi hay chuyển giao thông tin cá nhân định danh của bạn cho bên thứ ba khi chưa có sự đồng ý.';

  @override
  String get privacyS4Title => 'Bảo mật dữ liệu';

  @override
  String get privacyS4Body =>
      'Chúng tôi áp dụng các biện pháp kỹ thuật và mã hóa phù hợp để bảo vệ dữ liệu cá nhân khỏi truy cập trái phép hoặc mất mát.';

  @override
  String get privacyS5Title => 'Quyền của bạn';

  @override
  String get privacyS5Body =>
      'Bạn có quyền xem, chỉnh sửa hoặc xóa vĩnh viễn tài khoản và dữ liệu cá nhân của mình bất kỳ lúc nào ngay trong phần Cài đặt.';

  @override
  String get privacyS6Title => 'Lưu trữ cục bộ & Phiên đăng nhập';

  @override
  String get privacyS6Body =>
      'Ứng dụng sử dụng bộ nhớ cục bộ an toàn để duy trì phiên đăng nhập, tùy chọn ngôn ngữ và danh sách đi chợ.';

  @override
  String get privacyS7Title => 'Quyền riêng tư trẻ em';

  @override
  String get privacyS7Body =>
      'Dịch vụ không hướng tới người dùng dưới 13 tuổi và chúng tôi không cố ý thu thập thông tin cá nhân từ trẻ em dưới độ tuổi này.';

  @override
  String get privacyS8Title => 'Thay đổi chính sách';

  @override
  String get privacyS8Body =>
      'Chúng tôi có thể cập nhật chính sách bảo mật theo thời gian và sẽ thông báo trực tiếp tại trang này kèm ngày cập nhật mới nhất.';

  @override
  String get privacyContactIntro =>
      'Nếu bạn có bất kỳ câu hỏi nào về Chính sách Bảo mật này, vui lòng liên hệ:';

  @override
  String get difficultyEasy => 'Dễ';

  @override
  String get difficultyMedium => 'Trung bình';

  @override
  String get difficultyHard => 'Khó';

  @override
  String get statusApproved => 'Đã duyệt';

  @override
  String get statusPending => 'Chờ duyệt';

  @override
  String get statusRejected => 'Từ chối';

  @override
  String get timeUnder15 => 'Dưới 15 phút';

  @override
  String get time15to30 => '15-30 phút';

  @override
  String get time30to60 => '30-60 phút';

  @override
  String get timeOver60 => 'Trên 1 giờ';

  @override
  String get createRecipeTitle => 'Tạo Công Thức';

  @override
  String get editRecipeTitle => 'Chỉnh sửa công thức';

  @override
  String get dishNameLabel => 'Tên món ăn';

  @override
  String get dishNameHint => 'Ví dụ: Phở bò tái';

  @override
  String get enterDishNameHint => 'Nhập tên món';

  @override
  String get shortDescLabel => 'Mô tả ngắn';

  @override
  String get shortDescHint => 'Giới thiệu đôi nét về món ăn này...';

  @override
  String get timeFieldLabel => 'Thời gian';

  @override
  String get tagsCategoryTitle => 'Phân loại (Tags)';

  @override
  String get addRowBtn => 'Thêm dòng';

  @override
  String get stepsMethodLabel => 'Cách làm (Các bước)';

  @override
  String get stepsHint =>
      'Mỗi bước 1 dòng.\nVD:\nB1: Rửa rau\nB2: Luộc thịt...';

  @override
  String get stepsEditLabel => 'Các bước làm';

  @override
  String get stepsEditHint => 'Mỗi bước 1 dòng...';

  @override
  String get tutorialVideoLabel => 'Video hướng dẫn';

  @override
  String get tapSelectCoverImage => 'Chạm để chọn ảnh bìa';

  @override
  String get videoSelectedFromDevice => 'Đã chọn video từ máy';

  @override
  String get newVideoSelected => 'Đã chọn video mới';

  @override
  String get uploadVideoFromGallery => 'Tải video lên từ thư viện';

  @override
  String get changeVideoFromDevice => 'Thay đổi video (Tải lên từ máy)';

  @override
  String get tapSelectVideoReplaceYoutube =>
      'Chạm để chọn (sẽ xoá link Youtube nếu có)';

  @override
  String get tapSelectVideoKeepOld =>
      'Chạm để chọn (Giữ nguyên nếu không chọn)';

  @override
  String get youtubeTiktokLinkLabel => 'Link YouTube/TikTok';

  @override
  String get ingredientNotFound => 'Không tìm thấy nguyên liệu này!';

  @override
  String get ingredientNameLabel => 'Tên nguyên liệu';

  @override
  String get ingredientShortLabel => 'Tên';

  @override
  String get ingredientHint => 'VD: Thịt gà';

  @override
  String get qtyShortLabel => 'SL';

  @override
  String get unitLabel => 'Đơn vị';

  @override
  String get mealSectionLabel => 'Bữa ăn';

  @override
  String get dietSectionLabel => 'Chế độ ăn';

  @override
  String get requiredFieldMsg => 'Nhập thông tin';

  @override
  String enterFieldMsg(String label) {
    return 'Nhập $label';
  }

  @override
  String get publishRecipeBtn => 'Đăng công thức';

  @override
  String get saveChangesBtn => 'Lưu thay đổi';

  @override
  String loadTagsError(String error) {
    return 'Không tải được danh sách thẻ: $error';
  }

  @override
  String get selectValidIngredientError =>
      'Vui lòng chọn nguyên liệu hợp lệ từ danh sách gợi ý!';

  @override
  String get addAtLeastOneIngredientError =>
      'Vui lòng nhập ít nhất 1 nguyên liệu';

  @override
  String get enterIngredientsToAnalyze =>
      'Vui lòng nhập nguyên liệu để phân tích';

  @override
  String get nutritionAnalyzedSuccess => 'Đã phân tích xong!';

  @override
  String get nutritionUpdatedSuccess => 'Đã cập nhật dinh dưỡng mới!';

  @override
  String analyzeFailedError(String error) {
    return 'Lỗi phân tích: $error';
  }

  @override
  String aiConnectionError(String error) {
    return 'Lỗi kết nối AI: $error';
  }

  @override
  String get checkInputsError => 'Vui lòng kiểm tra lại các ô nhập liệu';

  @override
  String get selectDishImageError => 'Vui lòng chọn ảnh món ăn';

  @override
  String get analyzeNutritionBeforePostError =>
      'Vui lòng nhấn \'Phân tích Dinh dưỡng\' trước khi đăng!';

  @override
  String get uploadingRecipeText => 'Đang tải công thức lên...';

  @override
  String get uploadingVideoText => 'Đang tải video lên...';

  @override
  String get uploadVideoFailedError => 'Lỗi tải video lên server';

  @override
  String get createRecipeSuccess => 'Tạo công thức thành công!';

  @override
  String get updateRecipeSuccess => 'Cập nhật thành công!';

  @override
  String get reanalyzeNutritionBtn => 'Phân tích lại dinh dưỡng (AI)';

  @override
  String get nutritionAnalyzedBtn => 'Đã phân tích (Nhấn để làm lại)';

  @override
  String get analyzeNutritionBtn => 'Phân tích Dinh dưỡng (AI)';

  @override
  String get analysisResultTitle => 'Kết quả phân tích';

  @override
  String dividedByServings(int count) {
    return 'Đang chia cho $count người';
  }

  @override
  String get totalPotLabel => 'Tổng (Nồi)';

  @override
  String get oneServingLabel => '1 Người';

  @override
  String get otherNutritionDetails => 'Chi tiết khác (Đường, Muối...)';

  @override
  String get sugarLabel => 'Đường';

  @override
  String get sodiumLabel => 'Muối';

  @override
  String get sugarFullLabel => 'Đường (Sugar)';

  @override
  String get sodiumFullLabel => 'Muối (Sodium)';

  @override
  String get myRecipesTitle => 'Công thức của tôi';

  @override
  String get noMyRecipesTitle => 'Bạn chưa có công thức nào';

  @override
  String get noMyRecipesDesc =>
      'Hãy chia sẻ công thức nấu ăn tâm đắc của bạn với cộng đồng nhé!';

  @override
  String get createRecipeNowBtn => 'Tạo công thức ngay';

  @override
  String get recipeUpdatedMsg => 'Đã cập nhật bài viết';

  @override
  String get confirmDeleteTitle => 'Xác nhận xóa';

  @override
  String get confirmDeleteRecipeMsg =>
      'Bạn có chắc muốn xóa công thức này không?';

  @override
  String get collectionTitle => 'Bộ Sưu Tập';

  @override
  String get searchSavedHint => 'Tìm công thức đã lưu...';

  @override
  String get noSavedRecipesTitle => 'Chưa lưu món nào';

  @override
  String get noSavedRecipesDesc => 'Hãy lưu lại các công thức bạn thích nhé!';

  @override
  String get savedBadge => 'Đã lưu';

  @override
  String get removedFromSavedMsg => 'Đã xóa khỏi danh sách đã lưu';

  @override
  String get recipeNotSyncedError =>
      'Món này chưa được đồng bộ ID. Vui lòng thử lại sau.';

  @override
  String get savedToCollectionMsg => 'Đã lưu vào bộ sưu tập';

  @override
  String get actionErrorMsg => 'Lỗi thao tác';

  @override
  String get startCookingNowBtn => 'Bắt đầu nấu ngay';

  @override
  String get editFeatureUpdatingMsg => 'Tính năng sửa đang cập nhật';

  @override
  String get deleteRecipeQuestion => 'Xóa công thức?';

  @override
  String get cannotUndoWarning => 'Hành động này không thể hoàn tác.';

  @override
  String get introSectionTitle => 'Giới thiệu';

  @override
  String difficultyValueLabel(String value) {
    return 'Độ khó: $value';
  }

  @override
  String get classificationInfoTitle => 'Thông tin phân loại';

  @override
  String chefTipsLabel(String tips) {
    return 'Mẹo đầu bếp: $tips';
  }

  @override
  String get videoGuideTitle => 'Video Hướng Dẫn';

  @override
  String get addToShoppingListTooltip => 'Thêm vào giỏ đi chợ';

  @override
  String addedToShoppingListMsg(int count) {
    return 'Đã thêm $count nguyên liệu vào Giỏ đi chợ!';
  }

  @override
  String get alreadyInShoppingListMsg =>
      'Các nguyên liệu đã có sẵn trong Giỏ đi chợ!';

  @override
  String get viewCartAction => 'Xem giỏ';

  @override
  String get deselectAll => 'Bỏ chọn tất cả';

  @override
  String get selectAll => 'Chọn tất cả';

  @override
  String get directionsTitle => 'Cách Làm';

  @override
  String stepTimeLabel(int step, String time) {
    return 'Bước $step: $time';
  }

  @override
  String setTimerLabel(String time) {
    return 'Hẹn giờ: $time';
  }

  @override
  String get stepDefaultNoDesc => 'Bước không có mô tả';

  @override
  String get instructionsUpdating => 'Hướng dẫn đang cập nhật...';

  @override
  String get ingredientsUpdating => 'Đang cập nhật nguyên liệu...';

  @override
  String get cookingModeTitle => 'Chế độ Nấu ăn';

  @override
  String stepProgress(int current, int total) {
    return 'Bước $current / $total';
  }

  @override
  String get viewIngredientsTooltip => 'Xem nguyên liệu';

  @override
  String get neededIngredientsTitle => 'Nguyên liệu cần dùng';

  @override
  String get noIngredientsInfo => 'Chưa có thông tin nguyên liệu';

  @override
  String get noInstructionsInfo => 'Chưa có hướng dẫn thực hiện';

  @override
  String stepBadge(int step) {
    return 'BƯỚC $step';
  }

  @override
  String get timerForStep => 'Hẹn giờ cho bước này';

  @override
  String suggestedTimeLabel(String time) {
    return 'Thời gian đề xuất: $time';
  }

  @override
  String get prevStepBtn => 'Trước';

  @override
  String get finishDishBtn => 'Hoàn thành món ăn 🎉';

  @override
  String get nextStepBtn => 'Bước tiếp theo';

  @override
  String get dishCompletedTitle => 'Món ăn đã hoàn thành!';

  @override
  String dishCompletedDesc(String title) {
    return 'Chúc mừng bạn đã hoàn tất \"$title\". Chúc bạn có một bữa ăn ngon miệng và ấm cúng!';
  }

  @override
  String get backToRecipeBtn => 'Trở về công thức';

  @override
  String get kitchenTimerTitle => 'Bộ hẹn giờ đứng bếp';

  @override
  String get timerFinished => '🔔 ĐÃ HẾT GIỜ!';

  @override
  String get timerRunning => 'Đang đếm ngược...';

  @override
  String get timerPaused => 'Tạm dừng';

  @override
  String get minusOneMin => '-1 phút';

  @override
  String get plusOneMin => '+1 phút';

  @override
  String get plusFiveMin => '+5 phút';

  @override
  String get shoppingListTitle => 'Danh sách Đi chợ';

  @override
  String itemsToBuyCount(int count) {
    return '$count món cần mua';
  }

  @override
  String get clearBoughtItems => 'Xóa các món đã mua';

  @override
  String get clearAllCart => 'Xóa toàn bộ giỏ';

  @override
  String get ingredientInputHint => 'Tên nguyên liệu...';

  @override
  String get qtyHintExample => 'SL (vd: 500g)';

  @override
  String get emptyShoppingListTitle => 'Giỏ đi chợ đang trống';

  @override
  String get emptyShoppingListDesc =>
      'Bạn có thể thêm nguyên liệu còn thiếu từ bất kỳ công thức nấu ăn nào hoặc gõ nhanh ở ô phía trên.';

  @override
  String toBuySection(int count) {
    return 'CẦN MUA ($count)';
  }

  @override
  String boughtSection(int count) {
    return 'ĐÃ MUA ($count)';
  }

  @override
  String get savingToPantry => 'Đang lưu vào tủ lạnh...';

  @override
  String moveBoughtToPantryBtn(int count) {
    return 'Chuyển $count món đã mua vào Tủ lạnh';
  }

  @override
  String get transferPantryDialogTitle => 'Chuyển vào Tủ lạnh?';

  @override
  String transferPantryDialogMsg(int count) {
    return 'Hệ thống sẽ thêm $count món đã mua vào Tủ lạnh với hạn sử dụng mặc định là 5 ngày tới.';
  }

  @override
  String transferPantrySuccess(int count) {
    return '🎉 Đã chuyển $count nguyên liệu vào Tủ lạnh thành công!';
  }

  @override
  String fromDishLabel(String name) {
    return 'Từ món: $name';
  }

  @override
  String get myPantryTitle => 'Tủ lạnh của tôi';

  @override
  String get shoppingListTooltip => 'Danh sách đi chợ';

  @override
  String get suggestDishesBtn => 'Gợi ý món ăn';

  @override
  String get thinkingText => 'Đang suy nghĩ...';

  @override
  String get emptyPantryTitle => 'Tủ lạnh đang trống trơn!';

  @override
  String get emptyPantryDesc =>
      'Hãy quét mã vạch hoặc chụp ảnh các nguyên liệu bạn có để nhận gợi ý món ngon nhé.';

  @override
  String get addIngredientBtn => 'Thêm nguyên liệu';

  @override
  String get noExpiringItemsTitle => 'Không có đồ sắp hết hạn';

  @override
  String get emptyFreezerTitle => 'Ngăn đông đang trống';

  @override
  String get emptyCoolerTitle => 'Ngăn mát đang trống';

  @override
  String get noExpiringItemsDesc =>
      'Tuyệt vời! Thực phẩm của bạn đều đang còn hạn sử dụng an toàn.';

  @override
  String get emptyCategoryDesc =>
      'Bạn chưa có thực phẩm nào trong danh mục này.';

  @override
  String get addItemFab => 'Thêm đồ';

  @override
  String get addNewIngredientTitle => 'Thêm nguyên liệu mới';

  @override
  String get scanBarcodeMenu => 'Quét mã vạch';

  @override
  String get scanIngredientAiMenu => 'Quét nguyên liệu (AI)';

  @override
  String get storageFreezer => 'Ngăn đông';

  @override
  String get storageFridge => 'Ngăn mát';

  @override
  String get storagePantry => 'Tủ bếp';

  @override
  String get expiringSoonTab => 'Sắp hết hạn';

  @override
  String get editInfoTitle => 'Chỉnh sửa thông tin';

  @override
  String get dishItemNameLabel => 'Tên món';

  @override
  String get quantityLabel => 'Số lượng';

  @override
  String get convertedWeightLabel => 'Trọng lượng quy đổi';

  @override
  String get expiryDateLabel => 'Hạn sử dụng';

  @override
  String get expiryDateColonLabel => 'Hạn sử dụng:';

  @override
  String get storageFreezerEmoji => '❄️ Ngăn đông';

  @override
  String get storageFridgeEmoji => '🌱 Ngăn mát';

  @override
  String get pantryEmptyToast => 'Tủ lạnh trống trơn!';

  @override
  String get aiChefThinkingTitle => 'Đầu bếp AI đang suy nghĩ...';

  @override
  String get aiChefThinkingDesc =>
      'Đang kết hợp các nguyên liệu trong tủ lạnh của bạn...';

  @override
  String get aiNoDishesError => 'AI chưa nghĩ ra món nào...';

  @override
  String get todaySuggestionsTitle => 'Gợi ý cho bạn hôm nay';

  @override
  String get suggestionHistoryTitle => 'Lịch sử Gợi ý';

  @override
  String deletedItemsCount(int count) {
    return 'Đã xóa $count mục';
  }

  @override
  String deleteCountBtn(int count) {
    return 'Xóa ($count)';
  }

  @override
  String get selectToDeleteTooltip => 'Chọn để xóa';

  @override
  String get historyLoadError => 'Lỗi tải lịch sử';

  @override
  String get noHistoryYet => 'Chưa có lịch sử nào';

  @override
  String dishesSuggestedCount(int count) {
    return '$count món được gợi ý';
  }

  @override
  String get confirmDeleteQuestion => 'Xác nhận xóa?';

  @override
  String confirmDeleteItemMsg(String name) {
    return 'Bạn có chắc muốn xóa \'$name\'?';
  }

  @override
  String deleteItemErrorMsg(String error) {
    return 'Lỗi xóa món ăn: $error';
  }

  @override
  String get dataLoadError => 'Lỗi tải dữ liệu';

  @override
  String get updateSuccessMsg => 'Cập nhật thành công!';

  @override
  String get expiredStatus => 'Đã hết hạn';

  @override
  String get expiresTodayStatus => 'Hết hạn hôm nay';

  @override
  String daysLeftStatus(int days) {
    return 'Còn $days ngày';
  }

  @override
  String expDateShortPrefix(String date) {
    return 'HSD: $date';
  }

  @override
  String get unnamedItem => 'Món không tên';

  @override
  String get barcodeScannerTitle => 'Quét Mã Vạch';

  @override
  String get placeBarcodeInFrame => 'Đặt mã vạch vào khung hình vuông';

  @override
  String get galleryLabel => 'Thư viện';

  @override
  String get barcodeLabel => 'Mã vạch';

  @override
  String get scanAiLabel => 'Soi AI';

  @override
  String get noBarcodeFound => 'Không tìm thấy mã vạch nào';

  @override
  String get cameraError => 'Lỗi Camera';

  @override
  String get aiFoodScannerTitle => 'Soi Thực Phẩm AI';

  @override
  String get aiAnalyzingMsg => 'AI đang phân tích...';

  @override
  String get takeNewPhotoBtn => 'Chụp Ảnh Mới';

  @override
  String get pickFromGalleryBtn => 'Chọn Từ Thư Viện';

  @override
  String get imageAnalyzeError => 'Lỗi phân tích ảnh';

  @override
  String get scanResultTitle => 'Kết quả Quét';

  @override
  String get productNotFound => 'Không tìm thấy sản phẩm này';

  @override
  String get notificationTitle => 'Thông báo';

  @override
  String get goBackBtn => 'Quay lại';

  @override
  String get barcodeProductFallback => 'Sản phẩm mã vạch';

  @override
  String get packagedGoodsCategory => 'Đồ đóng gói';

  @override
  String get otherCategory => 'Khác';

  @override
  String addedToStorageMsg(String name, String storage) {
    return 'Đã thêm $name vào $storage!';
  }

  @override
  String get nutritionPer100Title => 'Giá trị dinh dưỡng (trên 100g/ml)';

  @override
  String get descriptionTitle => 'Mô tả';

  @override
  String get noDescriptionText => 'Không có mô tả.';

  @override
  String get storeAtLabel => 'Lưu tại';

  @override
  String get selectDateHint => 'Chọn ngày';

  @override
  String get addToPantryBtn => 'Thêm vào tủ lạnh';

  @override
  String get unitWeightExampleLabel => 'Đơn vị (củ/g)';

  @override
  String get convertedWeightGramsLabel => 'Trọng lượng quy đổi (g)';

  @override
  String savedPantryCountMsg(int saved, int total) {
    return 'Đã lưu $saved/$total món vào tủ!';
  }

  @override
  String get saveToPantryBtn => 'Lưu Vào Tủ Lạnh';

  @override
  String get productNameFallback => 'Tên sản phẩm';
}
