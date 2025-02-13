// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:zap/Api/AdminService.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/Admin/tab_admin/models/LessonModel.dart';

class UpdateGrammarExerciseDialog extends StatefulWidget {
  final Lesson lesson;
  final Function(Lesson) onUpdate;

  const UpdateGrammarExerciseDialog({
    super.key,
    required this.lesson,
    required this.onUpdate,
  });

  @override
  // ignore: library_private_types_in_public_api
  _UpdateGrammarExerciseDialogState createState() =>
      _UpdateGrammarExerciseDialogState();
}

class _UpdateGrammarExerciseDialogState
    extends State<UpdateGrammarExerciseDialog> {
  late TextEditingController _instructionsController;
  late TextEditingController _topicController;

  String _questionType = 'gap_fill';
  List<Map<String, dynamic>> _questions = [];
  String _difficulty = 'Easy';

  final List<String> _difficultyLevels = ['Easy', 'Medium', 'Hard'];
  final List<String> _questionTypes = [
    'gap_fill',
    'multiple_choice',
    'matching'
  ];

  @override
  void initState() {
    super.initState();

    _topicController = TextEditingController(text: widget.lesson.topic ?? '');

    if (widget.lesson.grammarExercise != null) {
      _initializeFromGrammarExercise(widget.lesson.grammarExercise!);
    } else {
      _initializeDefaultExercise();
    }
  }

  void _initializeFromGrammarExercise(Map<String, dynamic> grammarExercise) {
    _instructionsController =
        TextEditingController(text: grammarExercise['instructions'] ?? '');

    _questions = (grammarExercise['questions'] as List?)
            ?.map((q) => {
                  'id': q['id'] ?? const Uuid().v4(),
                  'part1': q['part1'] ?? '',
                  'part2': q['part2'] ?? '',
                  'answer': q['answer'] ?? '',
                })
            .toList() ??
        [];

    _questionType = grammarExercise['type'] ?? 'gap_fill';
    _difficulty = grammarExercise['difficulty'] ?? 'Easy';
  }

  void _initializeDefaultExercise() {
    _instructionsController = TextEditingController(
        text: 'Complete the sentences by matching the parts correctly');

    _questions = [
      {
        'id': const Uuid().v4(),
        'part1': '',
        'part2': '',
        'answer': '',
      }
    ];
  }

  void _addQuestion() {
    setState(() {
      _questions.add({
        'id': const Uuid().v4(),
        'part1': '',
        'part2': '',
        'answer': '',
      });
    });
  }

  void _removeQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  void _updateExercise() async {
    if (_instructionsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập hướng dẫn bài tập'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _questions.removeWhere((q) =>
        q['part1'].toString().trim().isEmpty &&
        q['part2'].toString().trim().isEmpty);

    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng thêm ít nhất một câu hỏi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Map<String, dynamic> newGrammarExercise = {
      'id': widget.lesson.grammarExercise?['id'] ?? const Uuid().v4(),
      'instructions': _instructionsController.text,
      'type': _questionType,
      'difficulty': _difficulty,
      'questions': _questions
          .map((q) => {
                'id': q['id'] ?? const Uuid().v4(),
                'part1': q['part1'] ?? '',
                'part2': q['part2'] ?? '',
                'answer': q['answer'] ?? '',
              })
          .toList(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    try {
      await AdminService.updateGrammarExercise(
        newGrammarExercise['id'],
        newGrammarExercise,
      );

      if (context.mounted) {
        Lesson updatedLesson = widget.lesson.copyWith(
          grammarExercise: newGrammarExercise,
        );

        widget.onUpdate(updatedLesson);
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật bài tập ngữ pháp thành công'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: Không thể cập nhật bài tập - $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cập Nhật Bài Tập Ngữ Pháp'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.7,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                autofillHints: null,
                controller: _instructionsController,
                decoration: const InputDecoration(
                  labelText: 'Hướng Dẫn',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _questionType,
                decoration: const InputDecoration(
                  labelText: 'Loại Câu Hỏi',
                  border: OutlineInputBorder(),
                ),
                items: _questionTypes
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.replaceAll('_', ' ').toUpperCase()),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _questionType = value!;
                  });
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _difficulty,
                decoration: const InputDecoration(
                  labelText: 'Độ Khó',
                  border: OutlineInputBorder(),
                ),
                items: _difficultyLevels
                    .map((level) => DropdownMenuItem(
                          value: level,
                          child: Text(level),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _difficulty = value!;
                  });
                },
              ),
              const SizedBox(height: 10),
              const Text(
                'Câu Hỏi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _addQuestion,
                icon: const Icon(Icons.add),
                label: const Text('Thêm Câu Hỏi'),
              ),
              const SizedBox(height: 10),
              Column(
                children: List.generate(_questions.length, (index) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          TextField(
                            autofillHints: null,
                            decoration: const InputDecoration(
                              labelText: 'Phần 1',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _questions[index]['part1'] = value;
                              });
                            },
                            controller: TextEditingController(
                              text: _questions[index]['part1'] ?? '',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            autofillHints: null,
                            decoration: const InputDecoration(
                              labelText: 'Phần 2',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _questions[index]['part2'] = value;
                              });
                            },
                            controller: TextEditingController(
                              text: _questions[index]['part2'] ?? '',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            autofillHints: null,
                            decoration: const InputDecoration(
                              labelText: 'Đáp Án',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _questions[index]['answer'] = value;
                              });
                            },
                            controller: TextEditingController(
                              text: _questions[index]['answer'] ?? '',
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeQuestion(index),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _updateExercise,
          child: const Text('Cập Nhật'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    _topicController.dispose();
    super.dispose();
  }
}
