import 'package:flutter/material.dart';

class TranscriptSection extends StatelessWidget {
  final String transcript;

  const TranscriptSection({
    super.key,
    required this.transcript,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          transcript,
          style: const TextStyle(fontSize: 12, height: 1.5),
        ),
      ),
    );
  }
}
