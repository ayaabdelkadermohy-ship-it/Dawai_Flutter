import 'package:Dawai/pages/dawae.dart';
import 'package:Dawai/pages/home.dart';
import 'package:Dawai/pages/welcome.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 1. استيراد مكتبة البروفايدر
import 'package:Dawai/pages/favorite_provider.dart'; // 2. استيراد ملف البروفايدر الخاص بكِ
import 'package:Dawai/pages/Login.dart';
import 'package:Dawai/pages/onboarding_screen.dart';
void main() {
  runApp(
      ChangeNotifierProvider(
          create: (context) => FavoriteProvider(),
          child:
      const Dawai(),
      ),
  );
}

class Dawai extends StatelessWidget {
  const Dawai({super.key});

  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
      debugShowCheckedModeBanner: false,
      title:"دوائي",
      home: const OnboardingScreen(),
    );
  }
}
