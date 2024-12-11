import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';

class CreateLessonPage extends StatefulWidget {
  const CreateLessonPage({super.key});

  @override
  _CreateLessonPageState createState() => _CreateLessonPageState();
}

class _CreateLessonPageState extends State<CreateLessonPage> {
  final ApiService apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  String title = '';
  String content = '';
  String videoUrl = '';
  String exercisesQuestion = '';
  List<String> exercisesAnswers = []; // Lưu danh sách câu trả lời cho Exercise
  String exercisesCorrectAnswer = ''; // Câu trả lời đúng cho Exercise
  String quizQuestion = '';
  List<String> quizAnswers = []; // Lưu danh sách câu trả lời cho Quiz
  String quizCorrectAnswer = ''; // Câu trả lời đúng cho Quiz
  String imageUrl = '';
  String additionalInfo = '';

  // Thêm phương thức để tạo bài học
  Future<void> _createLesson() async {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        final newLesson = {
          'title': title,
          'content': content,
          'videoUrl': videoUrl, 
          'exercises': [
            {
              'question': exercisesQuestion,
              'answerOptions': exercisesAnswers,
              'correctAnswer': exercisesCorrectAnswer,
            },
          ],
          'quiz': [
            {
              'question': quizQuestion,
              'answerOptions': quizAnswers,
              'correctAnswer': quizCorrectAnswer,
            },
          ],
          'images': [imageUrl],
          'additionalInfo': additionalInfo,
        };

        await apiService.createLesson(newLesson); // Gửi yêu cầu tạo bài học mới
        Navigator.pop(context); // Quay lại trang danh sách bài học
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating lesson: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Lesson')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        title = value;
                      });
                    },
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Content'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter content';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        content = value;
                      });
                    },
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Video URL'),
                    onChanged: (value) {
                      setState(() {
                        videoUrl = value;
                      });
                    },
                  ),
                  // Exercise Question
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Exercise Question'),
                    onChanged: (value) {
                      setState(() {
                        exercisesQuestion = value;
                      });
                    },
                  ),
                  // Exercise Answers (Multiple Choice)
                  ..._buildAnswerFields(isExercise: true),
                  // Correct Answer for Exercise
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Correct Answer (Exercise)'),
                    onChanged: (value) {
                      setState(() {
                        exercisesCorrectAnswer = value;
                      });
                    },
                  ),
                  // Quiz Question
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Quiz Question'),
                    onChanged: (value) {
                      setState(() {
                        quizQuestion = value;
                      });
                    },
                  ),
                  // Quiz Answers (Multiple Choice)
                  ..._buildAnswerFields(isExercise: false),
                  // Correct Answer for Quiz
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Correct Answer (Quiz)'),
                    onChanged: (value) {
                      setState(() {
                        quizCorrectAnswer = value;
                      });
                    },
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Image URL'),
                    onChanged: (value) {
                      setState(() {
                        imageUrl = value;
                      });
                    },
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Additional Info'),
                    onChanged: (value) {
                      setState(() {
                        additionalInfo = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _createLesson,
                    child: const Text('Save Lesson'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildAnswerFields({required bool isExercise}) {
    final List<String> answersList = isExercise ? exercisesAnswers : quizAnswers;
    return [
      TextFormField(
        decoration: const InputDecoration(labelText: 'Answer 1'),
        onChanged: (value) {
          setState(() {
            if (isExercise) {
              answersList.add(value);
            } else {
              answersList.add(value);
            }
          });
        },
      ),
      TextFormField(
        decoration: const InputDecoration(labelText: 'Answer 2'),
        onChanged: (value) {
          setState(() {
            if (isExercise) {
              answersList.add(value);
            } else {
              answersList.add(value);
            }
          });
        },
      ),
      TextFormField(
        decoration: const InputDecoration(labelText: 'Answer 3'),
        onChanged: (value) {
          setState(() {
            if (isExercise) {
              answersList.add(value);
            } else {
              answersList.add(value);
            }
          });
        },
      ),
      TextFormField(
        decoration: const InputDecoration(labelText: 'Answer 4'),
        onChanged: (value) {
          setState(() {
            if (isExercise) {
              answersList.add(value);
            } else {
              answersList.add(value);
            }
          });
        },
      ),
    ];
  }
}
