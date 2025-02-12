import 'package:flutter/material.dart';
import 'package:my_project/Api/AdminService.dart';

/// Hàm tiện ích chung để tạo InputDecoration đồng nhất cho các TextFormField
InputDecoration commonInputDecoration(String label, {String? hintText}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(
        color: Colors.grey, fontSize: 10), // giảm từ 12 xuống 10
    hintText: hintText,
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
  );
}

class AddReadingExerciseDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddExercise;

  const AddReadingExerciseDialog({
    super.key,
    required this.onAddExercise,
  });

  @override
  State<AddReadingExerciseDialog> createState() =>
      _AddReadingExerciseDialogState();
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Thêm bài tập đọc mới',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 600,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField('ID', (value) => id = value,
                    validator: _validateRequired),
                const SizedBox(height: 16),
                _buildTextField('Tiêu đề', (value) => title = value,
                    validator: _validateRequired),
                const SizedBox(height: 16),
                _buildTextField('Nội dung', (value) => content = value,
                    validator: _validateRequired, maxLines: 3),
                const SizedBox(height: 20),
                const Text(
                  'Thêm câu hỏi:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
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
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...questions.map((question) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(
                        question['question'],
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Đáp án: ${question['answer']}',
                              style: const TextStyle(fontSize: 10)),
                          Text('Tùy chọn: ${question['options'].join(', ')}',
                              style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete,
                            color: Colors.red, size: 14),
                        onPressed: () => _removeQuestion(question),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: _submitExercise,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      textStyle: const TextStyle(fontSize: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                    ),
                    child: const Text('Thêm bài tập',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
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
      if (!_formKey.currentState!.validate() || questions.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng thêm ít nhất một câu hỏi')),
        );
        return;
      }

      final List<Map<String, dynamic>> questionArray = questions.map((question) {
        return {
          'question': question['question'],
          'answer': question['answer'],
          'options': question['options'],
        };
      }).toList();

      try {
        await AdminService.addReadingExercise(
          id: id,
          title: title,
          content: content,
          questions: questionArray,
        );

        if (!mounted) return;
        widget.onAddExercise({
          'id': id,
          'title': title,
          'content': content,
          'questions': questions,
        });

        Navigator.of(context).pop();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi thêm bài tập: $e')),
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
      decoration: commonInputDecoration(label),
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(fontSize: 10),
    );
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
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
    final ButtonStyle commonButtonStyle = ElevatedButton.styleFrom(
      backgroundColor: Colors.blue,
      textStyle: const TextStyle(fontSize: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    );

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
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          TextFormField(
            maxLines: 3,
            decoration: commonInputDecoration(
                'Nhập các tùy chọn, mỗi tùy chọn một dòng'),
            onChanged: (value) {
              currentOptions = value
                  .split('\n')
                  .where((option) => option.trim().isNotEmpty)
                  .toList();
            },
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Vui lòng nhập ít nhất một tùy chọn';
              }
              return null;
            },
            style: const TextStyle(fontSize: 10),
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              onPressed: _addQuestion,
              style: commonButtonStyle,
              child: const Text('Thêm câu hỏi',
                  style: TextStyle(color: Colors.white)),
            ),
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
      decoration: commonInputDecoration(label),
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(fontSize: 10),
    );
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập trường này';
    }
    return null;
  }
}
