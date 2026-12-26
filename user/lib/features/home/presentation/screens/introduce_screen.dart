import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/language_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/screens/login_screen.dart';

// --- Định nghĩa màu sắc ---
const Color kOnboardingBackground = Color(0xFFFFFFFF);
const Color kOnboardingPrimaryText = Color(0xFF1A1A1A);
const Color kOnboardingSecondaryText = Color(0xFF6B6B6B);
const Color kOnboardingButtonRed = Color(0xFF9A3412);
const Color kOnboardingButtonBorder = Color(0xFFE0E0E0);
const Color kOnboardingIconBg = Color(0xFFF0F0F0);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNextPressed() {
    if (_currentPage == 0) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _onLoginPressed();
    }
  }

  void _onLoginPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kOnboardingBackground,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentPage + 1) / 2,
              backgroundColor: kOnboardingButtonBorder,
              color: kOnboardingButtonRed,
              minHeight: 2.0,
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  _buildPage1(context),
                  _buildPage2(context),
                ],
              ),
            ),
            _buildBottomControls(context),
          ],
        ),
      ),
    );
  }

  // --- HÀM XÂY DỰNG CÁC PHẦN CỦA TRANG ---

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();
    final isVi = languageProvider.isVietnamese;

    return AppBar(
      backgroundColor: kOnboardingBackground,
      elevation: 0,
      title: Text(
        'CookingRecipes',
        style: GoogleFonts.interTight(
          color: kOnboardingPrimaryText,
          fontWeight: FontWeight.bold,
          fontSize: 22.0,
        ),
      ),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: InkWell(
            onTap: () => _showLanguageModal(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: kOnboardingIconBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: kOnboardingButtonBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isVi ? '🇻🇳' : '🇬🇧',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isVi ? 'VI' : 'EN',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kOnboardingPrimaryText,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_drop_down,
                    size: 18,
                    color: kOnboardingSecondaryText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
                    l10n?.selectLanguage ?? 'Chọn ngôn ngữ / Select Language',
                    style: GoogleFonts.interTight(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w600,
                      color: kOnboardingPrimaryText,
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
                      color: isVi ? kOnboardingButtonRed : kOnboardingPrimaryText,
                    ),
                  ),
                  trailing: isVi
                      ? const Icon(Icons.check_circle, color: kOnboardingButtonRed)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  tileColor: isVi ? const Color(0xFFFFF1EB) : Colors.transparent,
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
                      color: !isVi ? kOnboardingButtonRed : kOnboardingPrimaryText,
                    ),
                  ),
                  trailing: !isVi
                      ? const Icon(Icons.check_circle, color: kOnboardingButtonRed)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  tileColor: !isVi ? const Color(0xFFFFF1EB) : Colors.transparent,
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

  // Trang 1
  Widget _buildPage1(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String onboardingTitle1 = l10n?.onboardingTitle1 ?? 'Khám phá ẩm thực Việt Nam khắp các vùng miền';
    final String onboardingDesc1 = l10n?.onboardingDesc1 ?? 'Tìm, lưu những công thức ngon dành cho riêng bạn. '
        'Chia sẻ món ăn yêu thích với cộng đồng CookingRecipes.';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: Column(
        children: [
          _buildPage1Grid(),
          const SizedBox(height: 32.0),
          Text(
            onboardingTitle1,
            textAlign: TextAlign.center,
            style: GoogleFonts.interTight(
              color: kOnboardingPrimaryText,
              fontSize: 26.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            onboardingDesc1,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: kOnboardingSecondaryText,
              fontSize: 16.0,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Trang 2
  Widget _buildPage2(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String onboardingTitle2 = l10n?.onboardingTitle2 ?? 'Gợi ý những món ăn phù hợp với bạn';
    final String onboardingDesc2 = l10n?.onboardingDesc2 ?? 'Hãy đổi khẩu vị mỗi ngày với các đề xuất món ăn '
        'được cá nhân hóa dựa trên sở thích và thói quen của bạn.';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: Column(
        children: [
          _buildPage2Grid(),
          const SizedBox(height: 32.0),
          Text(
            onboardingTitle2,
            textAlign: TextAlign.center,
            style: GoogleFonts.interTight(
              color: kOnboardingPrimaryText,
              fontSize: 26.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            onboardingDesc2,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: kOnboardingSecondaryText,
              fontSize: 16.0,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Thanh điều hướng dưới cùng
  Widget _buildBottomControls(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String loginLabel = l10n?.login ?? 'Đăng nhập';
    final String nextLabel = l10n?.next ?? 'Tiếp tục';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          OutlinedButton(
            onPressed: _onLoginPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: kOnboardingButtonRed,
              side: const BorderSide(color: kOnboardingButtonBorder, width: 2.0),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50.0)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 48.0, vertical: 16.0),
            ),
            child: Text(
              loginLabel,
              style: GoogleFonts.inter(
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          ElevatedButton(
            onPressed: _onNextPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: kOnboardingButtonRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50.0)),
              padding: const EdgeInsets.symmetric(
                  horizontal: 48.0, vertical: 16.0),
              elevation: 2.0,
            ),
            child: Text(
              nextLabel,
              style: GoogleFonts.inter(
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- HÀM TRỢ GIÚP TẠO LƯỚI (GRID) ---

  Widget _buildImage(String pathOrUrl, {double height = 120.0}) {
    final bool isAsset = pathOrUrl.startsWith('assets/');
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.0),
      child: isAsset
          ? Image.asset(
              pathOrUrl,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: height,
                color: kOnboardingIconBg,
                child: const Icon(Icons.broken_image,
                    color: kOnboardingSecondaryText),
              ),
            )
          : Image.network(
              pathOrUrl,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: height,
                color: kOnboardingIconBg,
                child: const Icon(Icons.broken_image,
                    color: kOnboardingSecondaryText),
              ),
            ),
    );
  }
  
  Widget _buildPage1Grid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              _buildImage('assets/images/pho.jpg', height: 180),
              const SizedBox(height: 11),
              _buildImage('assets/images/goicuon.jpg', height: 120),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              _buildImage('assets/images/bunbo.jpg', height: 120),
              const SizedBox(height: 11),
              _buildImage('assets/images/nemnuong.jpg', height: 180),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              _buildImage('assets/images/bundau.jpg', height: 180),
              const SizedBox(height: 11),
              _buildImage('assets/images/banhxeo.jpg', height: 120),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPage2Grid() {
    Widget buildSocialLogo(
      String assetPath,
      Color bgColor, {
      double height = 120.0,
      double logoSize = 52.0,
    }) {
      return Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Center(
          child: Image.asset(
            assetPath,
            width: logoSize,
            height: logoSize,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.broken_image,
              color: kOnboardingSecondaryText,
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              _buildImage('assets/images/bunbo.jpg', height: 98),
              const SizedBox(height: 8),
              buildSocialLogo(
                'assets/images/social_tiktok.png',
                const Color(0xFFF3F4F6),
                height: 99,
                logoSize: 54,
              ),
              const SizedBox(height: 8),
              _buildImage('assets/images/goicuon.jpg', height: 98),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              buildSocialLogo(
                'assets/images/social_instagram.png',
                const Color(0xFFFDF2F8),
                height: 80,
                logoSize: 50,
              ),
              const SizedBox(height: 8),
              _buildImage('assets/images/pho.jpg', height: 135),
              const SizedBox(height: 8),
              buildSocialLogo(
                'assets/images/social_pinterest.png',
                const Color(0xFFFEF2F2),
                height: 80,
                logoSize: 48,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              _buildImage('assets/images/bundau.jpg', height: 180),
              const SizedBox(height: 11),
              buildSocialLogo(
                'assets/images/social_facebook.png',
                const Color(0xFFEFF6FF),
                height: 120,
                logoSize: 60,
              ),
            ],
          ),
        ),
      ],
    );
  }
}