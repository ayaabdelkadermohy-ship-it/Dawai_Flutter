import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'Login.dart';

// الرابط الموحد للباك إيند
const String baseUrl = "https://dawai-backend-production-546b.up.railway.app";

// دالة مساعدة لتصميم الحقول بشكل احترافي
InputDecoration customInputDecoration(String hint, IconData icon) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.tajawal(fontSize: 18, color: Colors.grey),
    prefixIcon: Icon(icon, color: const Color(0xff134E5E)),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: Colors.grey.shade200),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Color(0xff134E5E), width: 2),
    ),
  );
}

// --- 1. صفحة إدخال البريد الإلكتروني ---
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> verifyEmail() async {
    if (emailController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/forgot-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": emailController.text.trim()}),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.push(context, MaterialPageRoute(
            builder: (context) => OTPVerificationPage(email: emailController.text.trim()),
          ));
        }
      } else {
        _showSnackBar("هذا البريد غير مسجل لدينا", Colors.red);
      }
    } catch (e) {
      _showSnackBar("خطأ في الاتصال بالسيرفر", Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg, style: GoogleFonts.tajawal()), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F7F6),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xff134E5E),
        title: Text("استعادة الحساب", style: GoogleFonts.lalezar(fontSize: 35, color: const Color(0xffFFFFFF))),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.mark_email_read_outlined, size: 100, color: Color(0xff134E5E)),
            const SizedBox(height: 30),
            Text("نسيت كلمة السر؟", style: GoogleFonts.lalezar(fontSize: 32, color: const Color(0xff134E5E))),
            const SizedBox(height: 10),
            Text("أدخل بريدك الإلكتروني المسجل وسنرسل لك رمز تحقق لتغيير كلمة السر",
                textAlign: TextAlign.center, style: GoogleFonts.tajawal(fontSize: 18, color: Colors.grey.shade700)),
            const SizedBox(height: 40),
            TextField(
              controller: emailController,
              textAlign: TextAlign.right,
              keyboardType: TextInputType.emailAddress,
              decoration: customInputDecoration("البريد الإلكتروني", Icons.email),
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator(color: Color(0xff134E5E))
                : ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff134E5E),
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 5,
              ),
              onPressed: verifyEmail,
              child: Text("إرسال الرمز", style: GoogleFonts.lalezar(fontSize: 24, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 2. صفحة إدخال رمز التحقق OTP ---
class OTPVerificationPage extends StatefulWidget {
  final String email;
  const OTPVerificationPage({super.key, required this.email});

  @override
  State<OTPVerificationPage> createState() => _OTPVerificationPageState();
}

class _OTPVerificationPageState extends State<OTPVerificationPage> {
  final TextEditingController otpController = TextEditingController();
  bool _isLoading = false;

  Future<void> verifyOTP() async {
    if (otpController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/verify-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": widget.email, "otp": otpController.text.trim()}),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          // نقوم بتمرير الـ OTP للصفحة التالية لاستخدامه في الطلب الأخير
          Navigator.push(context, MaterialPageRoute(
            builder: (context) => ResetPasswordPage(
              email: widget.email,
              otp: otpController.text.trim(),
            ),
          ));
        }
      } else {
        _showSnackBar("رمز التحقق غير صحيح، حاول مرة أخرى", Colors.red);
      }
    } catch (e) {
      _showSnackBar("خطأ في الاتصال", Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg, style: GoogleFonts.tajawal()), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F7F6),
      appBar: AppBar(elevation: 0, backgroundColor: const Color(0xff134E5E), title: Text("التحقق من الرمز", style: GoogleFonts.lalezar(fontSize: 28)), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.security_outlined, size: 100, color: Color(0xff134E5E)),
            const SizedBox(height: 30),
            Text("رمز التحقق", style: GoogleFonts.lalezar(fontSize: 32, color: const Color(0xff134E5E))),
            const SizedBox(height: 10),
            Text("برجاء إدخال الرمز المكون من 6 أرقام والذي تم إرساله إلى بريدك الإلكتروني:\n${widget.email}",
                textAlign: TextAlign.center, style: GoogleFonts.tajawal(fontSize: 18, color: Colors.grey.shade700)),
            const SizedBox(height: 40),
            TextField(
              controller: otpController,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 10),
              decoration: customInputDecoration("000000", Icons.lock_clock),
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator(color: Color(0xff134E5E))
                : ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff134E5E),
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: verifyOTP,
              child: Text("تأكيد الرمز", style: GoogleFonts.lalezar(fontSize: 24, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3. صفحة تعيين كلمة السر الجديدة ---
class ResetPasswordPage extends StatefulWidget {
  final String email;
  final String otp; // أضفنا متغير لاستقبال الـ OTP
  const ResetPasswordPage({super.key, required this.email, required this.otp});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _isObscure = true;

  Future<void> updatePassword() async {
    if (newPasswordController.text.length < 6) {
      _showSnackBar("كلمة السر ضعيفة، يجب أن تكون 6 خانات على الأقل", Colors.orange);
      return;
    }
    if (newPasswordController.text != confirmPasswordController.text) {
      _showSnackBar("كلمات السر غير متطابقة", Colors.red);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/reset-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": widget.email,
          "otp": widget.otp,
          "newPassword": newPasswordController.text,
          "confirmPassword": confirmPasswordController.text // أضفنا حقل تأكيد كلمة السر للباك آند
        }),
      );

      if (response.statusCode == 200) {
        _showSnackBar("تم تحديث كلمة السر بنجاح", Colors.green);
        if (mounted) {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const Login()), (route) => false);
        }
      } else {
        _showSnackBar("حدث خطأ أثناء التحديث، حاول لاحقاً", Colors.red);
      }
    } catch (e) {
      _showSnackBar("فشل الاتصال بالسيرفر", Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg, style: GoogleFonts.tajawal()), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F7F6),
      appBar: AppBar(elevation: 0, backgroundColor: const Color(0xff134E5E), title: Text("تعيين كلمة السر", style: GoogleFonts.lalezar(fontSize: 28)), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.lock_reset_rounded, size: 100, color: Color(0xff134E5E)),
            const SizedBox(height: 30),
            Text("كلمة سر جديدة", style: GoogleFonts.lalezar(fontSize: 32, color: const Color(0xff134E5E))),
            const SizedBox(height: 10),
            Text("قم بإنشاء كلمة سر قوية وسهلة التذكر لحماية حسابك", textAlign: TextAlign.center, style: GoogleFonts.tajawal(fontSize: 18, color: Colors.grey.shade700)),
            const SizedBox(height: 40),
            TextField(
              controller: newPasswordController,
              textAlign: TextAlign.right,
              obscureText: _isObscure,
              decoration: customInputDecoration("كلمة السر الجديدة", Icons.lock).copyWith(
                suffixIcon: IconButton(icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _isObscure = !_isObscure)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: confirmPasswordController,
              textAlign: TextAlign.right,
              obscureText: _isObscure,
              decoration: customInputDecoration("تأكيد كلمة السر", Icons.check_circle_outline),
            ),
            const SizedBox(height: 40),
            _isLoading
                ? const CircularProgressIndicator(color: Color(0xff134E5E))
                : ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff134E5E),
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: updatePassword,
              child: Text("حفظ كلمة السر الجديدة", style: GoogleFonts.lalezar(fontSize: 24, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}