import 'package:Dawai/pages/dawae.dart';
import 'package:Dawai/pages/SignUp.dart';
import 'package:Dawai/pages/forgot_password_screens.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isObscure = true;
  bool _isLoading = false;

  // رابط الباك آند الأساسي
  final String baseUrl = "https://dawai-backend-production-546b.up.railway.app";

  // دالة تسجيل الدخول اليدوي
  Future<void> loginToApi() async {
    final String targetEmail = emailController.text.trim();
    final String targetPassword = passwordController.text;

    if (targetEmail.isEmpty || targetPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("برجاء إدخال كافة البيانات"), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": targetEmail,
          "password": targetPassword,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();

        // حفظ الـ user_id القادم من الباك آند
        if (responseData.containsKey('user_id')) {
          String userId = responseData['user_id'].toString();
          await prefs.setString('userId', userId);
          print("تم حفظ الـ ID بنجاح: $userId");
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("تم تسجيل الدخول بنجاح"), backgroundColor: Colors.green),
          );
          // الانتقال للصفحة الرئيسية
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const dawae()));
        }
      } else {
        final errorData = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorData['message'] ?? "خطأ في البيانات"), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("فشل الاتصال بالسيرفر: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset('assets/top.png', width: double.infinity, fit: BoxFit.cover),
            const SizedBox(height: 10),
            Text(
              'مرحباً بك ',
              style: GoogleFonts.lalezar(
                textStyle: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xff134E5E)),
              ),
            ),
            const SizedBox(height: 10),
            Image.asset('assets/welcome.png', height: 150),
            const SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: emailController,
                textAlign: TextAlign.right,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'البريد الالكتروني',
                  prefixIcon: const Icon(Icons.email, color: Color(0xff134E5E)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    controller: passwordController,
                    obscureText: _isObscure,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      hintText: 'كلمة السر',
                      prefixIcon: const Icon(Icons.lock, color: Color(0xff134E5E)),
                      suffixIcon: IconButton(
                        icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _isObscure = !_isObscure),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ForgotPasswordPage()),
                      );
                    },
                    child: const Text(
                      "هل نسيت كلمة السر؟",
                      style: TextStyle(color: Color(0xff134E5E), fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // زر سجل دخول
            GestureDetector(
              onTap: _isLoading ? null : () => loginToApi(),
              child: Container(
                height: 60,
                width: 280,
                decoration: BoxDecoration(
                  color: const Color(0xff134E5E),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    'سجل دخول',
                    style: GoogleFonts.lalezar(textStyle: const TextStyle(fontSize: 25, color: Colors.white)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignUp())),
                  child: const Text("انشئ حساب الآن", style: TextStyle(color: Color(0xff134E5E), fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                const Text(" ليس لديك حساب؟ "),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}