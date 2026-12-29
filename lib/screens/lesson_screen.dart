import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/tts_service.dart';
import 'flashcard_screen.dart';
import 'quiz_screen.dart';
import 'writing_screen.dart';

class LessonScreen extends StatelessWidget {
  final int hskLevel;
  const LessonScreen({super.key, required this.hskLevel});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.getVocabByLevel(hskLevel);

    return Scaffold(
      appBar: AppBar(title: Text('HSK $hskLevel')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FlashcardScreen(
                          title: 'Flashcard HSK $hskLevel',
                          items: items,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.style),
                    label: const Text('Flashcard'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          title: 'Quiz HSK $hskLevel',
                          items: items,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.quiz),
                    label: const Text('Kiểm tra'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, idx) {
                final v = items[idx];
                final progress = state.getProgress(v.id);
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Row(
                      children: [
                        Text(
                          v.hanzi,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 10),
                        if (state.showPinyin)
                          Text(v.pinyin, style: const TextStyle(color: Colors.blueGrey)),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.meaningVi, style: const TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text('${v.exampleHanzi} — ${v.exampleVi}',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.volume_up),
                          onPressed: () => TtsService().speak(v.hanzi),
                        ),
                        IconButton(
                          icon: const Icon(Icons.draw),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WritingScreen(vocab: v),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            progress.isKnown
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: progress.isKnown ? Colors.green : Colors.grey,
                          ),
                          onPressed: () => state.markVocab(v.id, known: !progress.isKnown),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

