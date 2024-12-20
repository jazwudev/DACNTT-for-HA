import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';

class CreateProgramPage extends StatefulWidget {
  const CreateProgramPage({super.key});

  @override
  State<CreateProgramPage> createState() => _CreateProgramPageState();
}

class _CreateProgramPageState extends State<CreateProgramPage> {
  final ApiService apiService = ApiService();
  TextEditingController levelController = TextEditingController();
  TextEditingController goalsController = TextEditingController();
  List<String> selectedLessons = [];
  List<Map<String, String>> schedule = [];
  late Future<List<dynamic>> lessons;

  @override
  void initState() {
    super.initState();
    lessons = ApiService().getAllLessons();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo Chương Trình Mới'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: levelController,
              decoration: const InputDecoration(labelText: 'Mức độ'),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: goalsController,
              decoration: const InputDecoration(labelText: 'Mục tiêu'),
            ),
            const SizedBox(height: 10),

            const Text(
              'Chọn lịch học:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<dynamic>>(
              future: lessons,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No lessons available.');
                } else {
                  var lessonList = snapshot.data!;
                  return Column(
                    children: [
                      DropdownButtonFormField<String>(
                        hint: const Text('Chọn ngày'),
                        items: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday']
                            .map((day) {
                          return DropdownMenuItem<String>(
                            value: day,
                            child: Text(day),
                          );
                        }).toList(),
                        onChanged: (day) {
                          setState(() {
                            schedule.add({'day': day!, 'lesson': ''});
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        hint: const Text('Chọn bài học'),
                        items: lessonList.map((lesson) {
                          return DropdownMenuItem<String>(
                            value: lesson['id'],
                            child: Text(lesson['title'] ?? 'No title'),
                          );
                        }).toList(),
                        onChanged: (lessonId) {
                          setState(() {
                            if (lessonId != null && schedule.isNotEmpty) {
                              schedule[schedule.length - 1]['lesson'] = lessonId;
                              selectedLessons.add(lessonId);
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      ListView.builder(
                        shrinkWrap: true,
                        itemCount: schedule.length,
                        itemBuilder: (context, index) {
                          var item = schedule[index];
                          return ListTile(
                            title: Text('${item['day']} - ${item['lesson']}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                setState(() {
                                  selectedLessons.remove(item['lesson']);
                                  schedule.removeAt(index);
                                });
                              },
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _createProgram,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
              child: const Text('Tạo'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createProgram() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String userId = user.uid;
        String level = levelController.text;
        String goals = goalsController.text;

        if (schedule.isEmpty) {
          _showSnackBar('Bạn cần chọn ít nhất một bài học cho lịch học');
          return;
        }

        await apiService.createProgram({
          'userId': userId,
          'level': level,
          'goals': goals,
          'schedule': schedule.map((item) {
            return {'day': item['day'], 'lesson': item['lesson']};
          }).toList(),
          'lessonIds': selectedLessons,
        });

        Navigator.pop(context);
      } else {
        _showSnackBar('Chưa có người dùng đăng nhập');
      }
    } catch (error) {
      _showSnackBar('Lỗi khi tạo chương trình: $error');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
