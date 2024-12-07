import 'package:flutter/material.dart';
import 'package:my_project/api/GrammarApi.dart'; // Đảm bảo bạn đã import GrammarApi

class GrammarDetailPage extends StatefulWidget {
  final String lessonId;
  const GrammarDetailPage({Key? key, required this.lessonId}) : super(key: key);

  @override
  _GrammarDetailPageState createState() => _GrammarDetailPageState();
}

class _GrammarDetailPageState extends State<GrammarDetailPage> {
  late Future<Map<String, dynamic>?> _lessonFuture;
  late List<TextEditingController> _controllers;
  late List<String> _userAnswers;
  late List<bool> _isCorrect;
  late List<List<String>> _correctAnswers;
  bool _isChecked = false;

  @override
  void initState() {
    super.initState();
    GrammarApi.initialize();
    _lessonFuture = GrammarApi.getLessonById(widget.lessonId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Grammar Detail')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: FutureBuilder<Map<String, dynamic>?>(
            future: _lessonFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData) {
                return Center(child: Text('Lesson not found.'));
              } else {
                final lesson = snapshot.data!;
                String content = lesson['content'] ?? '';
                final exercises = List<String>.from(lesson['exercise'] ?? []);
                final rawAnswers = lesson['answers'];

                // Xử lý đáp án đúng
                _correctAnswers = [];
                if (rawAnswers is List) {
                  _correctAnswers = List<List<String>>.from(rawAnswers.map((e) {
                    if (e is String) {
                      return [e]; // Nếu có một đáp án duy nhất, đưa vào một danh sách
                    } else if (e is List) {
                      return List<String>.from(e);
                    }
                    return [];
                  }));
                }

                // Khởi tạo các controller và các biến cần thiết
                _controllers = [];
                _userAnswers = [];
                _isCorrect = [];

                for (int i = 0; i < exercises.length; i++) {
                  // Tạo controller cho mỗi bài tập
                  _controllers.add(TextEditingController());
                  _userAnswers.add('');
                  _isCorrect.add(false);

                  // Nếu bài tập có nhiều hơn một đáp án, thêm controller nữa
                  if (_correctAnswers[i].length > 1) {
                    _controllers.add(TextEditingController());
                    _userAnswers.add('');
                    _isCorrect.add(false);
                  }
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(content, style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 20),
                    for (int i = 0; i < exercises.length; i++) ...[
                      Text(exercises[i], style: TextStyle(fontSize: 16)),
                      TextFormField(
                        controller: _controllers[i], // Trường nhập cho đáp án
                        decoration: InputDecoration(labelText: 'Your Answer'),
                      ),
                      const SizedBox(height: 10),
                      if (_isChecked)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isCorrect[i]
                                  ? 'Correct!'
                                  : 'Incorrect!',
                              style: TextStyle(
                                color: _isCorrect[i]
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Correct Answer: ${_correctAnswers[i].join(', ')}',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 20),
                    ],
                    ElevatedButton(
                      onPressed: _checkAnswers, 
                      child: Text('Check Answers'),
                    ),
                  ],
                );
              }
            },
          ),
        ),
      ),
    );
  }

void _checkAnswers() {
  setState(() {
    _isChecked = true;

    for (int i = 0; i < _controllers.length; i++) {
      _userAnswers[i] = _controllers[i].text.trim().toLowerCase();

      // So sánh trực tiếp câu trả lời người dùng với đáp án đúng
      _isCorrect[i] = _correctAnswers[i].any(
        (correctAnswer) => _userAnswers[i] == correctAnswer.trim().toLowerCase()
      );
    }
  });
}

}
