import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:my_project/Api/AdminService.dart';

class AddGrammarExerciseDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddExercise;

  const AddGrammarExerciseDialog({
    super.key,
    required this.onAddExercise,
  });

  @override
  // ignore: library_private_types_in_public_api
  _AddGrammarExerciseDialogState createState() => _AddGrammarExerciseDialogState();
}

class _AddGrammarExerciseDialogState extends State<AddGrammarExerciseDialog> {
  late String id;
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
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Thêm bài tập ngữ pháp',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('Hướng dẫn', (value) => instructions = value),
              const SizedBox(height: 12),
              _buildDropdown(
                'Loại câu hỏi',
                ['gap_fill', 'matching', 'multiple_choice'],
                questionType,
                (value) => questionType = value!,
              ),
              const SizedBox(height: 12),
              _buildTextField('Phần 1 của câu hỏi', (value) => part1 = value),
              const SizedBox(height: 12),
              _buildTextField('Phần 2 của câu hỏi', (value) => part2 = value),
              const SizedBox(height: 12),
              _buildTextField('Đáp án', (value) => answer = value),
              const SizedBox(height: 12),
              _buildDropdown(
                'Độ khó',
                ['Easy', 'Medium', 'Hard'],
                difficulty,
                (value) => difficulty = value!,
              ),
              const SizedBox(height: 12),
              _buildTextField('Chủ đề', (value) => topic = value),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(
            'Hủy',
            style: TextStyle(fontSize: 12, color: Colors.red),
          ),
        ),
        OutlinedButton(
          onPressed: () async {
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
              print('Grammar exercise added successfully');
              widget.onAddExercise(exerciseData);
              Navigator.of(context).pop();
            } catch (e) {
              print('Failed to add grammar exercise: $e');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to add grammar exercise: $e')),
              );
            }
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.blue),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Thêm',
            style: TextStyle(fontSize: 12, color: Colors.blue),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, Function(String) onChanged, {String? initialValue}) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: TextEditingController(text: initialValue),
        cursorColor: const Color(0xFF1c49ff),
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
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          hintStyle: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 10),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, ValueChanged<String?> onChanged) {
    return SizedBox(
      height: 40,
      child: DropdownButtonFormField<String>(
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
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          filled: true,
          fillColor: Colors.grey[200],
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
}