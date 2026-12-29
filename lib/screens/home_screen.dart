import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'lesson_screen.dart';
import 'flashcard_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final dueItems = state.getDueReviewItems();

    return Scaffold(
      appBar: AppBar(
        title: const Text('HSK Master (1–4)'),
        actions: [
          IconButton(
            tooltip: 'Bật/tắt Pinyin',
            icon: Icon(state.showPinyin ? Icons.translate : Icons.translate_outlined),
            onPressed: state.togglePinyin,
          ),
          IconButton(
            tooltip: 'Chế độ Sáng/Tối',
            icon: Icon(state.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: state.toggleDarkMode,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Thẻ thống kê Streak & Ôn hôm nay
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatBox(
                    icon: Icons.local_fire_department,
                    color: Colors.orange,
                    label: 'Streak',
                    value: '${state.streak} ngày',
                  ),
                  _StatBox(
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                    label: 'Hôm nay',
                    value: '${state.todayReviewed} từ',
                  ),
                  _StatBox(
                    icon: Icons.history_toggle_off,
                    color: Colors.blue,
                    label: 'Cần ôn SRS',
                    value: '${dueItems.length} từ',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (dueItems.isNotEmpty)
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FlashcardScreen(
                    title: 'Ôn tập SRS hôm nay',
                    items: dueItems,
                  ),
                ),
              ),
              icon: const Icon(Icons.bolt),
              label: Text('Ôn nhanh ${dueItems.length} từ đến hạn'),
            ),
          const SizedBox(height: 20),
          Text(
            'Chọn cấp độ HSK',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          ...[1, 2, 3, 4].map((level) {
            final pct = state.getLevelCompletion(level);
            final count = state.getVocabByLevel(level).length;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  child: Text('H$level'),
                ),
                title: Text('HSK $level ($count từ mẫu)'),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinearProgressIndicator(value: pct),
                      const SizedBox(height: 4),
                      Text('Hoàn thành ${(pct * 100).toStringAsFixed(0)}%'),
                    ],
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonScreen(hskLevel: level),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _StatBox({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

