import 'package:flutter/material.dart';
import 'package:zap/Api/AdminService.dart';

class AddSpeakingExerciseDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddExercise;

  const AddSpeakingExerciseDialog({
    super.key,
    required this.onAddExercise,
  });

  @override
  AddSpeakingExerciseDialogState createState() =>
      AddSpeakingExerciseDialogState();
}

class AddSpeakingExerciseDialogState extends State<AddSpeakingExerciseDialog> {
  late String title;
  late String subtitle;
  late Map<int, String> sampleSentences;

  final AdminService _adminService = AdminService();

  @override
  void initState() {
    super.initState();
    title = '';
    subtitle = '';
    sampleSentences = {};
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Thêm bài tập Speaking',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('Tiêu đề', (value) => title = value),
              const SizedBox(height: 12),
              _buildTextField('Phụ đề', (value) => subtitle = value),
              const SizedBox(height: 12),
              const Text(
                'Câu mẫu:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              ...sampleSentences.entries.map((entry) {
                return _buildSentenceField(entry.key, entry.value);
              }),
              OutlinedButton(
                onPressed: _addSentence,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.blue),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Thêm câu mẫu',
                  style: TextStyle(fontSize: 12, color: Colors.blue),
                ),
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
          child: const Text(
            'Hủy',
            style: TextStyle(fontSize: 12, color: Colors.red),
          ),
        ),
        OutlinedButton(
          onPressed: () {
            _addExercise();
            if (context.mounted) {
              Navigator.of(context).pop();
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

  void _addSentence() {
    setState(() {
      final nextKey =
          sampleSentences.isEmpty ? 0 : sampleSentences.keys.last + 1;
      sampleSentences[nextKey] = '';
    });
  }

  void _addExercise() async {
    if (title.isEmpty || subtitle.isEmpty || sampleSentences.isEmpty) {
      final context = this.context;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')),
        );
      }
      return;
    }

    final Map<String, String> encodedSampleSentences =
        sampleSentences.map((key, value) {
      return MapEntry(key.toString(), value);
    });

    final exerciseData = {
      'title': title,
      'subtitle': subtitle,
      'sample_sentences': encodedSampleSentences,
    };

    try {
      await _adminService.addSpeakingExercise(exerciseData);
      final context = this.context;
      if (context.mounted) {
        widget.onAddExercise(exerciseData);
        Navigator.of(context).pop();
      }
    } catch (e) {
      final context = this.context;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  Widget _buildTextField(String label, Function(String) onChanged) {
    return SizedBox(
      height: 40,
      child: TextField(
        autofillHints: null,
        cursorColor: Color(0xFF1c49ff),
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
          hintStyle: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 10),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSentenceField(int key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              autofillHints: null,
              controller: TextEditingController(text: value),
              decoration: InputDecoration(
                labelText: '$key',
                labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                      BorderSide(color: Colors.grey.shade300, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                      BorderSide(color: Colors.grey.shade300, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                      BorderSide(color: Colors.grey.shade500, width: 1.5),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                isDense: true,
                hintStyle: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
              style: const TextStyle(fontSize: 10),
              onChanged: (value) {
                setState(() {
                  sampleSentences[key] = value;
                });
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 20),
            onPressed: () {
              setState(() {
                sampleSentences.remove(key);
              });
            },
          ),
        ],
      ),
    );
  }
}
