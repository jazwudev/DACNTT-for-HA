// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:zap/Api/LessonService.dart';

class CreateLessonPage extends StatefulWidget {
  const CreateLessonPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _CreateLessonPageState createState() => _CreateLessonPageState();
}

class _CreateLessonPageState extends State<CreateLessonPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _additionalInfoController =
      TextEditingController();

  final List<Map<String, dynamic>> _exercises = [];
  final List<Map<String, dynamic>> _quizzes = [];

  void _addExercise() {
    setState(() {
      _exercises.add({
        'question': '',
        'answers': ['', ''],
        'correctAnswer': ''
      });
    });
  }

  void _addQuiz() {
    setState(() {
      _quizzes.add({
        'question': '',
        'answers': ['', ''],
        'correctAnswer': ''
      });
    });
  }

  Future<void> _submitLesson() async {
    final String title = _titleController.text.trim();
    final String content = _contentController.text.trim();
    final String additionalInfo = _additionalInfoController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and content are required.')),
      );
      return;
    }

    final lessonData = {
      'title': title,
      'content': content,
      'additionalInfo': additionalInfo,
      'exercises': _exercises,
      'quizzes': _quizzes,
    };

    try {
      final response = await LessonService().createLesson(lessonData);
      if (response != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lesson created successfully!')),
        );

        _titleController.clear();
        _contentController.clear();
        _additionalInfoController.clear();
        setState(() {
          _exercises.clear();
          _quizzes.clear();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create lesson')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Lesson',
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFfefefe)),
        ),
        backgroundColor: Color(0xFF1c49ff),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              autofillHints: null,
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Lesson Title',
                filled: true,
                fillColor: Color(0xFFfefefe),
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              autofillHints: null,
              controller: _contentController,
              decoration: const InputDecoration(
                labelText: 'Lesson Content',
                filled: true,
                fillColor: Color(0xFFfefefe),
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 16.0),
            TextField(
              autofillHints: null,
              controller: _additionalInfoController,
              decoration: const InputDecoration(
                labelText: 'Additional Info',
                filled: true,
                fillColor: Color(0xFFfefefe),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16.0),
            const Text('Exercises:',
                style: TextStyle(color: Color(0xFF1c49ff))),
            ..._exercises.asMap().entries.map((entry) {
              Map<String, dynamic> exercise = entry.value;
              return Card(
                elevation: 2.0,
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      TextField(
                        autofillHints: null,
                        decoration: const InputDecoration(
                            labelText: 'Exercise Question'),
                        onChanged: (value) {
                          setState(() {
                            exercise['question'] = value;
                          });
                        },
                      ),
                      ...exercise['answers'].asMap().entries.map((answerEntry) {
                        int answerIndex = answerEntry.key;
                        return TextField(
                          autofillHints: null,
                          decoration: InputDecoration(
                              labelText: 'Answer ${answerIndex + 1}'),
                          onChanged: (value) {
                            setState(() {
                              exercise['answers'][answerIndex] = value;
                            });
                          },
                        );
                      }).toList(),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            exercise['answers'].add('');
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(0),
                          ),
                          backgroundColor: Color(0xFF1c49ff),
                          foregroundColor: Color(0xFFfefefe),
                        ),
                        child: const Text('Add Answer'),
                      ),
                      TextField(
                        autofillHints: null,
                        decoration:
                            const InputDecoration(labelText: 'Correct Answer'),
                        onChanged: (value) {
                          setState(() {
                            exercise['correctAnswer'] = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
            ElevatedButton(
              onPressed: _addExercise,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Color(0xFF1c49ff),
                foregroundColor: Color(0xFFfefefe),
                minimumSize: const Size(180, 45),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              ),
              child: const Text(
                'Add Exercise',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16.0),
            const Text('Quizzes:', style: TextStyle(color: Color(0xFF1c49ff))),
            ..._quizzes.asMap().entries.map((entry) {
              Map<String, dynamic> quiz = entry.value;
              return Card(
                elevation: 2.0,
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      TextField(
                        autofillHints: null,
                        decoration:
                            const InputDecoration(labelText: 'Quiz Question'),
                        onChanged: (value) {
                          setState(() {
                            quiz['question'] = value;
                          });
                        },
                      ),
                      ...quiz['answers'].asMap().entries.map((answerEntry) {
                        int answerIndex = answerEntry.key;
                        return TextField(
                          autofillHints: null,
                          decoration: InputDecoration(
                              labelText: 'Answer ${answerIndex + 1}'),
                          onChanged: (value) {
                            setState(() {
                              quiz['answers'][answerIndex] = value;
                            });
                          },
                        );
                      }).toList(),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            quiz['answers'].add('');
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Color(0xFF1c49ff),
                          foregroundColor: Color(0xFFfefefe),
                          minimumSize: const Size(180, 45),
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 20),
                        ),
                        child: const Text(
                          'Add Answer',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      TextField(
                        autofillHints: null,
                        decoration:
                            const InputDecoration(labelText: 'Correct Answer'),
                        onChanged: (value) {
                          setState(() {
                            quiz['correctAnswer'] = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
            ElevatedButton(
              onPressed: _addQuiz,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Color(0xFF1c49ff),
                foregroundColor: Color(0xFFfefefe),
                minimumSize: const Size(200, 50),
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              ),
              child: const Text(
                'Add Quiz',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _submitLesson,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Color(0xFF1c49ff),
                foregroundColor: Color(0xFFfefefe),
                minimumSize: const Size(200, 50),
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              ),
              child: const Text(
                'Save Lesson',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      ),
    );
  }
}
