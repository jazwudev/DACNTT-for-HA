import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';

class CreateProgramPage extends StatefulWidget {
  @override
  _CreateProgramPageState createState() => _CreateProgramPageState();
}

class _CreateProgramPageState extends State<CreateProgramPage> {
  final TextEditingController levelController = TextEditingController();
  final TextEditingController goalsController = TextEditingController();

  Future<void> _createProgram() async {
    try {
      var programData = {
        'userId': 'user123', // ID người dùng
        'level': levelController.text,
        'goals': goalsController.text,
      };
      // Gọi API để tạo chương trình cá nhân
      var result = await ApiService().createPersonalizedProgram(programData);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Program created: ${result['message']}')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Personalized Program'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: levelController,
              decoration: InputDecoration(labelText: 'Level'),
            ),
            TextField(
              controller: goalsController,
              decoration: InputDecoration(labelText: 'Goals'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _createProgram,
              child: Text('Create Program'),
            ),
          ],
        ),
      ),
    );
  }
}
