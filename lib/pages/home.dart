import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

import 'favorite_provider.dart';
import 'chatbot.dart';
import 'Login.dart';

class home extends StatefulWidget {
  const home({super.key});

  @override
  State<home> createState() => _homeState();
}

class _homeState extends State<home> {
  final TextEditingController _searchController = TextEditingController();
  final FlutterTts flutterTts = FlutterTts();
  final LayerLink _layerLink = LayerLink();
  bool _isLoading = false;
  File? image;

  final String serverUrl = "https://dawai-backend-production-546b.up.railway.app";

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
      );
    }
  }

  void _handleResponse(http.Response response, File? processedImage) {
    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      String nameAR = data['Name_AR'] ?? "غير معروف";
      String uses = data['Uses'] ?? "لا توجد تفاصيل";
      String sideEffects = data['SideEffects'] ?? "غير مسجلة";

      final newRecord = MedicationRecord(
        name: nameAR,
        reason: uses,
        sideEffects: sideEffects,
        dateTime: "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} - ${DateTime.now().day}/${DateTime.now().month}",
      );

      Provider.of<FavoriteProvider>(context, listen: false).addToHistory(newRecord);

      setState(() {
        image = null;
        _searchController.clear();
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultPage(
            nameAR: nameAR,
            uses: uses,
            sideEffects: sideEffects,
            scannedImage: processedImage,
          ),
        ),
      );
    } else {
      _showError("عذراً، لم يتم العثور على بيانات لهذا الدواء");
    }
  }

  Future<void> uploadImageToAI(File imageFile) async {
    setState(() => _isLoading = true);
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$serverUrl/scan'));
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      _handleResponse(response, imageFile);
    } catch (e) {
      _showError("خطأ في الاتصال بالسيرفر");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> searchMedicine(String name) async {
    if (name.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      var response = await http.post(
        Uri.parse('$serverUrl/search'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"medicine_name": name}),
      );
      _handleResponse(response, null);
    } catch (e) {
      _showError("خطأ في الاتصال بالسيرفر");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<List<String>> _getSuggestions(String query) async {
    if (query.isEmpty) return [];
    try {
      final response = await http.get(Uri.parse('$serverUrl/autocomplete?q=$query'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((e) => e.toString()).toList();
      }
    } catch (e) { return []; }
    return [];
  }

  Future<void> openSmartCamera() async {
    var status = await Permission.camera.request();
    if (status.isGranted) {
      // تشغيل الصوت فوراً عند الضغط
      await flutterTts.setLanguage("ar");
      await flutterTts.speak("قم بتصوير علبة الدواء للتعرف عليها فوراً");

      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => SmartScannerScreen(camera: cameras.first)),
      );

      if (result != null && result is File) {
        uploadImageToAI(result);
      }
    } else {
      _showError("يجب منح إذن الكاميرا لفتح الماسح");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textAlign: TextAlign.right), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 300.0),
        child: FloatingActionButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ChatBotPage())),
          backgroundColor: const Color(0xff134E5E),
          child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 35),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/top.png', fit: BoxFit.cover)),
          Positioned.fill(child: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [const Color(0xff134E5E).withOpacity(0.85), const Color(0xffF4F7F6).withOpacity(0.95)], begin: Alignment.topCenter, end: Alignment.bottomCenter)))),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text('دوائي', style: GoogleFonts.lalezar(fontSize: 50, color: Colors.white)),
                    const SizedBox(height: 20),
                    _buildCameraCard(),
                    const SizedBox(height: 30),
                    _buildSearchCard(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: 50,
            right: 15,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white, size: 35),
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              onSelected: (value) {
                if (value == 'logout') _logout();
              },
              itemBuilder: (BuildContext context) => [
                PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'تسجيل الخروج',
                        style: GoogleFonts.tajawal(fontWeight: FontWeight.bold, color: const Color(0xff134E5E), fontSize: 18),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.logout, color: Color(0xff134E5E), size: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraCard() {
    return GestureDetector(
      onTap: _isLoading ? null : openSmartCamera,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(40),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome, size: 30, color: const Color(0xff134E5E).withOpacity(0.5)),
            const Text("قم بتصوير علبة الدواء", textAlign: TextAlign.center, style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: Color(0xff134E5E))),
            const Text("قم بتصوير علبة الدواء للتعرف عليها فوراً", textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Color(0xff134E5E), fontWeight: FontWeight.w500)),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xff134E5E).withOpacity(0.05),
                border: Border.all(color: const Color(0xff134E5E).withOpacity(0.2), width: 2),
                boxShadow: [BoxShadow(color: const Color(0xff134E5E).withOpacity(0.1), blurRadius: 15, spreadRadius: 2)],
              ),
              child: _isLoading
                  ? const SizedBox(width: 90, height: 90, child: CircularProgressIndicator(color: Color(0xff134E5E), strokeWidth: 5))
                  : const Icon(Icons.camera_enhance_rounded, color: Color(0xff134E5E), size: 90),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCard() {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)]),
        child: RawAutocomplete<String>(
          optionsBuilder: (TextEditingValue v) => _getSuggestions(v.text),
          onSelected: (String s) => searchMedicine(s),
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 22, color: Color(0xff134E5E)),
              decoration: InputDecoration(
                  hintText: 'ابحث عن اسم دواء...',
                  prefixIcon: IconButton(icon: const Icon(Icons.search, color: Color(0xff134E5E), size: 40), onPressed: () => searchMedicine(controller.text)),
                  border: InputBorder.none
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(0, 60),
              child: Align(
                alignment: Alignment.topRight,
                child: Material(
                  elevation: 8.0,
                  borderRadius: BorderRadius.circular(15),
                  color: Colors.transparent,
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.85,
                    constraints: const BoxConstraints(maxHeight: 250),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)]
                    ),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(),
                      itemCount: options.length,
                      itemBuilder: (ctx, i) {
                        final String option = options.elementAt(i);
                        return InkWell(
                          onTap: () => onSelected(option),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                            child: Text(
                              option,
                              textAlign: TextAlign.right,
                              style: GoogleFonts.tajawal(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xff134E5E)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// --- صفحة عرض النتيجة ---
class ResultPage extends StatefulWidget {
  final String nameAR, uses, sideEffects;
  final File? scannedImage;
  const ResultPage({super.key, required this.nameAR, required this.uses, required this.sideEffects, this.scannedImage});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  final FlutterTts flutterTts = FlutterTts();
  bool isPlaying = false;
  static const Color primaryColor = Color(0xff134E5E);

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await flutterTts.setLanguage("ar");
    flutterTts.setCompletionHandler(() => setState(() => isPlaying = false));
    _speakResults();
  }

  Future<void> _speakResults() async {
    setState(() => isPlaying = true);
    String text = "الدواء هو ${widget.nameAR}. دواعي الاستعمال هي ${widget.uses}. الاثار الجانبية هي ${widget.sideEffects}";
    await flutterTts.speak(text);
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFFFFFF),
      appBar: AppBar(
        title: Text('تفاصيل الدواء', style: GoogleFonts.lalezar(fontSize: 32, color: const Color(0xffF4F7F6))),
        backgroundColor: primaryColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (widget.scannedImage != null) Image.file(widget.scannedImage!, height: 250, fit: BoxFit.contain),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(widget.nameAR, style: GoogleFonts.lalezar(fontSize: 35, color: primaryColor)),
                  const Divider(thickness: 1.2, color: Colors.black12, height: 40),
                  _buildSectionHeader("دواعي الاستعمال", Icons.medical_information_outlined),
                  _buildContentBox(widget.uses),
                  const SizedBox(height: 25),
                  _buildSectionHeader("الآثار الجانبية", Icons.warning_amber_rounded),
                  _buildContentBox(widget.sideEffects),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _audioBtn(isPlaying ? Icons.pause_circle : Icons.play_circle, isPlaying ? "إيقاف" : "استكمال", () {
                        if (isPlaying) {
                          flutterTts.pause();
                          setState(() => isPlaying = false);
                        } else {
                          _speakResults();
                        }
                      }),
                      const SizedBox(width: 15),
                      _audioBtn(Icons.replay_circle_filled, "إعادة", () => _speakResults()),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
      Text(title, style: GoogleFonts.lalezar(fontSize: 26, color: primaryColor)),
      const SizedBox(width: 8),
      Icon(icon, color: primaryColor, size: 28),
    ]);
  }

  Widget _buildContentBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: const Color(0xffF8F9F9), borderRadius: BorderRadius.circular(20), border: Border.all(color: primaryColor.withOpacity(0.2))),
      child: Text(text, textAlign: TextAlign.right, style: GoogleFonts.tajawal(fontSize: 20, color: primaryColor, fontWeight: FontWeight.w600)),
    );
  }

  Widget _audioBtn(IconData icon, String label, VoidCallback tap) {
    return ElevatedButton.icon(
      onPressed: tap,
      icon: Icon(icon, color: Colors.white),
      label: Text(label, style: GoogleFonts.lalezar(color: Colors.white)),
      style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
    );
  }
}

// --- كلاس الكاميرا البسيطة ---
class SmartScannerScreen extends StatefulWidget {
  final CameraDescription camera;
  const SmartScannerScreen({super.key, required this.camera});

  @override
  State<SmartScannerScreen> createState() => _SmartScannerScreenState();
}

class _SmartScannerScreenState extends State<SmartScannerScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(widget.camera, ResolutionPreset.high, enableAudio: false);
    _initializeControllerFuture = _controller.initialize().then((_) {
      _controller.setFlashMode(FlashMode.off);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xff134E5E),
        title: Text("تصوير الدواء", style: GoogleFonts.tajawal(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return CameraPreview(_controller);
          } else {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        onPressed: () async {
          try {
            await _initializeControllerFuture;
            final image = await _controller.takePicture();
            if (mounted) Navigator.pop(context, File(image.path));
          } catch (e) {
            debugPrint(e.toString());
          }
        },
        child: const Icon(Icons.camera_alt, color: Color(0xff134E5E), size: 35),
      ),
    );
  }
}