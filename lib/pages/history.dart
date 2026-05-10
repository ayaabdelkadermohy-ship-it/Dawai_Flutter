import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:Dawai/pages/favorite_provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class history extends StatefulWidget {
  const history({super.key});

  @override
  State<history> createState() => _historyState();
}

class _historyState extends State<history> {
  final FlutterTts flutterTts = FlutterTts();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  bool _isLoading = true;

  final String serverUrl = "https://dawai-backend-production-546b.up.railway.app";

  @override
  void initState() {
    super.initState();
    // تحميل القديم من الموبايل فوراً لسرعة العرض
    _loadLocalHistory();
    // جلب الجديد من السيرفر وتحديث الذاكرة
    _fetchHistoryFromServer();
  }

  // تحميل من ذاكرة الموبايل
  Future<void> _loadLocalHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? localData = prefs.getString('local_history');

    if (localData != null) {
      List<dynamic> decodedData = json.decode(localData);
      if (mounted) {
        final provider = Provider.of<FavoriteProvider>(context, listen: false);
        provider.clearHistory();
        for (var item in decodedData) {
          provider.addToHistory(MedicationRecord(
            name: item['name'] ?? "غير معروف",
            reason: item['uses'] ?? "لا توجد تفاصيل",
            sideEffects: item['side_effects'] ?? "غير مسجلة",
            dateTime: item['date_time'] ?? "",
          ));
        }
        setState(() => _isLoading = false);
      }
    }
  }

  // حفظ في ذاكرة الموبايل
  Future<void> _saveHistoryLocally(List<MedicationRecord> historyList) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, String>> dataToSave = historyList.map((med) => {
      'name': med.name,
      'uses': med.reason,
      'side_effects': med.sideEffects,
      'date_time': med.dateTime,
    }).toList();

    await prefs.setString('local_history', json.encode(dataToSave));
  }

  // جلب من السيرفر
  Future<void> _fetchHistoryFromServer() async {
    if (!mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('userId');

      if (userId == null) {
        setState(() => _isLoading = false);
        return;
      }

      final response = await http.get(
        Uri.parse('$serverUrl/history?user_id=$userId'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        if (mounted) {
          final provider = Provider.of<FavoriteProvider>(context, listen: false);

          provider.clearHistory();
          for (var item in data) {
            provider.addToHistory(MedicationRecord(
              name: item['name'] ?? "غير معروف",
              reason: item['uses'] ?? "لا توجد تفاصيل",
              sideEffects: item['side_effects'] ?? "غير مسجلة",
              dateTime: item['date_time'] ?? "",
            ));
          }
          // حفظ النسخة الجديدة محلياً بعد جلبها من السيرفر
          _saveHistoryLocally(provider.history);
        }
      }
    } catch (e) {
      debugPrint("خطأ في السيرفر: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _speakMedication(MedicationRecord med) async {
    await flutterTts.setLanguage("ar");
    String text = "دواء ${med.name}. الاستعمال: ${med.reason}.";
    await flutterTts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FavoriteProvider>(context);
    // Reversed لعرض الأحدث فوق
    final allHistory = provider.history.reversed.toList();

    final filteredHistory = allHistory
        .where((med) => med.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xffF4F7F6),
      body: Column(
        children: [
          _buildCreativeHeader(context),
          Expanded(
            child: _isLoading && allHistory.isEmpty
                ? const Center(child: CircularProgressIndicator(color: Color(0xff134E5E)))
                : filteredHistory.isNotEmpty
                ? ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: filteredHistory.length,
              itemBuilder: (context, index) {
                final med = filteredHistory[index];
                bool isFav = provider.isExist(med);
                return _buildHistoryCard(med, isFav, provider);
              },
            )
                : _buildEmptyState(),
          ),
        ],
      ),
    );
  }

  // ... (بقية دوال الـ UI مثل _buildCreativeHeader و _buildHistoryCard تبقى كما هي في كودك الأصلي)
  // سأختصر الكود هنا لسهولة القراءة، تأكدي من إبقاء دوال التصميم كما هي لديكِ.

  Widget _buildCreativeHeader(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 230,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
            image: DecorationImage(image: AssetImage('assets/top.png'), fit: BoxFit.cover),
          ),
        ),
        Container(
          height: 230,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0xff134E5E).withOpacity(0.85), const Color(0xff134E5E).withOpacity(0.4)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 30),
                          onPressed: () => Navigator.pop(context)
                      ),
                      Text("سجل البحث", style: GoogleFonts.lalezar(fontSize: 45, color: Colors.white)),
                      const SizedBox(width: 50),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(25)),
                    child: TextField(
                      controller: _searchController,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      onChanged: (value) => setState(() => _searchQuery = value),
                      decoration: const InputDecoration(
                          hintText: "ابحث في السجل...",
                          hintStyle: TextStyle(fontSize: 20, color: Colors.grey),
                          prefixIcon: Icon(Icons.search, color: Color(0xff134E5E), size: 30),
                          border: InputBorder.none
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(MedicationRecord med, bool isFav, FavoriteProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
          ]
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Container(
          decoration: const BoxDecoration(border: Border(right: BorderSide(color: Color(0xff134E5E), width: 6))),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.grey),
                            onPressed: () => provider.toggleFavorite(med)
                        ),
                        IconButton(
                            icon: const Icon(Icons.volume_up_rounded, color: Color(0xff134E5E)),
                            onPressed: () => _speakMedication(med)
                        ),
                      ],
                    ),
                    Expanded(
                        child: Text(
                            med.name,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.lalezar(fontSize: 24, color: const Color(0xff134E5E))
                        )
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildInfoRow(Icons.description_outlined, "الاستعمال: ", med.reason),
                _buildInfoRow(Icons.warning_amber_rounded, "الآثار: ", med.sideEffects),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(med.dateTime, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text("$value :$title", textAlign: TextAlign.right, style: const TextStyle(fontSize: 16))),
          const SizedBox(width: 10),
          Icon(icon, size: 20, color: const Color(0xff134E5E)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 100, color: Colors.grey.withOpacity(0.4)),
          const SizedBox(height: 15),
          Text("سجل البحث فارغ", style: GoogleFonts.lalezar(fontSize: 28, color: Colors.grey.withOpacity(0.8))),
          const SizedBox(height: 5),
          Text("ابدأ بالبحث عن الأدوية لتظهر هنا", style: GoogleFonts.tajawal(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}