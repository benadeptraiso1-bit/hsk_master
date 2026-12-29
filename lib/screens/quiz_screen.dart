import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vocab_item.dart';
import '../providers/app_state.dart';
import '../services/tts_service.dart';

enum QuizMode { hanToMeaning, meaningToHan, listenToHan }

class QuizScreen extends StatefulWidget {
  final String title;
  final List<VocabItem> items;
  const QuizScreen({super.key, required this.title, required this.items});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  QuizMode _mode = QuizMode.hanToMeaning;
  int _qIndex = 0;
  int _score = 0;
  late List<VocabItem> _options;
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _prepareOptions();
  }

  void _prepareOptions() {
    final current = widget.items[_qIndex];
    final pool = List<VocabItem>.from(widget.items)..remove(current)..shuffle(_rng);
    _options = [current, ...pool.take(3)]..shuffle(_rng);
    if (_mode == QuizMode.listenToHan) {
      TtsService().speak(current.hanzi);
    }
  }

  void _choose(VocabItem chosen) {
    final current = widget.items[_qIndex];
    final correct = chosen.id == current.id;
    context.read<AppState>().markVocab(current.id, known: correct);
    if (correct) _score++;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 600),
        content: Text(correct ? 'Chính xác!' : 'Sai rồi! Đáp án: ${current.hanzi} (${current.meaningVi})'),
      ),
    );

    setState(() {
      _qIndex++;
      if (_qIndex < widget.items.length) _prepareOptions();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_qIndex >= widget.items.length) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Điểm: $_score / ${widget.items.length}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hoàn tất'),
              ),
            ],
          ),
        ),
      );
    }

    final current = widget.items[_qIndex];

    return Scaffold(
      appBar: AppBar(title: Text('${widget.title} (${_qIndex + 1}/${widget.items.length})')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SegmentedButton<QuizMode>(
              segments: const [
                ButtonSegment(value: QuizMode.hanToMeaning, label: Text('Hán→Nghĩa')),
                ButtonSegment(value: QuizMode.meaningToHan, label: Text('Nghĩa→Hán')),
                ButtonSegment(value: QuizMode.listenToHan, label: Text('Nghe')),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() {
                _mode = s.first;
                _prepareOptions();
              }),
            ),
            const SizedBox(height: 32),
            if (_mode == QuizMode.hanToMeaning)
              Text(current.hanzi, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold))
            else if (_mode == QuizMode.meaningToHan)
              Text(current.meaningVi, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold))
            else
              IconButton.filled(
                iconSize: 48,
                onPressed: () => TtsService().speak(current.hanzi),
                icon: const Icon(Icons.volume_up),
              ),
            const SizedBox(height: 32),
            ..._options.map((opt) {
              final label = _mode == QuizMode.hanToMeaning ? opt.meaningVi : opt.hanzi;
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  onPressed: () => _choose(opt),
                  child: Text(label, style: const TextStyle(fontSize: 20)),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

