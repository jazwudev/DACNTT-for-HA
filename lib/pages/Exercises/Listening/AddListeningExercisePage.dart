import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:my_project/Api/ApiService.dart';

class AddListeningExercisePage extends StatefulWidget {
  const AddListeningExercisePage({super.key});

  @override
  _AddListeningExercisePageState createState() => _AddListeningExercisePageState();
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
        // Add your logic to upload the file here
        // For example, you can upload the file to your server or storage service

        await apiService.addListeningExercise({
          "title": title,
          "audioUrl": selectedFilePath, // Replace this with the uploaded file URL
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

  Future<void> selectFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result != null) {
      setState(() {
        selectedFilePath = result.files.single.path;
      });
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
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value!.isEmpty ? 'Title is required' : null,
                onSaved: (value) => title = value!,
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedFilePath ?? 'No file selected',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.attach_file),
                    onPressed: selectFile,
                  ),
                ],
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Level'),
                validator: (value) => value!.isEmpty ? 'Level is required' : null,
                onSaved: (value) => level = value!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Transcript'),
                maxLines: 3,
                onSaved: (value) => transcript = value!,
              ),
              const SizedBox(height: 20),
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
