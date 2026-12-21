import '../../../recipe/presentation/screens/add_recipe_screen.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import 'aboutus_screen.dart';
import 'privacyandpolicy_screen.dart';
import '../../../recipe/presentation/screens/markdown_recipe_screen.dart';
import 'contactus_screen.dart';
// SỬA ĐỔI: Import file user_profile_screen.dart mới
import '../../../auth/presentation/screens/user_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/language_provider.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/screens/pro_paywall_screen.dart';

// SỬA ĐỔI: Chuyển về StatelessWidget (không cần quản lý state ở đây)
class SettingsScreen extends StatelessWidget {
  final bool isTab;
  const SettingsScreen({super.key, this.isTab = false});

  // Định nghĩa màu sắc (trích xuất từ theme và các file khác)
  static const Color primaryBackground = Color(0xFFE3ECE1);
  static const Color appBarColor = Color(0xFF9A3412);
  static const Color primaryColor = Color(0xFF9A3412);
  static const Color secondaryBackground = Colors.white;
  static const Color primaryText = Color(0xFF0F172A);
  static const Color secondaryText = Color(0xFF475569);
  static const Color alternateBorder = Color(0xFFF2E6E2);
  static const Color errorColor = Color(0xFFDC2626);
  static const Color warningColor = Color(0xFFF57C00); // Màu vàng cảnh báo
  static const Color infoColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    // GestureDetector để unfocus khi nhấn ra ngoài
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: primaryBackground,
        appBar: _buildAppBar(context),
        body: _buildBody(context),
      ),
    );
  }

  // Hàm xây dựng AppBar
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBar(
      backgroundColor: appBarColor,
      automaticallyImplyLeading: false,
      elevation: 0.0,
      centerTitle: false,
      // Nút Back chuẩn (ẩn nếu là tab chính)
      leading: isTab
          ? null
          : IconButton(
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 30.0,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
      // Tiêu đề chuẩn
      title: Text(
        l10n?.settings ?? 'Cài đặt',
        style: GoogleFonts.interTight(
          color: Colors.white, // Đổi thành màu trắng
          fontSize: 22.0, // Ước tính từ 'titleLarge'
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Hàm xây dựng Body
  Widget _buildBody(BuildContext context) {
    return SafeArea(
      top: true,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SỬA ĐỔI: Mục "Account"
              _buildAccountSection(context),
              const SizedBox(height: 24.0),
              // SỬA ĐỔI: Mục "Information"
              _buildAppInfoSection(context),
              const SizedBox(height: 24.0),
              _buildSecuritySection(context),
            ],
          ),
        ),
      ),
    );
  }

  // SỬA ĐỔI: Mục "Account"
  Widget _buildAccountSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageProvider = context.watch<LanguageProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
          child: Text(
            l10n?.account ?? 'Tài khoản',
            style: GoogleFonts.interTight(
              color: secondaryText,
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: secondaryBackground,
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Column(
            children: [
              _buildSettingsItem(
                context,
                icon: Icons.person_outline,
                title: l10n?.profile ?? "Thông tin cá nhân",
                subtitle: l10n?.profileSubtitle ?? "Edit your profile and survey data",
                showArrow: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserProfileScreen(),
                    ),
                  );
                },
              ),
              _buildDivider(),
              _buildSettingsItem(
                context,
                icon: Icons.language,
                title: l10n?.language ?? "Ngôn ngữ",
                subtitle: languageProvider.isVietnamese
                    ? (l10n?.vietnamese ?? "Tiếng Việt")
                    : (l10n?.english ?? "English"),
                showArrow: true,
                onTap: () => _showLanguageModal(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // SỬA ĐỔI: Mục "Information"
  Widget _buildAppInfoSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
          child: Text(
            l10n?.appInformation ?? 'Thông tin ứng dụng',
            style: GoogleFonts.interTight(
              color: secondaryText,
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: secondaryBackground,
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Column(
            children: [
              _buildSettingsItem(
                context,
                icon: Icons.add_circle_outline,
                title: l10n?.addRecipe ?? "Thêm công thức",
                showArrow: true,
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AddRecipeScreen()));
                },
              ),
              _buildDivider(),
              _buildSettingsItem(
                context,
                icon: Icons.bookmark_border,
                title: l10n?.savedRecipes ?? "Bộ sưu tập",
                showArrow: true,
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const MarkdownRecipeScreen()));
                },
              ),
              _buildDivider(),
              _buildSettingsItem(
                context,
                icon: Icons.privacy_tip_outlined,
                title: l10n?.privacyPolicy ?? "Chính sách và điều khoản",
                showArrow: true,
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const PrivacyPolicyScreen()));
                },
              ),
              _buildDivider(),
              _buildSettingsItem(
                context,
                icon: Icons.info_outline,
                title: l10n?.aboutUs ?? "Về chúng tôi",
                showArrow: true,
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AboutUsScreen()));
                },
              ),
              _buildDivider(),
              _buildSettingsItem(
                context,
                icon: Icons.contact_mail_outlined,
                title: l10n?.contactUs ?? "Liên hệ",
                showArrow: true,
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ContactUsScreen()));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Xây dựng phần "Account & Security"
  Widget _buildSecuritySection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final planSubtitle = auth.isPro
        ? (l10n?.proBadge ?? "PRO • Không giới hạn AI")
        : (l10n?.freeQuotaStatus(auth.aiUsedToday, auth.aiDailyLimit) ??
            "Free • Đã dùng ${auth.aiUsedToday}/${auth.aiDailyLimit} lượt AI hôm nay");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
          child: Text(
            l10n?.accountAndSecurity ?? 'Tài khoản và bảo mật',
            style: GoogleFonts.interTight(
              color: secondaryText,
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: secondaryBackground,
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Column(
            children: [
              _buildSettingsItem(
                context,
                icon: Icons.workspace_premium_outlined,
                iconColor: auth.isPro ? const Color(0xFFD97706) : primaryColor,
                title: l10n?.proPlanTitle ?? "Gói Thành Viên & AI",
                subtitle: planSubtitle,
                showArrow: true,
                onTap: () => ProPaywallScreen.show(context),
              ),
              _buildDivider(),
              _buildSettingsItem(
                context,
                icon: Icons.logout,
                title: l10n?.logout ?? "Đăng xuất tài khoản",
                subtitle: l10n?.logoutSubtitle ?? "Sign out of your account",
                iconColor: warningColor,
                titleColor: warningColor,
                onTap: () => _showLogoutDialog(context),
              ),
              _buildDivider(),
              _buildSettingsItem(
                context,
                icon: Icons.delete_forever_outlined,
                title: l10n?.deleteAccount ?? "Xóa tài khoản",
                subtitle: l10n?.deleteAccountSubtitle ??
                    "Xóa vĩnh viễn tài khoản và toàn bộ dữ liệu",
                iconColor: errorColor,
                titleColor: errorColor,
                onTap: () => _showDeleteAccountDialog(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n?.logout ?? 'Đăng xuất tài khoản'),
        content: Text(
          l10n?.logoutConfirm ?? 'Bạn có chắc chắn muốn đăng xuất không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n?.cancel ?? 'Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: warningColor),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n?.confirm ?? 'Xác nhận',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    bool obscure = true;
    bool isSubmitting = false;
    String? localError;

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              title: Text(
                l10n?.deleteAccount ?? 'Xóa tài khoản',
                style: const TextStyle(color: errorColor),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.deleteAccountWarning ??
                        'Hành động này không thể hoàn tác. Toàn bộ công thức, tủ lạnh và hồ sơ của bạn sẽ bị xóa vĩnh viễn.',
                    style: const TextStyle(fontSize: 13.0),
                  ),
                  const SizedBox(height: 12.0),
                  Text(
                    l10n?.deleteAccountPrompt ??
                        'Nhập mật khẩu của bạn (hoặc gõ DELETE nếu dùng tài khoản Google) để xác nhận:',
                    style: const TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  TextField(
                    controller: controller,
                    obscureText: obscure,
                    enabled: !isSubmitting,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      isDense: true,
                      hintText: 'Password / DELETE',
                      errorText: localError,
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscure ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () =>
                            setModalState(() => obscure = !obscure),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  child: Text(l10n?.cancel ?? 'Hủy'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: errorColor),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final input = controller.text.trim();
                          if (input.isEmpty) {
                            setModalState(() {
                              localError = l10n?.deleteAccountConfirmRequired ??
                                  AppL10n.current.deleteAccountConfirmRequired;
                            });
                            return;
                          }

                          setModalState(() {
                            isSubmitting = true;
                            localError = null;
                          });

                          final auth = context.read<AuthProvider>();
                          final isKeyword = input.toUpperCase() == 'DELETE';
                          final ok = await auth.deleteAccount(
                            password: isKeyword ? null : input,
                            confirmText: isKeyword ? 'DELETE' : null,
                          );

                          if (!dialogContext.mounted) return;
                          if (ok) {
                            Navigator.of(dialogContext).pop(true);
                          } else {
                            setModalState(() {
                              isSubmitting = false;
                              localError =
                                  auth.errorMessage ??
                                      (l10n?.deleteAccountFailed ??
                                          AppL10n.current.deleteAccountFailed);
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          l10n?.delete ?? 'Xóa',
                          style: const TextStyle(color: Colors.white),
                        ),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
    if (deleted != true || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n?.deleteAccountSuccess ?? 'Tài khoản của bạn đã được xóa.',
        ),
        backgroundColor: primaryColor,
      ),
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showLanguageModal(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageProvider = context.read<LanguageProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (modalContext) {
        final isVi = languageProvider.isVietnamese;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: Text(
                    l10n?.selectLanguage ?? 'Chọn ngôn ngữ',
                    style: GoogleFonts.interTight(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),
                ListTile(
                  leading: const Text('🇻🇳', style: TextStyle(fontSize: 26.0)),
                  title: Text(
                    l10n?.vietnamese ?? 'Tiếng Việt',
                    style: GoogleFonts.inter(
                      fontSize: 16.0,
                      fontWeight: isVi ? FontWeight.w600 : FontWeight.w400,
                      color: isVi ? primaryColor : primaryText,
                    ),
                  ),
                  trailing: isVi
                      ? const Icon(Icons.check_circle, color: primaryColor)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  tileColor: isVi ? primaryBackground : Colors.transparent,
                  onTap: () {
                    languageProvider.setLocale(const Locale('vi'));
                    Navigator.pop(modalContext);
                  },
                ),
                const SizedBox(height: 8.0),
                ListTile(
                  leading: const Text('🇬🇧', style: TextStyle(fontSize: 26.0)),
                  title: Text(
                    l10n?.english ?? 'English',
                    style: GoogleFonts.inter(
                      fontSize: 16.0,
                      fontWeight: !isVi ? FontWeight.w600 : FontWeight.w400,
                      color: !isVi ? primaryColor : primaryText,
                    ),
                  ),
                  trailing: !isVi
                      ? const Icon(Icons.check_circle, color: primaryColor)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  tileColor: !isVi ? primaryBackground : Colors.transparent,
                  onTap: () {
                    languageProvider.setLocale(const Locale('en'));
                    Navigator.pop(modalContext);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Hàm trợ giúp tạo một hàng trong Cài đặt
  Widget _buildSettingsItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Color? iconColor,
    Color? titleColor,
    bool showArrow = false,
    VoidCallback? onTap,
  }) {
    final Color itemIconColor = iconColor ?? primaryColor;
    final Color itemTitleColor = titleColor ?? primaryText;

    Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: itemIconColor, size: 24.0),
              const SizedBox(width: 16.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w500,
                      color: itemTitleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2.0),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.6,
                      child: Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 12.0,
                          color: secondaryText,
                        ),
                        softWrap: true,
                      ),
                    ),
                  ]
                ],
              ),
            ],
          ),
          if (showArrow)
            const Icon(Icons.chevron_right, color: secondaryText, size: 24.0),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        child: content,
      );
    }
    return content;
  }

  // Hàm trợ giúp tạo đường kẻ phân cách
  Widget _buildDivider() {
    return const Divider(
      height: 1.0,
      thickness: 1.0,
      indent: 16.0,
      endIndent: 16.0,
      color: alternateBorder,
    );
  }
}