import 'package:flutter/material.dart';
import '../data/hsk_data.dart';
import '../models/vocab_item.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();

  Map<String, VocabProgress> _progress = {};
  bool _isDarkMode = false;
  bool _showPinyin = true;
  int _streak = 0;
  int _todayReviewed = 0;
  bool _loaded = false;

  bool get isDarkMode => _isDarkMode;
  bool get showPinyin => _showPinyin;
  int get streak => _streak;
  int get todayReviewed => _todayReviewed;
  bool get loaded => _loaded;

  Future<void> init() async {
    _progress = await _storage.loadProgress();
    _isDarkMode = await _storage.getDarkMode();
    _showPinyin = await _storage.getShowPinyin();
    final stats = await _storage.loadStudyStats();
    _streak = stats['streak'] ?? 0;
    _todayReviewed = stats['todayCount'] ?? 0;
    _loaded = true;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _storage.setDarkMode(_isDarkMode);
    notifyListeners();
  }

  void togglePinyin() {
    _showPinyin = !_showPinyin;
    _storage.setShowPinyin(_showPinyin);
    notifyListeners();
  }

  List<VocabItem> getVocabByLevel(int level) =>
      kHskVocabList.where((v) => v.hskLevel == level).toList();

  VocabProgress getProgress(String vocabId) =>
      _progress[vocabId] ??
      VocabProgress(vocabId: vocabId, nextReview: DateTime.now());

  double getLevelCompletion(int level) {
    final items = getVocabByLevel(level);
    if (items.isEmpty) return 0;
    final known = items.where((v) => getProgress(v.id).isKnown).length;
    return known / items.length;
  }

  // SRS đơn giản: Nếu biết -> tăng level, dời lịch ôn theo ngày (1, 3, 7, 14, 30 ngày)
  Future<void> markVocab(String vocabId, {required bool known}) async {
    final current = getProgress(vocabId);
    if (known) {
      current.isKnown = true;
      current.level = (current.level + 1).clamp(1, 5);
      final daysToAdd = [1, 1, 3, 7, 14, 30][current.level];
      current.nextReview = DateTime.now().add(Duration(days: daysToAdd));
    } else {
      current.isKnown = false;
      current.level = 0;
      current.nextReview = DateTime.now();
    }
    _progress[vocabId] = current;
    await _storage.saveProgress(_progress);

    final stats = await _storage.recordReview();
    _streak = stats['streak'] ?? _streak;
    _todayReviewed = stats['todayCount'] ?? _todayReviewed;
    notifyListeners();
  }

  List<VocabItem> getDueReviewItems() {
    final now = DateTime.now();
    return kHskVocabList.where((v) {
      final p = getProgress(v.id);
      return !p.isKnown || !p.nextReview.isAfter(now);
    }).toList();
  }
}

