import 'package:flutter/material.dart';

class ListeningDetailScreen extends StatelessWidget {
  final Map<String, dynamic> listening;
  final Function(String) setState;

  const ListeningDetailScreen({
    super.key,
    required this.listening,
    required this.setState,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(listening["title"] ?? "Listening Detail"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hiển thị video từ YouTube
            if (listening["videoId"] != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[300],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      "https://img.youtube.com/vi/${listening["videoId"]}/0.jpg",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            // Hiển thị mô tả
            Text(
              listening["description"] ?? "No Description",
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
            const SizedBox(height: 24),
            // Nút quay lại
            Center(
              child: ElevatedButton(
                onPressed: () {
                  setState("listening");
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text("Back to Listening Exercises"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}