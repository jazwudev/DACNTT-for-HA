import 'dart:convert'; // Thêm import này để sử dụng jsonDecode
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class ListeningExerciseDetailPage extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const ListeningExerciseDetailPage({required this.exercise, super.key});

  @override
  _ListeningExerciseDetailPageState createState() =>
      _ListeningExerciseDetailPageState();
}

class _ListeningExerciseDetailPageState
    extends State<ListeningExerciseDetailPage> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      // Lấy URL âm thanh từ exercise
      final audioUrl = widget.exercise['audioUrl'];

      // Chuyển URL thành Source và truyền MIME type là 'audio/mpeg' nếu cần
      await _audioPlayer.play(
        UrlSource(audioUrl),
        volume: 1.0,
        respectSilentMode: true,
        isLocal: false,  // Đảm bảo URL là remote (không phải tệp cục bộ)
      );
    }
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;

    // Kiểm tra nếu 'questions' là chuỗi JSON và chuyển đổi thành List
    List<dynamic> questionsList = [];
    if (exercise['questions'] is String) {
      questionsList = jsonDecode(exercise['questions']);
    } else {
      questionsList = exercise['questions'];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Detail'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Title: ${exercise['title']}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Level: ${exercise['level']}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Transcript: ${exercise['transcript']}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text('Questions:', style: Theme.of(context).textTheme.bodyMedium),
            ...List.generate(
              questionsList.length,
              (index) {
                final question = questionsList[index];
                return ListTile(
                  title: Text(question['question']),
                  subtitle: Text('Options: ${question['options'].join(', ')}'),
                );
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _toggleAudio,
              child: Text(_isPlaying ? 'Pause Audio' : 'Play Audio'),
            ),
          ],
        ),
      ),
    );
  }
}
