import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/l10n_helper.dart';

// --- Định nghĩa màu sắc (trích xuất từ theme) ---
const Color kColorBackground = Color(0xFFFFFBEB);
const Color kColorCard = Color(0xFFFFFFFF);
const Color kColorPrimary = Color(0xFF9A3412); // Màu xanh lá chính
const Color kColorPrimaryText = Color(0xFF0F172A);
const Color kColorSecondaryText = Color(0xFF475569);
const Color kColorBorder = Color(0xFFF2E6E2);
const Color kColorInfo = Colors.white; // Màu chữ trắng
const Color kColorOverlay = Color(0x4D000000); // Lớp phủ đen 30%

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: kColorBackground,
        appBar: _buildAppBar(context),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24.0),
                _buildHeaderImage(context),
                const SizedBox(height: 32.0),
                _buildOurStorySection(context),
                const SizedBox(height: 32.0),
                _buildOurValuesSection(context),
                const SizedBox(height: 32.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- CÁC HÀM XÂY DỰNG UI ---

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: kColorBackground,
      automaticallyImplyLeading: false,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: kColorPrimaryText),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        context.l10n.aboutUs,
        style: GoogleFonts.interTight(
          color: kColorPrimaryText,
          fontWeight: FontWeight.w600,
          fontSize: 32.0, // headlineLarge
        ),
      ),
    );
  }

  // Header Image
  Widget _buildHeaderImage(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: kColorSecondaryText, // Màu nền lót
          image: const DecorationImage(
            fit: BoxFit.cover,
            // Sửa lỗi: Dùng placeholder hợp lệ
            image: NetworkImage(
              'https://placehold.co/800x400/568C4C/FFFFFF.png?text=Cooking+Recipes',
            ),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: kColorOverlay, // Lớp phủ đen 30%
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.aboutUs,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.interTight(
                    color: kColorInfo,
                    fontSize: 38.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    l10n.aboutSubtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: kColorInfo,
                      fontSize: 16.0, // bodyLarge
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Phần "Our Story"
  Widget _buildOurStorySection(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.ourStoryTitle,
            style: GoogleFonts.interTight(
              color: kColorPrimaryText,
              fontSize: 28.0, // headlineMedium
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24.0),
          Text(
            l10n.ourStoryP1,
            style: GoogleFonts.inter(
              color: kColorPrimaryText,
              fontSize: 16.0, // bodyLarge
              height: 1.5, // line-height
            ),
          ),
          const SizedBox(height: 16.0),
          Text(
            l10n.ourStoryP2,
            style: GoogleFonts.inter(
              color: kColorPrimaryText,
              fontSize: 16.0,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Phần "Our Values"
  Widget _buildOurValuesSection(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.ourValuesTitle,
            style: GoogleFonts.interTight(
              color: kColorPrimaryText,
              fontSize: 28.0, // headlineMedium
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24.0),
          _buildValueItem(
            icon: Icons.lightbulb_outlined,
            title: l10n.valueInnovationTitle,
            subtitle: l10n.valueInnovationDesc,
          ),
          const SizedBox(height: 16.0),
          _buildValueItem(
            icon: Icons.favorite_outlined,
            title: l10n.valueCustomerTitle,
            subtitle: l10n.valueCustomerDesc,
          ),
          const SizedBox(height: 16.0),
          _buildValueItem(
            icon: Icons.groups_outlined,
            title: l10n.valueCollabTitle,
            subtitle: l10n.valueCollabDesc,
          ),
        ],
      ),
    );
  }

  // Hàm trợ giúp cho một mục "Value"
  Widget _buildValueItem(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: kColorPrimary,
            shape: BoxShape.circle,
          ),
          child: Align(
            alignment: Alignment.center,
            child: Icon(icon, color: kColorInfo, size: 24),
          ),
        ),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.interTight(
                  color: kColorPrimaryText,
                  fontWeight: FontWeight.w600,
                  fontSize: 18.0, // titleMedium
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  color: kColorSecondaryText,
                  fontSize: 14.0, // bodyMedium
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}