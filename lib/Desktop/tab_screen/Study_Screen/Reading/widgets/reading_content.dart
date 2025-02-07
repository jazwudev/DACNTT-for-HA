import 'package:flutter/material.dart';

class ReadingContent extends StatelessWidget {
  final String? content;

  const ReadingContent({
    super.key,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 2,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Text(
              content ?? "No content available",
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
