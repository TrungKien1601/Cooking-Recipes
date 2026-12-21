import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/services/auth_service.dart';
import 'login_screen.dart';
import 'reset_password_screen.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String? password;
  final String? fullName;
  final String? phone; 
  final bool isForgotPassword;

  const OtpScreen({
    super.key,
    required this.email,
    this.password,
    this.fullName,
    this.phone,
    this.isForgotPassword = false,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  // Khởi tạo Service 1 lần (Singleton)
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;

  // --- TIMER VARIABLES ---
  Timer? _timer;
  int _start = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void startTimer() {
    setState(() {
      _start = 60;
      _canResend = false;
    });

    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          setState(() {
            timer.cancel();
            _canResend = true;
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  String get _timerString {
    Duration duration = Duration(seconds: _start);
    String minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    String seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  // --- HÀM GỬI LẠI MÃ ---
  Future<void> _handleResendOtp() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.resendOtpSending)),
    );

    String type = widget.isForgotPassword ? 'forgot' : 'register';
    
    // Gọi qua instance _authService đã khai báo
    bool isSent = await _authService.sendOtp(email: widget.email, type: type);

    if (isSent) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.resendOtpSuccess),
          backgroundColor: Colors.green,
        ),
      );
      startTimer();
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.resendOtpFailed), backgroundColor: Colors.red),
      );
    }
  }

  // --- HÀM XỬ LÝ XÁC NHẬN ---
  void _handleVerify() async {
    String inputOtp = _otpController.text.trim();

    if (inputOtp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.otpRequired6Digits)),
      );
      return;
    }

    // CASE 1: QUÊN MẬT KHẨU
    if (widget.isForgotPassword) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResetPasswordScreen(
            email: widget.email,
            otpCode: inputOtp,
          ),
        ),
      );
      return;
    }

    // CASE 2: ĐĂNG KÝ MỚI
    setState(() => _isLoading = true);

    // 🔥 SỬA QUAN TRỌNG: Truyền Map thay vì tham số rời rạc
    // Backend/Service mới mong đợi key 'username' thay vì 'fullName'
    final result = await _authService.verifyAndRegister({
      'email': widget.email,
      'password': widget.password,
      'username': widget.fullName, 
      'phone': widget.phone,
      'otp': inputOtp,
    });

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.registerSuccessLogin),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? context.l10n.otpInvalidOrServerError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF9A3412);
    final String sentTo = widget.email;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isForgotPassword ? context.l10n.otpVerifyTitle : context.l10n.registerTitle),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Text(
                context.l10n.otpSentTo,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              
              Text(
                sentTo,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              
              const SizedBox(height: 10),

              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: "------",
                  counterText: "",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryColor, width: 2)),
                ),
              ),

              const SizedBox(height: 30),

              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _handleVerify,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        widget.isForgotPassword ? context.l10n.next : context.l10n.verifyAndRegisterBtn,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.l10n.noCodeReceived, style: GoogleFonts.inter(color: Colors.grey[600])),
                  _canResend
                      ? InkWell(
                          onTap: _handleResendOtp,
                          child: Text(
                            context.l10n.resendNow,
                            style: GoogleFonts.inter(color: primaryColor, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                          ),
                        )
                      : Text(
                          context.l10n.resendAfter(_timerString),
                          style: GoogleFonts.inter(color: Colors.grey[400], fontWeight: FontWeight.bold),
                        ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}