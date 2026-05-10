import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:time_picker_spinner_pop_up/time_picker_spinner_pop_up.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class alarm extends StatefulWidget {
  const alarm({super.key});

  @override
  State<alarm> createState() => _alarmState();
}

class _alarmState extends State<alarm> {
  DateTime _selectedTime = DateTime.now();
  final TextEditingController _reasonController = TextEditingController();
  List<Map<String, dynamic>> _savedAlarms = [];
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _loadAlarms();
  }

  Future<void> _initializeNotifications() async {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    final androidImplementation = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation?.requestNotificationsPermission();
    await androidImplementation?.requestExactAlarmsPermission();

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_alarm_channel',
      'منبهات الأدوية',
      description: 'هذه القناة مخصصة لرنين منبه الأدوية بصوت عالٍ',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      sound: RawResourceAndroidNotificationSound('alarm_sound'),
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    await androidImplementation?.createNotificationChannel(channel);
  }

  Future<void> _loadAlarms() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? alarmsJson = prefs.getString('saved_alarms');
    if (alarmsJson != null) {
      List<dynamic> decodedList = jsonDecode(alarmsJson);
      setState(() {
        _savedAlarms = decodedList.map((item) {
          return {
            'id': int.parse(item['id'].toString()),
            'time': item['time'],
            'reason': item['reason'],
          };
        }).toList();
      });
    }
  }

  Future<void> _deleteAlarm(int id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await flutterLocalNotificationsPlugin.cancel(id);
    setState(() {
      _savedAlarms.removeWhere((alarm) => int.parse(alarm['id'].toString()) == id);
    });
    await prefs.setString('saved_alarms', jsonEncode(_savedAlarms));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("تم حذف المنبه بنجاح", textAlign: TextAlign.right), backgroundColor: Colors.redAccent),
    );
  }

  Future<void> scheduleAlarm(DateTime scheduledTime, String reason) async {
    var now = DateTime.now();
    var alarmTime = DateTime(now.year, now.month, now.day, scheduledTime.hour, scheduledTime.minute);

    if (alarmTime.isBefore(now)) {
      alarmTime = alarmTime.add(const Duration(days: 1));
    }

    int alarmId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
    String formattedTime = "${scheduledTime.hour.toString().padLeft(2, '0')}:${scheduledTime.minute.toString().padLeft(2, '0')}";

    setState(() {
      _savedAlarms.add({
        'id': alarmId,
        'time': formattedTime,
        'reason': reason.isEmpty ? "موعد دواء" : reason,
      });
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_alarms', jsonEncode(_savedAlarms));

    await flutterLocalNotificationsPlugin.zonedSchedule(
      alarmId,
      '⏰ حان موعد الدواء',
      'دواء: ${reason.isEmpty ? "غير محدد" : reason}',
      tz.TZDateTime.from(alarmTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_alarm_channel',
          'منبهات الأدوية',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('alarm_sound'),
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          ongoing: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/top.png', fit: BoxFit.cover)),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xff134E5E).withOpacity(0.85),
                    const Color(0xffF4F7F6).withOpacity(0.95),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Text('تذكير الدواء', style: GoogleFonts.lalezar(fontSize: 50, color: Colors.white)),
                const SizedBox(height: 15),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        _buildTimePickerCard(),
                        const SizedBox(height: 20),
                        _buildReasonInput(),
                        const SizedBox(height: 25),
                        _buildSaveButton(),
                        const SizedBox(height: 35),
                        _buildAlarmsListHeader(),
                        _buildAlarmsList(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimePickerCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25),
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)],
      ),
      child: Column(
        children: [
          const Icon(Icons.access_time_filled, color: Color(0xff134E5E), size: 38),
          const SizedBox(height: 5),
          Text("اختر موعد الجرعة", style: GoogleFonts.lalezar(fontSize: 32, color: const Color(0xff134E5E))),
          const Divider(thickness: 1, endIndent: 50, indent: 50),
          TimePickerSpinnerPopUp(
            mode: CupertinoDatePickerMode.time,
            // التعديل هنا: نستخدم المتغير المخزن بدلاً من الوقت الحالي دائماً
            initTime: _selectedTime,
            timeFormat: 'HH:mm',
            textStyle: GoogleFonts.lalezar(fontSize: 45, color: const Color(0xff134E5E)),
            onChange: (dateTime) {
              setState(() {
                _selectedTime = dateTime;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReasonInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: TextField(
          controller: _reasonController,
          textAlign: TextAlign.right,
          decoration: InputDecoration(
            hintText: "اسم الدواء (اختياري)",
            hintStyle: const TextStyle(fontSize: 18),
            prefixIcon: const Icon(Icons.edit_note, color: Color(0xff134E5E), size: 30),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(20),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: 220,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: const Color(0xff134E5E).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: ElevatedButton(
        onPressed: () {
          scheduleAlarm(_selectedTime, _reasonController.text);
          _reasonController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("تم تفعيل المنبه بنجاح ✅", textAlign: TextAlign.right), backgroundColor: Color(0xff134E5E)),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff134E5E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text("تفعيل المنبه", style: GoogleFonts.lalezar(fontSize: 28, color: Colors.white)),
      ),
    );
  }

  Widget _buildAlarmsListHeader() {
    if (_savedAlarms.isEmpty) return Container();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text("المنبهات القادمة", style: GoogleFonts.lalezar(fontSize: 24, color: const Color(0xff134E5E))),
          const SizedBox(width: 10),
          const Icon(Icons.notifications_active, color: Color(0xff134E5E)),
        ],
      ),
    );
  }

  Widget _buildAlarmsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _savedAlarms.length,
      itemBuilder: (context, index) {
        final alarmItem = _savedAlarms[_savedAlarms.length - 1 - index];
        final int currentId = int.parse(alarmItem['id'].toString());

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: const Color(0xff134E5E).withOpacity(0.1)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent, size: 30),
                onPressed: () => _deleteAlarm(currentId),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(alarmItem['time'] ?? "--:--", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xff134E5E))),
                  Text(alarmItem['reason'] ?? "", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}