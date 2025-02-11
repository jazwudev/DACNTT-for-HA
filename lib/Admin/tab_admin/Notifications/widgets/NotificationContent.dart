import 'package:flutter/material.dart';

class Notificationcontent extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController bodyController;

  const Notificationcontent({
    super.key,
    required this.titleController,
    required this.bodyController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Nội dung thông báo",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
  autofillHints: null,
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Tiêu đề",
                labelStyle: TextStyle(fontSize: 10),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title, size: 14),
              ),
              style: const TextStyle(fontSize: 10),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            TextField(
  autofillHints: null,
              controller: bodyController,
              decoration: const InputDecoration(
                labelText: "Nội dung",
                labelStyle: TextStyle(fontSize: 10),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.message, size: 14),
                alignLabelWithHint: true,
              ),
              style: const TextStyle(fontSize: 10),
              maxLines: 5,
              textInputAction: TextInputAction.newline,
            ),
          ],
        ),
      ),
    );
  }
}
