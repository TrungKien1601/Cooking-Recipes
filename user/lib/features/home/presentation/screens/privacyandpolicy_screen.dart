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
const Color kColorInfo = Colors.white;

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: kColorBackground,
        // SỬA ĐỔI: Thêm AppBar thật, xóa nút 'Back' khỏi body
        appBar: _buildAppBar(context),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tiêu đề và ngày cập nhật (từ code gốc)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Text(
                      context.l10n.privacyPolicy,
                      style: GoogleFonts.interTight(
                        color: kColorPrimaryText,
                        fontSize: 28.0, // displaySmall
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 32.0),
                    child: Text(
                      context.l10n.privacyLastUpdated,
                      style: GoogleFonts.inter(
                        color: kColorSecondaryText,
                        fontSize: 14.0, // labelMedium
                      ),
                    ),
                  ),

                  // Thẻ nội dung
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: kColorCard,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0), // Đổi từ 16
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSection(
                            title: context.l10n.privacyS1Title,
                            body: context.l10n.privacyS1Body,
                          ),
                          _buildSection(
                            title: context.l10n.privacyS2Title,
                            body: context.l10n.privacyS2Body,
                          ),
                          _buildSection(
                            title: context.l10n.privacyS3Title,
                            body: context.l10n.privacyS3Body,
                          ),
                          _buildSection(
                            title: context.l10n.privacyS4Title,
                            body: context.l10n.privacyS4Body,
                          ),
                          _buildSection(
                            title: context.l10n.privacyS5Title,
                            body: context.l10n.privacyS5Body,
                          ),
                          _buildSection(
                            title: context.l10n.privacyS6Title,
                            body: context.l10n.privacyS6Body,
                          ),
                          _buildSection(
                            title: context.l10n.privacyS7Title,
                            body: context.l10n.privacyS7Body,
                          ),
                          _buildSection(
                            title: context.l10n.privacyS8Title,
                            body: context.l10n.privacyS8Body,
                          ),
                          // Phần Contact Us (có style khác)
                          _buildContactSection(context),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32.0), // Đệm dưới cùng
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Hàm xây dựng AppBar
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: kColorBackground,
      automaticallyImplyLeading: false,
      elevation: 0,
      centerTitle: false,
      // Nút Back
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: kColorPrimaryText),
        onPressed: () => Navigator.of(context).pop(),
      ),
      // Bỏ title trong AppBar vì nó đã có trong body
    );
  }

  // Hàm trợ giúp để tạo một Mục (Section)
  Widget _buildSection({
    required String title,
    required String body,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.interTight(
              color: kColorPrimaryText,
              fontWeight: FontWeight.w600,
              fontSize: 24.0, // headlineSmall
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            body, // Dùng văn bản (text) đầy đủ hơn
            style: GoogleFonts.inter(
              color: kColorSecondaryText,
              fontSize: 14.0, // bodyMedium
              height: 1.5, // Dãn dòng
            ),
          ),
        ],
      ),
    );
  }

  // Hàm riêng cho phần "Contact Us"
  Widget _buildContactSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: kColorBorder, height: 1.0, thickness: 1.0),
        const SizedBox(height: 24.0),
        Text(
          context.l10n.contactUs,
          style: GoogleFonts.interTight(
            color: kColorPrimaryText,
            fontWeight: FontWeight.w600,
            fontSize: 24.0, // headlineSmall
          ),
        ),
        const SizedBox(height: 12.0),
        Text(
          context.l10n.privacyContactIntro,
          style: GoogleFonts.inter(
            color: kColorSecondaryText,
            fontSize: 14.0, // bodyMedium
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16.0),
        _buildContactRow(
            icon: Icons.email_outlined, text: 'support@cookingrecipes.app'),
        const SizedBox(height: 8.0),
        _buildContactRow(
            icon: Icons.phone_outlined, text: '+1 (555) 123-4567'),
        const SizedBox(height: 8.0),
        _buildContactRow(
            icon: Icons.location_on_outlined,
            text: '123 Privacy Street, Data City, USA'),
      ],
    );
  }

  // Hàm trợ giúp cho một hàng liên hệ
  Widget _buildContactRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, color: kColorPrimary, size: 20),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(
              color: kColorPrimary, // Màu xanh lá
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}