import 'package:Dawai/pages/welcome.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home.dart';
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  // البيانات الخاصة بالشاشات التعريفية
  final List<Map<String, String>> onboardingData = [
    {
      "title": "مرحباً بك في دوائي",
      "description": "مساعدك الذكي للتعرف على الأدوية وفهم استخداماتها بكل سهولة.",
      "image": "assets/screen4.png",
    },
    {
      "title": "فحص بالذكاء الاصطناعي",
      "description": "بمجرد تصوير علبة الدواء، سيخبرك التطبيق بكافة التفاصيل والمعلومات الطبية عنها.",
      "image": "assets/screen2.png",
    },
    {
      "title": "سجل أدويتك",
      "description": "احتفظ بجميع الأدوية التي قمت بفحصها في سجل خاص للرجوع إليها في أي وقت.",
      "image": "assets/screen1.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // محتوى الصفحات
          PageView.builder(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: onboardingData.length,
            itemBuilder: (context, index) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // تم استبدال الأيقونة بصورة AssetImage داخل حاوية دائرية
                  Container(
                    height: 300,
                    width: double.infinity,
                    margin: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(
                      color: Color(0xffF1F3F4),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        onboardingData[index]["image"]!,
                        fit: BoxFit.cover,
                        // في حال لم يجد الصورة يعرض الأيقونة كبديل (Backup)
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Icon(
                              index == 0 ? Icons.medical_services : (index == 1 ? Icons.camera_alt : Icons.history),
                              size: 150,
                              color: const Color(0xff134E5E),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    onboardingData[index]["title"]!,
                    style: GoogleFonts.lalezar(fontSize: 35, color: const Color(0xff134E5E)),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      onboardingData[index]["description"]!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, color: Colors.grey, height: 1.5),
                    ),
                  ),
                ],
              );
            },
          ),

          // النقاط السفلية (Indicators) والزر
          Positioned(
            bottom: 50,
            left: 20,
            right: 20,
            child: Column(
              children: [
                // النقاط
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    onboardingData.length,
                        (index) => buildDot(index, context),
                  ),
                ),
                const SizedBox(height: 20),
                // زر التنقل
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentIndex == onboardingData.length - 1) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const welcome()),
                        );
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff134E5E),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Text(
                      _currentIndex == onboardingData.length - 1 ? "ابدأ الآن" : "التالي",
                      style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // زر تخطي (Skip)
          Positioned(
            top: 50,
            right: 20,
            child: TextButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const welcome()),
                );
              },
              child: const Text("تخطي", style: TextStyle(color: Color(0xff134E5E), fontSize: 20)),
            ),
          ),
        ],
      ),
    );
  }

  // ودجت النقطة
  Container buildDot(int index, BuildContext context) {
    return Container(
      height: 10,
      width: _currentIndex == index ? 25 : 10,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xff134E5E),
      ),
    );
  }
}