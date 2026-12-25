import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/services/auth_service.dart';
import 'otp_screen.dart'; 

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late TextEditingController _emailController;
  late FocusNode _emailFocusNode;
  bool _isLoading = false;
  
  // Khởi tạo Service (Singleton)
  final AuthService _authService = AuthService();

  // Định nghĩa màu sắc
  final Color primaryBackgroundColor = const Color(0xFFFFFBEB);
  final Color primaryTextColor = const Color(0xFF0F172A);
  final Color secondaryTextColor = const Color(0xFF606A85);
  final Color textFieldBorderColor = const Color(0xFFE5E7EB);
  final Color focusedBorderColor = const Color(0xFF6F61EF);
  final Color errorBorderColor = const Color(0xFFDC2626);
  final Color buttonColor = const Color(0xFF9A3412);
  final Color whiteColor = Colors.white;
  
  // --- HÀM XỬ LÝ GỬI LINK ---
  Future<void> _handleSendLink() async {
    String email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.emailRequired)),
      );
      return;
    }

    setState(() => _isLoading = true);

    // 🔥 SỬA QUAN TRỌNG: Gọi hàm sendOtp với type là 'forgot'
    // Thay vì gọi authService.forgotPassword(email) không tồn tại
    bool success = await _authService.sendOtp(
      email: email, 
      type: 'forgot'
    );

    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.otpSentEmail),
          backgroundColor: Colors.green,
        ),
      );
      
      // Chuyển sang OTP Screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OtpScreen(
            email: email,
            isForgotPassword: true, // Báo hiệu luồng quên mật khẩu
          ),
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.sendOtpFailed),
          backgroundColor: Colors.red.shade400,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _emailFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryBackgroundColor,
      appBar: AppBar(
        backgroundColor: primaryBackgroundColor,
        automaticallyImplyLeading: false,
        elevation: 0.0,
        leadingWidth: 64.0,
        titleSpacing: 4.0,
        leading: Center(
          child: Container(
            margin: const EdgeInsets.only(left: 16.0),
            decoration: BoxDecoration(
              color: whiteColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios_new,
                  color: primaryTextColor, size: 18.0),
              tooltip: context.l10n.back,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
        title: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Text(
            context.l10n.back,
            style: GoogleFonts.outfit(
                color: primaryTextColor,
                fontSize: 16.0,
                fontWeight: FontWeight.w600),
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 570.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 0.0, 0.0, 0.0),
                  child: Text(
                    context.l10n.forgotPasswordTitle,
                    style: GoogleFonts.outfit(color: primaryTextColor, fontSize: 24.0, fontWeight: FontWeight.w500),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 4.0),
                  child: Text(
                    context.l10n.forgotPasswordSubtitle,
                    style: GoogleFonts.plusJakartaSans(color: secondaryTextColor, fontSize: 14.0, fontWeight: FontWeight.w500),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 0.0),
                  child: TextFormField(
                    controller: _emailController,
                    focusNode: _emailFocusNode,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: context.l10n.emailAddressLabel,
                      labelStyle: GoogleFonts.plusJakartaSans(color: secondaryTextColor, fontSize: 14.0, fontWeight: FontWeight.w500),
                      hintText: context.l10n.enterEmailHint,
                      hintStyle: GoogleFonts.plusJakartaSans(color: secondaryTextColor, fontSize: 14.0, fontWeight: FontWeight.w500),
                      filled: true,
                      fillColor: whiteColor,
                      contentPadding: const EdgeInsets.all(24.0),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: textFieldBorderColor, width: 2.0),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: focusedBorderColor, width: 2.0),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    style: GoogleFonts.plusJakartaSans(color: primaryTextColor, fontSize: 14.0, fontWeight: FontWeight.w500),
                    cursorColor: focusedBorderColor,
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24.0),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSendLink,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        foregroundColor: whiteColor,
                        fixedSize: const Size(270.0, 50.0),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                      ),
                      child: _isLoading 
                        ? SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: whiteColor, strokeWidth: 2.5))
                        : Text(
                            context.l10n.sendCodeBtn,
                            style: GoogleFonts.plusJakartaSans(fontSize: 20.0, fontWeight: FontWeight.w500),
                          ),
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
}