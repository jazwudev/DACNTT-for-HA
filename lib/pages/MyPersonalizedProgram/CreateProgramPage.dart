// ignore_for_file: use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';

class CreateProgramPage extends StatefulWidget {
  final Map<String, dynamic>? existingProgram;

  const CreateProgramPage({super.key, this.existingProgram});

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
    lessons = apiService.getAllLessons();

    if (widget.existingProgram != null) {
      _initializeExistingProgram();
    }
  }

  void _initializeExistingProgram() {
    levelController.text = widget.existingProgram!['level'] ?? '';
    goalsController.text = widget.existingProgram!['goals'] ?? '';

    // Explicitly cast the list items to Map<String, String>
    schedule = (widget.existingProgram!['schedule'] as List)
        .map((item) => {
              'day': item['day'].toString(),
              'lesson': item['lesson'].toString(),
              'lessonTime': item['lessonTime']?.toString() ?? '', // Safely handle null
            })
        .toList();

    selectedLessons = schedule.map((item) => item['lesson'] ?? '').toList();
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
            _buildTextField(levelController, 'Mức độ'),
            const SizedBox(height: 10),
            _buildTextField(goalsController, 'Mục tiêu'),
            const SizedBox(height: 10),
            const Text(
              'Chọn lịch học:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildLessonSelection(),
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

  TextField _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
    );
  }

  Widget _buildLessonTimePicker(int index) {
    TextEditingController timeController = TextEditingController();

    // Kiểm tra xem có sẵn lessonTime trong schedule không, nếu có thì hiển thị
    if (schedule[index].containsKey('lessonTime')) {
      timeController.text = schedule[index]['lessonTime']!;
    }

    return Row(
      children: [
        const Text('Chọn thời gian:'),
        IconButton(
          icon: const Icon(Icons.access_time),
          onPressed: () async {
            // Chọn thời gian
            TimeOfDay? time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(DateTime.now()),
            );

            if (time != null) {
              setState(() {
                String formattedTime = time.format(context);
                schedule[index]['lessonTime'] = formattedTime;
                timeController.text = formattedTime;
              });
            }
          },
        ),
        Expanded(
          child: TextField(
            controller: timeController,
            readOnly: true,
            decoration: const InputDecoration(hintText: 'Thời gian học'),
          ),
        ),
      ],
    );
  }

  Widget _buildLessonSelection() {
    return FutureBuilder<List<dynamic>>(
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
              _buildDropdown(day: 'Chọn ngày', items: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'], onChanged: _onDayChanged),
              const SizedBox(height: 10),
              _buildDropdown(day: 'Chọn bài học', 
              items: List<String>.from(lessonList.map((lesson) => lesson['title'] ?? 'No title')), 
              onChanged: _onLessonChanged),
              const SizedBox(height: 10),

              // Thêm trường nhập thời gian
              if (schedule.isNotEmpty && schedule.last['lesson'] != '')
                _buildLessonTimePicker(schedule.length - 1),

              const SizedBox(height: 10),
              _buildScheduleList(),
            ],
          );
        }
      },
    );
  }

  DropdownButtonFormField<String> _buildDropdown({required String day, required List<String> items, required Function(String?) onChanged}) {
    return DropdownButtonFormField<String>(
      hint: Text(day),
      items: items.map((day) {
        return DropdownMenuItem<String>(
          value: day,
          child: Text(day),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  void _onDayChanged(String? day) {
    setState(() {
      schedule.add({'day': day!, 'lesson': ''});
    });
  }

  void _onLessonChanged(String? lessonId) {
    setState(() {
      if (lessonId != null && schedule.isNotEmpty) {
        schedule[schedule.length - 1]['lesson'] = lessonId;
        selectedLessons.add(lessonId);
      }
    });
  }

  ListView _buildScheduleList() {
    return ListView.builder(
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
    );
  }

  Future<void> _createProgram() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String userId = user.uid;
        String level = levelController.text;
        String goals = goalsController.text;

        if (level.isEmpty || goals.isEmpty || schedule.isEmpty || selectedLessons.isEmpty) {
          _showSnackBar('Vui lòng điền đầy đủ thông tin');
          return;
        }

        final response = await apiService.createProgram({
          'userId': userId,
          'level': level,
          'goals': goals,
          'schedule': schedule.map((item) {
            return {
              'day': item['day'],
              'lesson': item['lesson'],
              'lessonTime': item['lessonTime'] ?? DateTime.now().toIso8601String(),
            };
          }).toList(),
          'lessonIds': selectedLessons,
        });

        if (response['statusCode'] == 201) {
          Map<String, dynamic> notification = {
            'userId': userId,
            'title': 'Thông báo chương trình học',
            'message': 'Chương trình học của bạn đã được tạo thành công!',
            'createdAt': DateTime.now().toIso8601String(),
          };


          // Gửi thông báo
          bool success = await apiService.sendNotification(notification);

          if (success) {
            _showSnackBar('Thông báo đã được gửi.');
          } else {
            _showSnackBar('Lỗi khi gửi thông báo.');
          }

          // Quay lại trang trước
          Navigator.pop(context);
        } else {
          _showSnackBar('Lỗi khi tạo chương trình: ${response['message']}');
        }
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
