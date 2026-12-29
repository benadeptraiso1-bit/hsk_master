import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vocab_item.dart';
import '../providers/app_state.dart';
import '../services/tts_service.dart';

class FlashcardScreen extends StatefulWidget {
  final String title;
  final List<VocabItem> items;
  const FlashcardScreen({super.key, required this.title, required this.items});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  int _index = 0;
  bool _flipped = false;

  void _handleAnswer(bool known) {
    final item = widget.items[_index];
    context.read<AppState>().markVocab(item.id, known: known);
    setState(() {
      _flipped = false;
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final showPinyin = context.watch<AppState>().showPinyin;

    if (_index >= widget.items.length) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration, size: 64, color: Colors.amber),
              const SizedBox(height: 12),
              const Text('Hoàn thành bộ thẻ!', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Quay lại'),
              ),
            ],
          ),
        ),
      );
    }

    final item = widget.items[_index];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} (${_index + 1}/${widget.items.length})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Dismissible(
                key: ValueKey(item.id + _index.toString()),
                background: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 24),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text('BIẾT', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                ),
                secondaryBackground: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text('CHƯA BIẾT', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
                ),
                onDismissed: (direction) {
                  _handleAnswer(direction == DismissDirection.startToEnd);
                },
                child: GestureDetector(
                  onTap: () => setState(() => _flipped = !_flipped),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: _flipped
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(item.pinyin, style: const TextStyle(fontSize: 24, color: Colors.blue)),
                                  const SizedBox(height: 12),
                                  Text(item.meaningVi,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 20),
                                  Text(item.exampleHanzi, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
                                  if (showPinyin)
                                    Text(item.examplePinyin, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                                  Text(item.exampleVi, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
                                ],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(item.hanzi, style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold)),
                                  if (showPinyin)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(item.pinyin, style: const TextStyle(fontSize: 22, color: Colors.grey)),
                                    ),
                                  const SizedBox(height: 24),
                                  IconButton.filledTonal(
                                    iconSize: 32,
                                    onPressed: () => TtsService().speak(item.hanzi),
                                    icon: const Icon(Icons.volume_up),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text('Chạm để lật • Vuốt trái/phải để đánh dấu',
                                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _handleAnswer(false),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Chưa biết'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleAnswer(true),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    child: const Text('Đã biết'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

