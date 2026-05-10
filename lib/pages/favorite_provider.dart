import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MedicationRecord {
  final String name;
  final String reason;
  final String sideEffects;
  final String dateTime;

  MedicationRecord({
    required this.name,
    required this.reason,
    required this.sideEffects,
    required this.dateTime,
  });

  // تحويل الكائن إلى Map ليتم حفظه كـ JSON
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'uses': reason, // تم توحيد المسمى مع السيرفر لضمان التوافق
      'side_effects': sideEffects,
      'date_time': dateTime,
    };
  }

  // تحويل الـ Map القادم من JSON إلى كائن MedicationRecord
  factory MedicationRecord.fromMap(Map<String, dynamic> map) {
    return MedicationRecord(
      name: map['name'] ?? '',
      reason: map['uses'] ?? map['reason'] ?? '', // دعم المسميين لضمان عدم حدوث خطأ
      sideEffects: map['side_effects'] ?? map['sideEffects'] ?? '',
      dateTime: map['date_time'] ?? map['dateTime'] ?? '',
    );
  }
}

class FavoriteProvider extends ChangeNotifier {
  List<MedicationRecord> _favorites = [];
  List<MedicationRecord> _history = [];

  List<MedicationRecord> get favorites => _favorites;
  List<MedicationRecord> get history => _history;

  FavoriteProvider() {
    _loadFromPrefs(); // تحميل المفضلات والهيستوري فور تشغيل التطبيق
  }

  // --- وظائف الحفظ والاسترجاع ---

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    // حفظ المفضلات
    String favData = json.encode(_favorites.map((item) => item.toMap()).toList());
    await prefs.setString('my_favorites', favData);

    // حفظ الهيستوري محلياً لضمان بقائه حتى لو لم يتوفر إنترنت
    String historyData = json.encode(_history.map((item) => item.toMap()).toList());
    await prefs.setString('local_history', historyData);
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    // تحميل المفضلات
    String? favData = prefs.getString('my_favorites');
    if (favData != null) {
      List<dynamic> decodedFav = json.decode(favData);
      _favorites = decodedFav.map((item) => MedicationRecord.fromMap(item)).toList();
    }

    // تحميل الهيستوري
    String? histData = prefs.getString('local_history');
    if (histData != null) {
      List<dynamic> decodedHist = json.decode(histData);
      _history = decodedHist.map((item) => MedicationRecord.fromMap(item)).toList();
    }

    notifyListeners();
  }

  // --- وظائف المفضلات ---

  void toggleFavorite(MedicationRecord record) {
    final isExist = _favorites.any((item) => item.name == record.name);

    if (isExist) {
      _favorites.removeWhere((item) => item.name == record.name);
    } else {
      _favorites.add(record);
    }
    _saveToPrefs();
    notifyListeners();
  }

  bool isExist(MedicationRecord record) {
    return _favorites.any((item) => item.name == record.name);
  }

  // --- وظائف الهيستوري ---

  void addToHistory(MedicationRecord record) {
    // إزالة السجل القديم إذا كان الدواء موجوداً (لإعادة وضعه في البداية كأحدث بحث)
    _history.removeWhere((item) => item.name == record.name);

    // إضافة السجل الجديد
    _history.add(record);

    // الحفظ في الذاكرة المحلية فوراً
    _saveToPrefs();

    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    _saveToPrefs(); // مسح الذاكرة المخزنة أيضاً
    notifyListeners();
  }
}