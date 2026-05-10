import 'dart:convert';import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatBotPage extends StatefulWidget {
  const ChatBotPage({super.key});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final FlutterTts flutterTts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isTyping = false;
  bool _isListening = false;
  bool _isPaused = false;
  String _currentlySpeakingText = "";
  int _lastWordsOffset = 0;

  final List<Map<String, String>> _messages = [
    {
      "role": "bot",
      "content": "أهلاً بك في مساعد 'دوائي' الذكي \nكيف يمكنني مساعدتك اليوم؟"
    }
  ];

  // رابط الباك آند الخاص بكِ
  final String _serverUrl = 'https://dawai-backend-production-546b.up.railway.app/chat';

  @override
  void initState() {
    super.initState();
    _setupTts();
    _speak(_messages[0]["content"]!);
  }

  void _setupTts() async {
    await flutterTts.setLanguage("ar");
    await flutterTts.setPitch(1.1);
    await flutterTts.setSpeechRate(0.5);

    flutterTts.setProgressHandler((String text, int start, int end, String word) {
      _lastWordsOffset = start;
    });

    flutterTts.setCompletionHandler(() {
      setState(() {
        _isPaused = false;
        _currentlySpeakingText = "";
        _lastWordsOffset = 0;
      });
    });
  }

  void _listen() async {
    var status = await Permission.microphone.request();
    if (status.isGranted) {
      if (!_isListening) {
        bool available = await _speech.initialize();
        if (available) {
          setState(() => _isListening = true);
          await flutterTts.stop();
          _speech.listen(
            localeId: "ar_SA",
            onResult: (val) => setState(() {
              _messageController.text = val.recognizedWords;
              if (val.finalResult) {
                _isListening = false;
                _sendMessage();
              }
            }),
          );
        }
      } else {
        setState(() => _isListening = false);
        _speech.stop();
      }
    } else {
      _showSnackBar("يرجى تفعيل إذن الميكروفون من الإعدادات");
    }
  }

  Future<void> _speak(String text) async {
    await flutterTts.stop();
    setState(() {
      _currentlySpeakingText = text;
      _isPaused = false;
      _lastWordsOffset = 0;
    });
    await flutterTts.speak(text);
  }

  Future<void> _pauseOrResume(String text) async {
    if (_isPaused) {
      String remainingText = text.substring(_lastWordsOffset);
      await flutterTts.speak(remainingText);
      setState(() => _isPaused = false);
    } else {
      await flutterTts.stop();
      setState(() => _isPaused = true);
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  // الدالة المسؤولة عن إرسال البيانات واستقبال الرد
  Future<void> _sendMessage() async {
    await flutterTts.stop();
    if (_messageController.text.trim().isEmpty) return;

    String userMessage = _messageController.text;

    setState(() {
      _messages.add({"role": "user", "content": userMessage});
      _isTyping = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      // 1. جلب الـ ID الذي تم تخزينه في صفحة الـ Login
      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('userId') ?? "guest";

      final response = await http.post(
        Uri.parse(_serverUrl),
        headers: {
          "Content-Type": "application/json",
          "ngrok-skip-browser-warning": "true",
        },
        body: jsonEncode({
          "message": userMessage,
          "user_id": userId, // إرسال الـ ID المخزن مع الرسالة
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // 2. استخراج الرد من السيرفر بشكل مرن
        String botResponse = "";
        if (data is Map) {
          botResponse = (data['response'] ?? data['message'] ?? data['bot'] ?? data.values.first).toString();
        } else {
          botResponse = data.toString();
        }

        // 3. تنظيف النص من النجوم والأشكال (الرموز التعبيرية)
        botResponse = botResponse.replaceAll('*', '');
        botResponse = botResponse.replaceAll(RegExp(r'[\u{1F600}-\u{1F64F}\u{1F300}-\u{1F5FF}\u{1F680}-\u{1F6FF}\u{1F1E6}-\u{1F1FF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}\u{FE0F}]', unicode: true), '');
        botResponse = botResponse.trim();

        if (mounted && botResponse.isNotEmpty) {
          setState(() {
            _messages.add({"role": "bot", "content": botResponse});
            _isTyping = false;
          });
          _speak(botResponse);
        } else {
          setState(() => _isTyping = false);
        }
      } else {
        setState(() => _isTyping = false);
        _showSnackBar("خطأ من السيرفر: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) setState(() => _isTyping = false);
      _showSnackBar("تأكد من اتصال الإنترنت ورابط السيرفر");
      print("Error Detail: $e");
    }
    _scrollToBottom();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  void dispose() {
    flutterTts.stop();
    _speech.stop();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFB),
      appBar: AppBar(
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "مساعد دوائي الذكي",
          style: GoogleFonts.lalezar(fontSize: 33, color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff134E5E), Color(0xff537b8a)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                bool isUser = _messages[index]["role"] == "user";
                return _buildModernBubble(_messages[index]["content"]!, isUser);
              },
            ),
          ),
          if (_isTyping) _buildTypingIndicator(),
          _buildCreativeInput(),
        ],
      ),
    );
  }

  Widget _buildModernBubble(String text, bool isUser) {
    bool isSpeakingThis = _currentlySpeakingText == text;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: isUser ? Colors.green.withOpacity(0.1) : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
          gradient: isUser
              ? const LinearGradient(colors: [Color(0xff134E5E), Color(0xff537b8a)])
              : null,
          color: isUser ? null : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isUser ? const Radius.circular(20) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => isSpeakingThis ? _pauseOrResume(text) : _speak(text),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xff134E5E).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          (isSpeakingThis && !_isPaused) ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: const Color(0xff134E5E),
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    GestureDetector(
                      onTap: () => _speak(text),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.refresh_rounded, color: Colors.grey, size: 28),
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              text,
              textAlign: TextAlign.right,
              style: GoogleFonts.tajawal(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("دوائي يفكر", style: GoogleFonts.tajawal(color: Colors.grey, fontSize: 20)),
              const SizedBox(width: 8),
              const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xff134E5E))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreativeInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 5, 15, 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                margin: const EdgeInsets.only(bottom: 5, left: 5),
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xff134E5E), Color(0xff537b8a)]),
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 30),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: IconButton(
                icon: Icon(_isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.red : const Color(0xff134E5E), size: 40),
                onPressed: _listen,
              ),
            ),
            Expanded(
              child: TextField(
                controller: _messageController,
                textAlign: TextAlign.right,
                maxLines: 5,
                minLines: 1,
                keyboardType: TextInputType.multiline,
                style: GoogleFonts.tajawal(fontSize: 20),
                decoration: InputDecoration(
                  hintText: _isListening ? "جاري الاستماع..." : "اسأل عن دواء أو نصيحة...",
                  hintStyle: GoogleFonts.tajawal(color: Colors.grey.shade400),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}