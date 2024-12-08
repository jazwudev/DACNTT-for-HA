import 'package:flutter/material.dart';

class VocabDetailPage extends StatelessWidget {
  final dynamic vocab;

  const VocabDetailPage({super.key, required this.vocab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(vocab['word']),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hiển thị từ vựng
            Text(
              'Word: ${vocab['word']}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16.0),

            // Hiển thị nghĩa của từ
            Text(
              'Meaning: ${vocab['meaning']}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16.0),

            // Hiển thị ví dụ về từ (Nếu có nhiều ví dụ)
            if (vocab['examples'] != null && vocab['examples'].isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Examples:',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8.0),
                  // Sử dụng ListView để hiển thị danh sách ví dụ
                  ...vocab['examples'].map<Widget>((example) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        '• $example',  // Thêm dấu bullet cho mỗi ví dụ
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  }).toList(),
                ],
              ),
            const SizedBox(height: 16.0),

            // Hiển thị cách phát âm (nếu có)
            if (vocab['pronunciation'] != null)
              Text(
                'Pronunciation: ${vocab['pronunciation']}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 16.0),

            // Hiển thị chủ đề (nếu có)
            if (vocab['topic'] != null)
              Text(
                'Topic: ${vocab['topic']}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 16.0),

            // Hiển thị cấp độ (nếu có)
            if (vocab['level'] != null)
              Text(
                'Level: ${vocab['level']}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
          ],
        ),
      ),
    );
  }
}
