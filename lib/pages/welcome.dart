import 'package:Dawai/pages/Login.dart';
import 'package:Dawai/pages/SignUp.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class welcome extends StatelessWidget {
  const welcome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // أضفنا SingleChildScrollView هنا لجعل الصفحة قابلة للتمرير
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset('assets/top.png', width: double.infinity, fit: BoxFit.cover),
            const SizedBox(
              height: 10,
            ),
            Text(
              'مرحبا',
              style: GoogleFonts.lalezar(
                textStyle: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff134E5E),
                ),
              ),
            ),
            const SizedBox(height: 40,),
            Image.asset('assets/welcome.png'),
            const SizedBox(height: 90,),
            GestureDetector(
              onTap: (){
                Navigator.push(context, MaterialPageRoute(builder: (c)=> const SignUp()));
              },
              child: Container(
                height: 62,
                width: 280,
                decoration: BoxDecoration(
                    color: const Color(0xff134E5E),
                    borderRadius: BorderRadius.circular(10)
                ),
                child: Center(
                  child: Text(
                    'انشاء حساب',
                    style: GoogleFonts.langar(
                        textStyle: const TextStyle(fontSize: 30, color: Color(0xffFFFFFF))
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30,),
            GestureDetector(
              onTap: (){
                Navigator.push(context, MaterialPageRoute(builder: (c)=> const Login()));
              },
              child: Container(
                height: 62,
                width: 280,
                decoration: BoxDecoration(
                    color: const Color(0xffFFFFFF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xff134E5E)
                    )
                ),
                child: Center(
                  child: Text(
                    'تسجيل دخول',
                    style: GoogleFonts.langar(
                        textStyle: const TextStyle(fontSize: 30, color: Color(0xff134E5E))
                    ),
                  ),
                ),
              ),
            ),
            // أضفت مسافة بسيطة في الأسفل لضمان عدم التصاق العناصر بنهاية الشاشة عند التمرير
            const SizedBox(height: 20,),
          ],
        ),
      ),
    );
  }
}