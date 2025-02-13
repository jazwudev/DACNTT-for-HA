import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/models/LessonModel.dart';
import 'package:zap/Api/AdminService.dart';

class UpdateReadingExerciseDialog extends StatefulWidget {
  final Lesson exercise;
  final Function(Lesson) onUpdate;

  const UpdateReadingExerciseDialog({
    super.key,
    required this.exercise,
    required this.onUpdate,
  });

  @override
  State<UpdateReadingExerciseDialog> createState() =>
      _UpdateReadingExerciseDialogState();
}

class _UpdateReadingExerciseDialogState
    extends State<UpdateReadingExerciseDialog> {
  final _formKey = GlobalKey<FormState>();
  late String title;
  late String id;
  late String content;

  List<Map<String, dynamic>> questions = [];

  @override
  void initState() {
    super.initState();
    id = widget.exercise.id;
    title = widget.exercise.title;
    content = widget.exercise.readingExercise?['content'] ?? '';
    questions = List.from(widget.exercise.readingExercise?['questions'] ?? []);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Chỉnh sửa bài tập đọc',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('Tiêu đề', (value) => title = value,
                  validator: _validateRequired, initialValue: title),
              const SizedBox(height: 16),
              _buildTextField('Nội dung', (value) => content = value,
                  validator: _validateRequired,
                  maxLines: 3,
                  initialValue: content),
              const SizedBox(height: 20),
              const Text(
                'Chỉnh sửa câu hỏi:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              QuestionForm(
                onAddQuestion: (question) {
                  setState(() {
                    questions.add(question);
                  });
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Danh sách câu hỏi:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...questions.map((question) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(question['question'],
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Đáp án: ${question['answer']}'),
                        Text('Tùy chọn: ${question['options'].join(', ')}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editQuestion(question),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeQuestion(question),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _updateExercise,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                  ),
                  child: const Text('Cập nhật bài tập',
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _removeQuestion(Map<String, dynamic> question) {
    setState(() {
      questions.remove(question);
    });
  }

  void _editQuestion(Map<String, dynamic> question) {
    final index = questions.indexOf(question);
    if (index != -1) {
      showDialog(
        context: context,
        builder: (context) {
          return EditQuestionDialog(
            question: question,
            onSave: (updatedQuestion) {
              setState(() {
                questions[index] = updatedQuestion;
              });
            },
          );
        },
      );
    }
  }

  void _updateExercise() async {
    if (_formKey.currentState!.validate() && questions.isNotEmpty) {
      try {
        final updatedExercise = widget.exercise.copyWith(
          title: title,
          content: LessonContent(
            video: widget.exercise.content.video,
            exercises: widget.exercise.content.exercises,
            images: widget.exercise.content.images,
            errors: widget.exercise.content.errors,
            type: widget.exercise.content.type,
          ).updateExercises({
            ...widget.exercise.content.exercises,
            'readingExercise': {
              'id': id,
              'title': title,
              'content': content,
              'questions': questions,
            },
          }),
        );

        await AdminService.updateReadingExercise(
          id: id,
          title: title,
          content: content,
          questions: questions,
        );

        if (mounted) {
          widget.onUpdate(updatedExercise);
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Có lỗi xảy ra: ${e.toString()}')),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng thêm ít nhất một câu hỏi')),
        );
      }
    }
  }

  Widget _buildTextField(
    String label,
    Function(String) onChanged, {
    String? Function(String?)? validator,
    int maxLines = 1,
    String? initialValue,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,
    );
  }

  String? _validateRequired(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập trường này';
    }
    return null;
  }
}

class QuestionForm extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddQuestion;

  const QuestionForm({super.key, required this.onAddQuestion});

  @override
  State<QuestionForm> createState() => _QuestionFormState();
}

class _QuestionFormState extends State<QuestionForm> {
  final _questionFormKey = GlobalKey<FormState>();
  late String currentQuestion;
  late String currentAnswer;
  late List<String> currentOptions;

  @override
  void initState() {
    super.initState();
    currentQuestion = '';
    currentAnswer = '';
    currentOptions = [];
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _questionFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField('Câu hỏi', (value) => currentQuestion = value,
              validator: _validateRequired),
          const SizedBox(height: 10),
          _buildTextField('Đáp án', (value) => currentAnswer = value,
              validator: _validateRequired),
          const SizedBox(height: 10),
          const Text(
            'Tùy chọn (mỗi tùy chọn một dòng):',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          TextFormField(
            maxLines: 3,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
              ),
              hintText: 'Nhập các tùy chọn, mỗi tùy chọn một dòng',
            ),
            onChanged: (value) {
              currentOptions = value
                  .split('\n')
                  .where((option) => option.trim().isNotEmpty)
                  .toList();
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập ít nhất một tùy chọn';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _addQuestion,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Thêm câu hỏi',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _addQuestion() {
    if (_questionFormKey.currentState!.validate()) {
      widget.onAddQuestion({
        'question': currentQuestion,
        'answer': currentAnswer,
        'options': currentOptions,
      });
      _questionFormKey.currentState!.reset();
      setState(() {
        currentQuestion = '';
        currentAnswer = '';
        currentOptions = [];
      });
    }
  }

  Widget _buildTextField(
    String label,
    Function(String) onChanged, {
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,
    );
  }

  String? _validateRequired(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập trường này';
    }
    return null;
  }
}

class EditQuestionDialog extends StatefulWidget {
  final Map<String, dynamic> question;
  final Function(Map<String, dynamic>) onSave;

  const EditQuestionDialog({
    super.key,
    required this.question,
    required this.onSave,
  });

  @override
  State<EditQuestionDialog> createState() => _EditQuestionDialogState();
}

class _EditQuestionDialogState extends State<EditQuestionDialog> {
  final _editQuestionFormKey = GlobalKey<FormState>();
  late String currentQuestion;
  late String currentAnswer;
  late List<String> currentOptions;

  @override
  void initState() {
    super.initState();
    currentQuestion = widget.question['question'];
    currentAnswer = widget.question['answer'];
    currentOptions = List.from(widget.question['options']);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Chỉnh sửa câu hỏi',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _editQuestionFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('Câu hỏi', (value) => currentQuestion = value,
                  validator: _validateRequired, initialValue: currentQuestion),
              const SizedBox(height: 10),
              _buildTextField('Đáp án', (value) => currentAnswer = value,
                  validator: _validateRequired, initialValue: currentAnswer),
              const SizedBox(height: 10),
              const Text(
                'Tùy chọn (mỗi tùy chọn một dòng):',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              TextFormField(
                maxLines: 3,
                initialValue: currentOptions.join('\n'),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: Colors.grey.shade300, width: 1.5),
                  ),
                  hintText: 'Nhập các tùy chọn, mỗi tùy chọn một dòng',
                ),
                onChanged: (value) {
                  currentOptions = value
                      .split('\n')
                      .where((option) => option.trim().isNotEmpty)
                      .toList();
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập ít nhất một tùy chọn';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Center(
                child: ElevatedButton(
                  onPressed: _saveQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                  ),
                  child:
                      const Text('Lưu', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveQuestion() {
    if (_editQuestionFormKey.currentState!.validate()) {
      widget.onSave({
        'question': currentQuestion,
        'answer': currentAnswer,
        'options': currentOptions,
      });
      Navigator.of(context).pop();
    }
  }

  Widget _buildTextField(
    String label,
    Function(String) onChanged, {
    String? Function(String?)? validator,
    int maxLines = 1,
    String? initialValue,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,
    );
  }

  String? _validateRequired(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập trường này';
    }
    return null;
  }
}
