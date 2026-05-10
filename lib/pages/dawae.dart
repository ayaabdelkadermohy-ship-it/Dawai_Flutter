import 'package:Dawai/pages/alarm.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:Dawai/pages/home.dart';
import 'package:Dawai/pages/favorite.dart';
import 'package:Dawai/pages/history.dart';
import 'package:Dawai/pages/alarm.dart';

class dawae extends StatefulWidget {
  const dawae({super.key});

  @override
  State<dawae> createState() => _dawaeState();
}

class _dawaeState extends State<dawae> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    const home(),
    const favorite(),
    const history(),
    const alarm(),
  ];



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
        body: _pages[_currentIndex],

        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex, // لإظهار أي أيقونة هي النشطة حالياً
          onTap: (index) {
            setState(() {
              _currentIndex = index; // تغيير الصفحة عند الضغط
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xff134E5E),
          unselectedItemColor: Colors.grey,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          iconSize: 40,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined,), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_border,color: Colors.redAccent), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.medication_outlined), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.alarm), label: ''),
          ],
        ),
    );
  }
}
