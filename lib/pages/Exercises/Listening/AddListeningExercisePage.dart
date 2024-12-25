import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart'; // Thư viện để chọn tệp
import 'package:my_project/Api/ApiService.dart'; // Đường dẫn đến ApiService của bạn

class UploadExercisePage extends StatefulWidget {
  @override
  _UploadExercisePageState createState() => _UploadExercisePageState();
}

class _UploadExercisePageState extends State<UploadExercisePage> {
  File? _audioFile; // Biến để lưu trữ tệp âm thanh đã chọn

  // Chọn tệp từ thiết bị
  Future<void> _pickFile() async {
    // Sử dụng FilePicker để chọn tệp âm thanh
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a'], // Chỉ cho phép các định dạng âm thanh
    );

    if (result != null) {
      setState(() {
        _audioFile = File(result.files.single.path!); // Lưu trữ tệp đã chọn
      });
    } else {
      print('No file selected');
    }
  }

  // Hàm tải tệp lên API
  Future<void> _uploadFile() async {
    if (_audioFile == null) {
      print("No file selected");
      return;
    }

    ApiService apiService = ApiService();

    var result = await apiService.addListeningExercise(
      _audioFile!, // Tệp âm thanh
      'Sample Title',  // Tiêu đề bài tập
      'Intermediate',  // Mức độ bài tập
      'Sample Transcript',  // Transcript bài tập
      'What is the main idea?',  // Câu hỏi bài tập
    );

    if (result['error'] != null) {
      // Hiển thị lỗi nếu có
      print('Error: ${result['error']}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload file: ${result['error']}')),
      );
    } else {
      // Hiển thị URL của file đã tải lên
      print('File uploaded successfully, URL: ${result['url']}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File uploaded successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Upload Listening Exercise'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hiển thị tên tệp đã chọn
              if (_audioFile != null) ...[
                Text(
                  'Selected file: ${_audioFile!.path.split('/').last}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
              ],
              // Nút chọn tệp
              ElevatedButton(
                onPressed: _pickFile,
                child: Text('Pick Audio File'),
              ),
              SizedBox(height: 20),
              // Nút tải lên tệp
              ElevatedButton(
                onPressed: _uploadFile,
                child: Text('Upload Exercise'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
