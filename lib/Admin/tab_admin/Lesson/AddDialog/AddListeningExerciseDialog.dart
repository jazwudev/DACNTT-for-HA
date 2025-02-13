import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:zap/Api/AdminService.dart';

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

class AddListeningExerciseDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddExercise;

  const AddListeningExerciseDialog({super.key, required this.onAddExercise});

  @override
  AddListeningExerciseDialogState createState() =>
      AddListeningExerciseDialogState();
}

class AddListeningExerciseDialogState
    extends State<AddListeningExerciseDialog> {
  late String id;
  late String level;
  late String transcript;
  Uint8List? audioFile;

  final Map<String, dynamic> answers = {
    "gap_fill": [],
    "matching": [],
    "true_or_false": [],
    "multiple_choice": [],
  };

  final Map<String, dynamic> exercises = {
    "discussion": {
      "questions": [],
    },
    "gap_fill": {
      "instructions": '',
      "questions": [],
      "word_box": [],
    },
    "matching": {
      "instructions": '',
      "words": [],
    },
    "vocabulary_box": {
      "instructions": '',
    },
    "true_or_false": {
      "instructions": '',
      "questions": [],
    },
    "multiple_choice": {
      "instructions": '',
      "questions": [],
    },
  };

  final List<String> exerciseTypes = [
    'Discussion',
    'Gap Fill',
    'Matching',
    'True or False',
    'Multiple Choice',
    'Vocabulary Box',
  ];

  List<String> selectedExerciseTypes = [];

  @override
  void initState() {
    super.initState();
    id = '';
    level = '';
    transcript = '';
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
        'Thêm bài tập Listening',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 600,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('ID', (value) => id = value),
              const SizedBox(height: 12),
              _buildTextField('Cấp độ', (value) => level = value),
              const SizedBox(height: 12),
              _buildTextField('Chuyển ngữ', (value) => transcript = value),
              const SizedBox(height: 12),
              _buildMultiSelectDropdown('Chọn loại bài tập', exerciseTypes,
                  (List<String?>? values) {
                setState(() {
                  selectedExerciseTypes =
                      values?.whereType<String>().toList() ?? [];
                });
              }),
              const SizedBox(height: 12),
              if (selectedExerciseTypes.contains('Discussion'))
                _buildTextField('Câu hỏi thảo luận (phân cách bằng dấu phẩy)',
                    (value) {
                  exercises['discussion']['questions'] = value.split(',');
                }),
              if (selectedExerciseTypes.contains('Gap Fill')) ...[
                _buildTextField('Hướng dẫn Điền từ', (value) {
                  exercises['gap_fill']['instructions'] = value;
                }),
                const SizedBox(height: 12),
                _buildTextField('Câu hỏi Điền từ (phân cách bằng dấu phẩy)',
                    (value) {
                  exercises['gap_fill']['questions'] = value.split(',');
                }),
                const SizedBox(height: 12),
                _buildTextField('Hộp từ Điền từ (phân cách bằng dấu phẩy)',
                    (value) {
                  exercises['gap_fill']['word_box'] = value.split(',');
                }),
                const SizedBox(height: 12),
                _buildTextField('Đáp án Điền từ (phân cách bằng dấu phẩy)',
                    (value) {
                  answers['gap_fill'] = value.split(',');
                }),
              ],
              if (selectedExerciseTypes.contains('Matching')) ...[
                _buildTextField('Hướng dẫn Ghép nghĩa', (value) {
                  exercises['matching']['instructions'] = value;
                }),
                const SizedBox(height: 12),
                _buildTextField(
                    'Danh sách từ Ghép nghĩa (phân cách bằng dấu phẩy)',
                    (value) {
                  exercises['matching']['words'] = value.split(',');
                }),
                const SizedBox(height: 12),
                _buildTextField('Đáp án Ghép nghĩa (phân cách bằng dấu phẩy)',
                    (value) {
                  answers['matching'] = value.split(',');
                }),
              ],
              if (selectedExerciseTypes.contains('True or False')) ...[
                _buildTextField('Hướng dẫn True or False', (value) {
                  exercises['true_or_false']['instructions'] = value;
                }),
                const SizedBox(height: 12),
                _buildTextField(
                    'Câu hỏi True or False (phân cách bằng dấu phẩy)', (value) {
                  exercises['true_or_false']['questions'] = value.split(',');
                }),
                const SizedBox(height: 12),
                _buildTextField(
                    'Đáp án True or False (phân cách bằng dấu phẩy)', (value) {
                  answers['true_or_false'] = value.split(',');
                }),
              ],
              if (selectedExerciseTypes.contains('Multiple Choice')) ...[
                _buildTextField('Hướng dẫn Multiple Choice', (value) {
                  exercises['multiple_choice']['instructions'] = value;
                }),
                const SizedBox(height: 12),
                _buildTextField(
                    'Câu hỏi Multiple Choice (phân cách bằng dấu phẩy)',
                    (value) {
                  exercises['multiple_choice']['questions'] = value.split(',');
                }),
                const SizedBox(height: 12),
                _buildTextField(
                    'Đáp án Multiple Choice (phân cách bằng dấu phẩy)',
                    (value) {
                  answers['multiple_choice'] = value.split(',');
                }),
              ],
              if (selectedExerciseTypes.contains('Vocabulary Box'))
                _buildTextField('Hướng dẫn Vocabulary Box', (value) {
                  exercises['vocabulary_box']['instructions'] = value;
                }),
              const SizedBox(height: 12),
              _buildAudioPicker(),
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
            if (id.isEmpty || level.isEmpty || transcript.isEmpty) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')),
              );
              return;
            }

            final List<Map<String, dynamic>> exercisesArray = [];
            if (selectedExerciseTypes.contains('Discussion') &&
                exercises['discussion'] != null) {
              exercisesArray.add({
                'type': 'discussion',
                'questions': exercises['discussion']['questions'] ?? [],
              });
            }
            if (selectedExerciseTypes.contains('Gap Fill') &&
                exercises['gap_fill'] != null) {
              exercisesArray.add({
                'type': 'gap_fill',
                'instructions': exercises['gap_fill']['instructions'] ?? '',
                'questions': exercises['gap_fill']['questions'] ?? [],
                'word_box': exercises['gap_fill']['word_box'] ?? [],
              });
            }
            if (selectedExerciseTypes.contains('Matching') &&
                exercises['matching'] != null) {
              exercisesArray.add({
                'type': 'matching',
                'instructions': exercises['matching']['instructions'] ?? '',
                'words': exercises['matching']['words'] ?? [],
              });
            }
            if (selectedExerciseTypes.contains('True or False') &&
                exercises['true_or_false'] != null) {
              exercisesArray.add({
                'type': 'true_or_false',
                'instructions':
                    exercises['true_or_false']['instructions'] ?? '',
                'questions': exercises['true_or_false']['questions'] ?? [],
              });
            }
            if (selectedExerciseTypes.contains('Multiple Choice') &&
                exercises['multiple_choice'] != null) {
              exercisesArray.add({
                'type': 'multiple_choice',
                'instructions':
                    exercises['multiple_choice']['instructions'] ?? '',
                'questions': exercises['multiple_choice']['questions'] ?? [],
              });
            }
            if (selectedExerciseTypes.contains('Vocabulary Box') &&
                exercises['vocabulary_box'] != null) {
              exercisesArray.add({
                'type': 'vocabulary_box',
                'instructions':
                    exercises['vocabulary_box']['instructions'] ?? '',
              });
            }

            final exerciseData = {
              'title': id,
              'level': level,
              'transcript': transcript,
              'exercises': exercisesArray,
              'answers': answers,
              'audioFile': audioFile,
            };

            try {
              final response = await AdminService.addListeningExercise(
                title: id,
                level: level,
                transcript: transcript,
                exercises: exercisesArray,
                answers: answers,
                audioFile: audioFile,
              );

              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content:
                        Text('Thêm bài tập thành công: ${response['id']}')),
              );

              widget.onAddExercise(exerciseData);

              if (!context.mounted) return;
              Navigator.of(context).pop();
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Lỗi khi thêm bài tập: $e')),
              );
            }
          },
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

  Widget _buildTextField(String label, Function(String) onChanged,
      {String? initialValue}) {
    return SizedBox(
      height: 40,
      child: TextFormField(
        controller: TextEditingController(text: initialValue),
        cursorColor: Color(0xFF1c49ff),
        decoration: commonInputDecoration(label),
        style: const TextStyle(fontSize: 10),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildMultiSelectDropdown(
      String label, List<String> items, Function(List<String?>?) onChanged) {
    return MultiSelectChipField<String?>(
      title: Text(label, style: const TextStyle(fontSize: 10)),
      items: items.map((e) => MultiSelectItem<String?>(e, e)).toList(),
      onTap: (values) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {
            selectedExerciseTypes = values.whereType<String>().toList();
          });
        });
      },
      initialValue: selectedExerciseTypes,
    );
  }

  Widget _buildAudioPicker() {
    return ElevatedButton(
      onPressed: () async {
        final result =
            await FilePicker.platform.pickFiles(type: FileType.audio);
        if (result != null) {
          final file = result.files.single;
          setState(() {
            audioFile = file.bytes;
          });
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        textStyle: const TextStyle(fontSize: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      child: Text(
          audioFile == null ? 'Chọn tệp âm thanh' : 'Tệp âm thanh đã chọn',
          style: const TextStyle(fontSize: 10, color: Colors.white)),
    );
  }
}
