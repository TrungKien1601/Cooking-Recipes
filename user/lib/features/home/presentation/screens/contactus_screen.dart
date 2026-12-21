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
const Color kColorError = Color(0xFFDC2626);
const Color kColorInfo = Colors.white; // Màu chữ của nút

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _messageController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  // Hàm xử lý khi nhấn nút Gửi
  void _submitForm() {
    // Kiểm tra xem form có hợp lệ không
    if (_formKey.currentState!.validate()) {
      // Nếu hợp lệ, xử lý logic
      print('Form submitted!');
      print('Name: ${_nameController.text}');
      print('Email: ${_emailController.text}');
      print('Message: ${_messageController.text}');
      
      // TODO: Thêm logic gửi email hoặc lưu vào database

      // Hiển thị thông báo thành công
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.messageSentSuccess),
          backgroundColor: kColorPrimary,
        ),
      );

      // Xóa nội dung các ô
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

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
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32.0),
                  _buildContactForm(),
                ],
              ),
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
        context.l10n.contactUs,
        style: GoogleFonts.interTight(
          color: kColorPrimaryText,
          fontWeight: FontWeight.w600,
          fontSize: 22.0, // headlineMedium
        ),
      ),
    );
  }

  // Tiêu đề và mô tả
  Widget _buildHeader() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.contactHeadline,
          style: GoogleFonts.interTight(
            color: kColorPrimaryText,
            fontSize: 28.0, // headlineMedium
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          l10n.contactIntro,
          style: GoogleFonts.inter(
            color: kColorSecondaryText,
            fontSize: 16.0, // bodyLarge
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // Form nhập liệu
  Widget _buildContactForm() {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.contactFormTitle,
            style: GoogleFonts.interTight(
              color: kColorPrimaryText,
              fontSize: 28.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24.0),
          _buildTextField(
            controller: _nameController,
            label: l10n.yourNameLabel,
            hint: l10n.yourNameHint,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.yourNameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16.0),
          _buildTextField(
            controller: _emailController,
            label: l10n.yourEmailLabel,
            hint: l10n.yourEmailHint,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.yourEmailRequired;
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return l10n.yourEmailInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: 16.0),
          _buildTextField(
            controller: _messageController,
            label: l10n.yourMessageLabel,
            hint: l10n.yourMessageHint,
            minLines: 5,
            maxLines: 8,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.yourMessageRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 24.0),
          ElevatedButton(
            onPressed: _submitForm,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50.0),
              backgroundColor: kColorPrimary,
              foregroundColor: kColorInfo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
            ),
            child: Text(
              l10n.sendMessageBtn,
              style: GoogleFonts.interTight(
                fontWeight: FontWeight.w600,
                fontSize: 16.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Hàm trợ giúp tạo các trường nhập liệu
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int minLines = 1,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            GoogleFonts.inter(color: kColorSecondaryText, fontSize: 14.0),
        hintText: hint,
        hintStyle:
            GoogleFonts.inter(color: kColorSecondaryText, fontSize: 16.0),
        filled: true,
        fillColor: kColorCard,
        contentPadding: const EdgeInsets.all(16.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: kColorBorder, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: kColorBorder, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: kColorPrimary, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: kColorError, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: kColorError, width: 2.0),
        ),
      ),
      style: GoogleFonts.inter(color: kColorPrimaryText, fontSize: 16.0),
      cursorColor: kColorPrimary,
      validator: validator,
    );
  }
}