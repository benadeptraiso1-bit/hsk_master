import 'package:flutter/material.dart';
import '../models/vocab_item.dart';
import '../services/tts_service.dart';
import '../widgets/handwriting_canvas.dart';

class WritingScreen extends StatelessWidget {
  final VocabItem vocab;
  const WritingScreen({super.key, required this.vocab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Luyện viết: ${vocab.hanzi}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: () => TtsService().speak(vocab.hanzi),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              '${vocab.pinyin} — ${vocab.meaningVi}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: HandwritingCanvas(guideText: vocab.hanzi),
          ),
        ],
      ),
    );
  }
}

