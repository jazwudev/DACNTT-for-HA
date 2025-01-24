import 'package:flutter/material.dart';
import 'package:my_project/Api/AdminService.dart';

class AddReadingExerciseDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddExercise;

  const AddReadingExerciseDialog({
    super.key,
    required this.onAddExercise,
  });

  @override
  State<AddReadingExerciseDialog> createState() => _AddReadingExerciseDialogState();
}

class _AddReadingExerciseDialogState extends State<AddReadingExerciseDialog> {
  final _formKey = GlobalKey<FormState>();
  late String title;
  late String id;
  late String content;

  List<Map<String, dynamic>> questions = [];

  @override
  void initState() {
    super.initState();
    id = '';
    title = '';
    content = '';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Thêm bài tập đọc mới',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('ID', (value) => id = value, validator: _validateRequired),
              const SizedBox(height: 16),
              _buildTextField('Tiêu đề', (value) => title = value, validator: _validateRequired),
              const SizedBox(height: 16),
              _buildTextField('Nội dung', (value) => content = value, validator: _validateRequired, maxLines: 3),
              const SizedBox(height: 20),

              const Text(
                'Thêm câu hỏi:',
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
                    title: Text(question['question'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Đáp án: ${question['answer']}'),
                        Text('Tùy chọn: ${question['options'].join(', ')}'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeQuestion(question),
                    ),
                  ),
                );
              }).toList(),

              const SizedBox(height: 20),

              Center(
                child: ElevatedButton(
                  onPressed: _submitExercise,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                  child: const Text('Thêm bài tập', style: TextStyle(color: Colors.white, fontSize: 16)),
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

  void _submitExercise() async {
    if (_formKey.currentState!.validate() && questions.isNotEmpty) {
      final List<Map<String, dynamic>> questionArray = questions.map((question) {
        return {
          'question': question['question'],
          'answer': question['answer'],
          'options': question['options'],
        };
      }).toList();

      await AdminService.addReadingExercise(
        id: id,
        title: title,
        content: content,
        questions: questionArray,
      );

      widget.onAddExercise({
        'id': id,
        'title': title,
        'content': content,
        'questions': questions,
      });

      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng thêm ít nhất một câu hỏi')),
      );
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
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
          _buildTextField('Câu hỏi', (value) => currentQuestion = value, validator: _validateRequired),
          const SizedBox(height: 10),
          _buildTextField('Đáp án', (value) => currentAnswer = value, validator: _validateRequired),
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
              currentOptions = value.split('\n').where((option) => option.trim().isNotEmpty).toList();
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
            child: const Text('Thêm câu hỏi', style: TextStyle(color: Colors.white)),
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
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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