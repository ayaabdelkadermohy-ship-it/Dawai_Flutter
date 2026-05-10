import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:Dawai/pages/favorite_provider.dart';
import 'history.dart';
import 'home.dart';

class favorite extends StatelessWidget {
  const favorite({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FavoriteProvider>(context);
    final favoriteItems = provider.favorites;

    return Scaffold(
      backgroundColor: const Color(0xffF4F7F6),
      body: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 230,
                width: double.infinity,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(60),
                    bottomRight: Radius.circular(60),
                  ),
                  image: DecorationImage(
                    image: AssetImage('assets/top.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(60),
                      bottomRight: Radius.circular(60),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xff134E5E).withOpacity(0.85),
                        const Color(0xff134E5E).withOpacity(0.4),
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.favorite, color: Colors.white, size: 50),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          "أدويتي المفضلة",
                          style: GoogleFonts.lalezar(
                            fontSize: 42,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, left: 10),
                  child: CircleAvatar(
                    backgroundColor: Colors.black12,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // 2. قائمة الأدوية
          Expanded(
            child: favoriteItems.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              itemCount: favoriteItems.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final med = favoriteItems[index];
                // تغليف الكارت بـ GestureDetector للضغط
                return GestureDetector(
                  onTap: () {
                    // الانتقال لصفحة النتائج عند الضغط
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ResultPage(
                          nameAR: med.name,
                          uses: med.reason, // في الهيستوري والبروفايدر uses مخزن في reason
                          sideEffects: med.sideEffects ?? "غير متوفرة",
                          scannedImage: null, // لا توجد صورة في المفضلة عادةً
                        ),
                      ),
                    );
                  },
                  child: _buildCreativeFavoriteCard(context, med, provider),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreativeFavoriteCard(BuildContext context, MedicationRecord med, FavoriteProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff134E5E).withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            border: Border(
              right: BorderSide(color: Color(0xff134E5E), width: 8),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.delete_forever_sharp, color: Colors.redAccent, size: 30),
                onPressed: () => provider.toggleFavorite(med),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      med.name,
                      style: GoogleFonts.lalezar(
                        fontSize: 24,
                        color: const Color(0xff134E5E),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      med.reason,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 15),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xff134E5E).withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.medication_liquid_outlined, color: Color(0xff134E5E), size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border_rounded, size: 100, color: Colors.grey.withOpacity(0.2)),
            const SizedBox(height: 20),
            Text(
              "قائمة المفضلات فارغة",
              style: GoogleFonts.lalezar(fontSize: 26, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "أضف الأدوية التي تهمك للوصول إليها بسرعة",
                style: TextStyle(color: Colors.grey, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}