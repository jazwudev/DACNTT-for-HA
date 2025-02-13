import 'package:flutter/material.dart';
import 'package:zap/Api/AdminService.dart';
import 'package:zap/Admin/tab_admin/models/LessonModel.dart';
import 'dart:collection';

class UpdateSpeakingExerciseDialog extends StatefulWidget {
  final Lesson lesson;
  final Function(Lesson) onUpdate;

  const UpdateSpeakingExerciseDialog({
    super.key,
    required this.lesson,
    required this.onUpdate,
  });

  @override
  UpdateSpeakingExerciseDialogState createState() =>
      UpdateSpeakingExerciseDialogState();
}

class UpdateSpeakingExerciseDialogState
    extends State<UpdateSpeakingExerciseDialog> {
  late String title;
  late String subtitle;
  late Map<int, String> sampleSentences;
  final AdminService _adminService = AdminService();

  late List<TextEditingController> _sentenceControllers;

  @override
  void initState() {
    super.initState();
    title = widget.lesson.title;
    subtitle = widget.lesson.subtitle ?? '';

    sampleSentences = SplayTreeMap<int, String>();

    widget.lesson.content.exercises.entries
        .toList()
        .asMap()
        .forEach((index, entry) {
      sampleSentences[index] = entry.value.toString();
    });

    _sentenceControllers = sampleSentences.entries
        .map((entry) => TextEditingController(text: entry.value))
        .toList();
  }

  @override
  void dispose() {
    for (var controller in _sentenceControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Cập nhật bài tập Speaking',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField('Tiêu đề', (value) => title = value,
                  initialValue: title),
              const SizedBox(height: 12),
              _buildTextField('Phụ đề', (value) => subtitle = value,
                  initialValue: subtitle),
              const SizedBox(height: 12),
              const Text(
                'Câu mẫu:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              Column(
                children: List.generate(sampleSentences.length, (index) {
                  final key = sampleSentences.keys.elementAt(index);
                  return _buildSentenceField(key, index);
                }),
              ),
              const SizedBox(height: 12),
              Center(
                child: ElevatedButton(
                  onPressed: _addSentence,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade50,
                    foregroundColor: Colors.blue,
                  ),
                  child: const Text('Thêm câu mẫu'),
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
          onPressed: _updateExercise,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.blue),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Cập nhật',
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
      _sentenceControllers.add(TextEditingController());
    });
  }

  void _updateExercise() async {
    for (int i = 0; i < sampleSentences.length; i++) {
      final key = sampleSentences.keys.elementAt(i);
      sampleSentences[key] = _sentenceControllers[i].text;
    }

    if (title.isEmpty || subtitle.isEmpty || sampleSentences.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')),
      );
      return;
    }

    final List<String> exercisesList = sampleSentences.values.toList();

    final exerciseData = {
      'title': title,
      'subtitle': subtitle,
      'sample_sentences': exercisesList,
    };

    try {
      await _adminService.updateSpeakingExercise(
          widget.lesson.id, exerciseData);

      final Map<String, dynamic> exercisesMap = {
        for (int i = 0; i < exercisesList.length; i++)
          i.toString(): exercisesList[i]
      };

      final updatedLesson = widget.lesson.copyWith(
        title: title,
        subtitle: subtitle,
        content: LessonContent(
          video: widget.lesson.content.video,
          exercises: exercisesMap,
          images: widget.lesson.content.images,
          errors: widget.lesson.content.errors,
        ),
      );

      widget.onUpdate(updatedLesson);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật bài tập thành công')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  Widget _buildTextField(String label, Function(String) onChanged,
      {String? initialValue}) {
    return SizedBox(
      height: 50,
      child: TextField(
        autofillHints: null,
        controller: TextEditingController(text: initialValue),
        cursorColor: Color(0xFF1c49ff),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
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
              const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          isDense: true,
          hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 12),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSentenceField(int key, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              autofillHints: null,
              controller: _sentenceControllers[index],
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              decoration: InputDecoration(
                labelText: 'Câu ${key + 1}',
                labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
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
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                isDense: true,
                hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              style: const TextStyle(
                fontSize: 12,
                locale: Locale('en', 'US'),
              ),
              onChanged: (value) {
                setState(() {
                  sampleSentences[key] = value;
                });
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
            onPressed: () {
              setState(() {
                sampleSentences.remove(key);
                _sentenceControllers.removeAt(index);
              });
            },
          ),
        ],
      ),
    );
  }
}
