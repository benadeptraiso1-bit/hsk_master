import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vocab_item.dart';

class StorageService {
  static const _kProgressKey = 'vocab_progress_map';
  static const _kDarkModeKey = 'is_dark_mode';
  static const _kShowPinyinKey = 'show_pinyin';
  static const _kStreakKey = 'study_streak';
  static const _kLastStudyDateKey = 'last_study_date';
  static const _kTodayReviewedKey = 'today_reviewed_count';

  Future> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kProgressKey);
    if (raw == null) return {};
    final Map<String, dynamic> decoded = jsonDecode(raw);
    return decoded.map((k, v) => MapEntry(k, VocabProgress.fromJson(v)));
  }

  Future<void> saveProgress(Map<String, VocabProgress> progressMap) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(progressMap.map((k, v) => MapEntry(k, v.toJson())));
    await prefs.setString(_kProgressKey, encoded);
  }

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kDarkModeKey) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkModeKey, value);
  }

  Future<bool> getShowPinyin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kShowPinyinKey) ?? true;
  }

  Future<void> setShowPinyin(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kShowPinyinKey, value);
  }

  Future> loadStudyStats() async {
    final prefs = await SharedPreferences.getInstance();
    final todayStr = _dateKey(DateTime.now());
    final lastDate = prefs.getString(_kLastStudyDateKey);
    int streak = prefs.getInt(_kStreakKey) ?? 0;
    int todayCount = prefs.getInt(_kTodayReviewedKey) ?? 0;

    if (lastDate != todayStr) {
      todayCount = 0;
      final yesterdayStr = _dateKey(DateTime.now().subtract(const Duration(days: 1)));
      if (lastDate != yesterdayStr && lastDate != null) {
        streak = 0;
      }
    }
    return {'streak': streak, 'todayCount': todayCount};
  }

  Future> recordReview() async {
    final prefs = await SharedPreferences.getInstance();
    final todayStr = _dateKey(DateTime.now());
    final lastDate = prefs.getString(_kLastStudyDateKey);
    int streak = prefs.getInt(_kStreakKey) ?? 0;
    int todayCount = prefs.getInt(_kTodayReviewedKey) ?? 0;

    if (lastDate != todayStr) {
      final yesterdayStr = _dateKey(DateTime.now().subtract(const Duration(days: 1)));
      streak = (lastDate == yesterdayStr) ? streak + 1 : 1;
      todayCount = 1;
      await prefs.setString(_kLastStudyDateKey, todayStr);
      await prefs.setInt(_kStreakKey, streak);
    } else {
      todayCount += 1;
    }
    await prefs.setInt(_kTodayReviewedKey, todayCount);
    return {'streak': streak, 'todayCount': todayCount};
  }

  String _dateKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';
}

