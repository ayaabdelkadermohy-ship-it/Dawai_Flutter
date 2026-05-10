import 'package:Dawai/pages/Login.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController name = TextEditingController();
  final TextEditingController age = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();

  final LocalAuthentication auth = LocalAuthentication();
  File? image;
  final ImagePicker picker = ImagePicker();

  bool isPasswordVisible = false;
  bool isLoading = false;

  Future<void> signUpToApi() async {
    setState(() {
      isLoading = true;
    });

    // تم تعديل الرابط بإضافة /signup
    const String apiUrl = "https://dawai-backend-production-546b.up.railway.app/register";

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name.text.trim(),
          "age": age.text.trim(),
          "email": email.text.trim(),
          "phone": phone.text.trim(),
          "password": password.text,
          "confirm_password": confirmPassword.text,
          // غالباً الباك إيند لا يحتاج confirmPassword، فقط password
        }),
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('تم إنشاء الحساب بنجاح ✅'),
                backgroundColor: Colors.green
            ),
          );

          Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (c) => const Login())
          );
        }
      } else {
        // فك تشفير رسالة الخطأ القادمة من السيرفر
        final errorData = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('فشل التسجيل: ${errorData['message'] ?? 'بيانات غير صحيحة'}'),
                backgroundColor: Colors.red
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('خطأ في الاتصال بالسيرفر: تأكد من تشغيل Ngrok'),
              backgroundColor: Colors.red
          ),
        );
      }
      print("Error: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void validateAndSignUp() {
    if (name.text.isEmpty || age.text.isEmpty || email.text.isEmpty ||
        phone.text.isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك ادخل كل البيانات'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (password.text != confirmPassword.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('كلمة السر غير متطابقة!'), backgroundColor: Colors.red),
      );
      return;
    }

    signUpToApi();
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
              'انشاء حساب',
              style: GoogleFonts.lalezar(
                textStyle: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xff134E5E)),
              ),
            ),
            const SizedBox(height: 20),
            buildTextField(name, 'الاسم', Icons.person, false),
            const SizedBox(height: 10),
            buildTextField(age, 'السن', Icons.cake, false, inputType: TextInputType.number),
            const SizedBox(height: 10),
            buildTextField(email, 'البريد الإلكتروني', Icons.email, false, inputType: TextInputType.emailAddress),
            const SizedBox(height: 10),
            buildTextField(phone, 'الهاتف', Icons.phone, false, inputType: TextInputType.phone),
            const SizedBox(height: 10),
            // حقل كلمة السر مع أيقونة العين
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: password,
                obscureText: !isPasswordVisible,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: 'كلمة السر',
                  prefixIcon: const Icon(Icons.lock, color: Color(0xff134E5E)),
                  suffixIcon: IconButton(
                    icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Color(0xff134E5E), width: 2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Color(0xff134E5E), width: 2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            buildTextField(confirmPassword, 'تأكيد كلمة السر', Icons.lock_reset, true),
            const SizedBox(height: 25),
            GestureDetector(
              onTap: isLoading ? null : validateAndSignUp,
              child: Container(
                height: 60, width: 280,
                decoration: BoxDecoration(
                    color: const Color(0xff134E5E),
                    borderRadius: BorderRadius.circular(10)
                ),
                child: Center(
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text('انشاء حساب',
                      style: GoogleFonts.lalezar(
                          textStyle: const TextStyle(fontSize: 25, color: Colors.white)
                      )
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const Login())),
              child: const Text("لديك حساب؟ تسجيل الدخول",
                  style: TextStyle(color: Color(0xff134E5E), fontSize: 18, fontWeight: FontWeight.bold)
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(TextEditingController controller, String hint, IconData icon, bool isPassword, {TextInputType inputType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: inputType,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xff134E5E)),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xff134E5E), width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xff134E5E), width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}