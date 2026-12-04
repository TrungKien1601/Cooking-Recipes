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
      'Tìm, lưu những công thức ngon dành cho riêng bạn. Chia sẻ món ăn yêu thích với cộng đồng CookBook.';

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
}
