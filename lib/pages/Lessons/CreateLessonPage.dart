import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

class CreateLessonPage extends StatefulWidget {
  const CreateLessonPage({super.key});

  @override
  _CreateLessonPageState createState() => _CreateLessonPageState();
}

class _CreateLessonPageState extends State<CreateLessonPage> {
  final _formKey = GlobalKey<FormState>();

  String title = '';
  String content = '';
  String additionalInfo = '';
  List<Map<String, dynamic>> exercises = []; // Danh sách bài tập
  List<Map<String, dynamic>> quizzes = [];   // Danh sách quiz
  File? videoFile;
  List<File> imageFiles = [];

Future<void> _pickVideo() async {
  final picker = ImagePicker();

  // Request permission before picking a video
  PermissionStatus status = await Permission.camera.request();
  if (status.isGranted) {
    // Proceed with picking a video if permission is granted
    try {
      final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          videoFile = File(pickedFile.path);
        });
      } else {
        print('No video selected');
      }
    } catch (e) {
      print('Error picking video: $e');
    }
  } else {
    print('Permission denied');
  }
}
  // Hàm chọn hình ảnh
  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();

    if (pickedFiles != null) {
      setState(() {
        imageFiles = pickedFiles.map((file) => File(file.path)).toList();
      });
    }
  }

  // Hàm thêm bài tập
  void _addExercise() {
    setState(() {
      exercises.add({
        'question': '',
        'answers': [''],
        'correctAnswer': '',
      });
    });
  }

  // Hàm thêm quiz
  void _addQuiz() {
    setState(() {
      quizzes.add({
        'question': '',
        'answers': [''],
        'correctAnswer': '',
      });
    });
  }

  // Hàm lưu bài học
  void _saveLesson() async {
    if (_formKey.currentState?.validate() ?? false) {
      bool isValid = true;

      // Kiểm tra dữ liệu bài tập và quiz
      for (var exercise in exercises) {
        if (exercise['question'].isEmpty || exercise['answers'].isEmpty || exercise['correctAnswer'].isEmpty) {
          isValid = false;
          break;
        }
      }

      for (var quiz in quizzes) {
        if (quiz['question'].isEmpty || quiz['answers'].isEmpty || quiz['correctAnswer'].isEmpty) {
          isValid = false;
          break;
        }
      }

      // Kiểm tra video và hình ảnh
      if (videoFile == null) {
        isValid = false;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please upload a video.')));
        return;
      }

      if (imageFiles.isEmpty) {
        isValid = false;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please upload at least one image.')));
        return;
      }

      if (!isValid) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please fill out all fields.')));
        return;
      }

      // Gửi dữ liệu lên API
      final lessonData = {
        'title': title,
        'content': content,
        'additionalInfo': additionalInfo,
        'exercises': exercises,
        'quizzes': quizzes,
        'videoUrl': videoFile?.path,
        'images': imageFiles.map((file) => file.path).toList(),
      };

      try {
        final response = await _createLesson(lessonData);
        if (response != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lesson created successfully.')));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  // Hàm gửi dữ liệu bài học lên backend
  Future<Map<String, dynamic>?> _createLesson(Map<String, dynamic> lessonData) async {
    final response = await http.post(
      Uri.parse('https://your-backend-url.com/lessons'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(lessonData),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create lesson. Status Code: ${response.statusCode}');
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
                  // Tiêu đề bài học
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Lesson Title'),
                    validator: (value) => value == null || value.isEmpty ? 'Please enter a title' : null,
                    onChanged: (value) => setState(() => title = value),
                  ),
                  const SizedBox(height: 10),

                  // Nội dung bài học
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Lesson Content'),
                    maxLines: 4,
                    onChanged: (value) => setState(() => content = value),
                  ),
                  const SizedBox(height: 20),

                  // Chọn video
                  ElevatedButton(
                    onPressed: _pickVideo,
                    child: const Text('Choose Video'),
                  ),
                  if (videoFile != null) Text('Video Selected: ${videoFile?.path.split('/').last}'),

                  const SizedBox(height: 20),

                  // Chọn hình ảnh
                  ElevatedButton(
                    onPressed: _pickImages,
                    child: const Text('Choose Images'),
                  ),
                  if (imageFiles.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: imageFiles.map((file) => Text('Image Selected: ${file.path.split('/').last}')).toList(),
                    ),

                  const SizedBox(height: 20),

                  // Danh sách bài tập
                  const Text('Exercises', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...exercises.map((exercise) {
                    final index = exercises.indexOf(exercise);
                    return ExerciseTile(
                      title: 'Exercise ${index + 1}',
                      exercise: exercise,
                      onRemove: () {
                        setState(() {
                          exercises.removeAt(index);
                        });
                      },
                    );
                  }).toList(),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Exercise'),
                    onPressed: _addExercise,
                  ),

                  const SizedBox(height: 20),

                  // Danh sách quiz
                  const Text('Quizzes', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...quizzes.map((quiz) {
                    final index = quizzes.indexOf(quiz);
                    return ExerciseTile(
                      title: 'Quiz ${index + 1}',
                      exercise: quiz,
                      onRemove: () {
                        setState(() {
                          quizzes.removeAt(index);
                        });
                      },
                    );
                  }).toList(),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Quiz'),
                    onPressed: _addQuiz,
                  ),

                  const SizedBox(height: 20),

                  // Thông tin bổ sung
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Additional Info'),
                    maxLines: 3,
                    onChanged: (value) => setState(() => additionalInfo = value),
                  ),

                  const SizedBox(height: 20),

                  // Nút lưu bài học
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveLesson,
                      child: const Text('Save Lesson'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ExerciseTile extends StatefulWidget {
  final String title;
  final Map<String, dynamic> exercise;
  final VoidCallback onRemove;

  const ExerciseTile({
    super.key,
    required this.title,
    required this.exercise,
    required this.onRemove,
  });

  @override
  _ExerciseTileState createState() => _ExerciseTileState();
}

class _ExerciseTileState extends State<ExerciseTile> {
  late String question;
  late List<String> answers;
  late String correctAnswer;

  @override
  void initState() {
    super.initState();
    question = widget.exercise['question'] ?? '';
    answers = List<String>.from(widget.exercise['answers'] ?? []);
    correctAnswer = widget.exercise['correctAnswer'] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title),
        TextFormField(
          initialValue: question,
          decoration: const InputDecoration(labelText: 'Question'),
          onChanged: (value) => setState(() => question = value),
        ),
        const SizedBox(height: 10),
        TextFormField(
          initialValue: correctAnswer,
          decoration: const InputDecoration(labelText: 'Correct Answer'),
          onChanged: (value) => setState(() => correctAnswer = value),
        ),
        const SizedBox(height: 10),
        TextFormField(
          initialValue: answers.join(', '),
          decoration: const InputDecoration(labelText: 'Answers (comma separated)'),
          onChanged: (value) => setState(() {
            answers = value.split(',').map((e) => e.trim()).toList();
          }),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          icon: const Icon(Icons.remove),
          label: const Text('Remove'),
          onPressed: widget.onRemove,
        ),
        const Divider(),
      ],
    );
  }
}
