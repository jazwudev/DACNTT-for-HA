import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:my_project/Api/AdminService.dart';

/// Hàm tiện ích chung để tạo InputDecoration đồng nhất cho các TextFormField
InputDecoration commonInputDecoration(String label, {String? hintText}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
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

class AddGrammarExerciseDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddExercise;

  const AddGrammarExerciseDialog({
    super.key,
    required this.onAddExercise,
  });

  @override
  _AddGrammarExerciseDialogState createState() =>
      _AddGrammarExerciseDialogState();
}

class _AddGrammarExerciseDialogState extends State<AddGrammarExerciseDialog> {
  final _formKey = GlobalKey<FormState>();

  late String instructions;
  late String questionType;
  late String part1;
  late String part2;
  late String answer;
  late String difficulty;
  late String topic;

  final Uuid _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    AdminService.initialize();
    instructions = '';
    questionType = 'gap_fill';
    part1 = '';
    part2 = '';
    answer = '';
    difficulty = 'Easy';
    topic = '';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Sử dụng hình dạng chữ nhật với bo góc nhẹ
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      backgroundColor: Colors.white,
      // Tăng insetPadding để dialog chiếm chiều ngang nhiều hơn
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Thêm bài tập ngữ pháp',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 600, // Chiều rộng lớn – “hình chữ Nhật”
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField('Hướng dẫn', (value) => instructions = value,
                    validator: _validateRequired),
                const SizedBox(height: 12),
                _buildDropdown(
                  'Loại câu hỏi',
                  ['gap_fill', 'matching', 'multiple_choice'],
                  questionType,
                  (value) {
                    setState(() {
                      questionType = value!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildTextField('Phần 1 của câu hỏi', (value) => part1 = value,
                    validator: _validateRequired),
                const SizedBox(height: 12),
                _buildTextField('Phần 2 của câu hỏi', (value) => part2 = value,
                    validator: _validateRequired),
                const SizedBox(height: 12),
                _buildTextField('Đáp án', (value) => answer = value,
                    validator: _validateRequired),
                const SizedBox(height: 12),
                _buildDropdown(
                  'Độ khó',
                  ['Easy', 'Medium', 'Hard'],
                  difficulty,
                  (value) {
                    setState(() {
                      difficulty = value!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildTextField('Chủ đề', (value) => topic = value,
                    validator: _validateRequired),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (!context.mounted) return;
            Navigator.of(context).pop();
          },
          child: const Text(
            'Hủy',
            style: TextStyle(fontSize: 12, color: Colors.red),
          ),
        ),
        OutlinedButton(
          onPressed: _submitExercise,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.blue),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            minimumSize: const Size(0, 40),
          ),
          child: const Text(
            'Thêm',
            style: TextStyle(fontSize: 12, color: Colors.blue),
          ),
        ),
      ],

    );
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

  Widget _buildDropdown(String label, List<String> items, String value,
      ValueChanged<String?> onChanged) {
    return SizedBox(
      height: 40,
      child: DropdownButtonFormField<String>(
        dropdownColor: Colors.white,
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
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
              const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          filled: true,
          fillColor: Colors.white,
        ),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, style: const TextStyle(fontSize: 10)),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập trường này';
    }
    return null;
  }

  void _submitExercise() async {
    if (_formKey.currentState!.validate()) {
      final exerciseData = {
        "id": _uuid.v4(),
        "instructions": instructions,
        "questions": [
          {
            "id": _uuid.v4(),
            "answer": answer,
            "part1": part1,
            "part2": part2,
          }
        ],
        "type": questionType,
        "difficulty": difficulty,
        "topic": topic,
      };

      try {
        await AdminService.addGrammarExercise(exerciseData);
        if (kDebugMode) {
          print('Grammar exercise added successfully');
        }
        widget.onAddExercise(exerciseData);

        if (!context.mounted) return;
        Navigator.of(context).pop();
      } catch (e) {
        if (kDebugMode) {
          print('Failed to add grammar exercise: $e');
        }
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add grammar exercise: $e')),
        );
      }
    }
  }

}
