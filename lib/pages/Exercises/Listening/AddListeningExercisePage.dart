import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:my_project/Api/ApiService.dart';

class AddListeningExercisePage extends StatefulWidget {
  const AddListeningExercisePage({super.key});

  @override
  _AddListeningExercisePageState createState() =>
      _AddListeningExercisePageState();
}

class _AddListeningExercisePageState extends State<AddListeningExercisePage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();

  String title = '';
  String audioUrl = '';
  String level = '';
  String transcript = '';
  List<Map<String, String>> questions = [];
  String? selectedFilePath;

  // Hàm thêm bài tập
  Future<void> addExercise() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (selectedFilePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an audio file')),
        );
        return;
      }

      try {
        // Thêm bài tập với thông tin đã nhập và tệp âm thanh đã chọn
        await apiService.addListeningExercise({
          "title": title,
          "audioUrl": selectedFilePath, // Đường dẫn tệp âm thanh đã chọn
          "level": level,
          "transcript": transcript,
          "questions": questions,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exercise added successfully!')),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  // Hàm chọn tệp âm thanh
  Future<void> selectFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio, // Chỉ chọn tệp âm thanh
    );

    if (result != null) {
      setState(() {
        selectedFilePath = result.files.single.path; // Lưu đường dẫn tệp
      });
    } else {
      debugPrint('No file selected');
    }
  }

  // Hàm chọn tệp với biểu tượng tải lên
  Future<void> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null) {
        final file = result.files.single;
        print('File selected: ${file.name}');
      } else {
        print('No file selected');
      }
    } catch (e) {
      print('Error picking file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Listening Exercise'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Trường nhập tiêu đề
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) =>
                    value!.isEmpty ? 'Title is required' : null,
                onSaved: (value) => title = value!,
              ),
              // Phần hiển thị và chọn tệp âm thanh
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedFilePath ??
                          'No file selected', // Hiển thị tên tệp
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.attach_file),
                    onPressed: selectFile, // Gọi phương thức chọn tệp
                  ),
                  IconButton(
                    icon: const Icon(Icons.cloud_upload), 
                    onPressed: pickFile, // Gọi phương thức tải lên
                  ),
                ],
              ),
              // Trường nhập level
              TextFormField(
                decoration: const InputDecoration(labelText: 'Level'),
                validator: (value) =>
                    value!.isEmpty ? 'Level is required' : null,
                onSaved: (value) => level = value!,
              ),
              // Trường nhập transcript
              TextFormField(
                decoration: const InputDecoration(labelText: 'Transcript'),
                maxLines: 3,
                onSaved: (value) => transcript = value!,
              ),
              const SizedBox(height: 20),
              // Nút thêm bài tập
              ElevatedButton(
                onPressed: addExercise,
                child: const Text('Add Exercise'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
