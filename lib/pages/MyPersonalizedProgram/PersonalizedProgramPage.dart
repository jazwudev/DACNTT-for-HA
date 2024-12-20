import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/MyPersonalizedProgram/CreateProgramPage.dart';

class PersonalizedProgramPage extends StatefulWidget {
  const PersonalizedProgramPage({super.key});

  @override
  State<PersonalizedProgramPage> createState() => _PersonalizedProgramPageState();
}

class _PersonalizedProgramPageState extends State<PersonalizedProgramPage> {
  final ApiService apiService = ApiService();
  bool isLoading = true;
  Map<String, dynamic>? programData;

  @override
  void initState() {
    super.initState();
    _fetchProgramData();
  }

  Future<void> _fetchProgramData() async {
    setState(() {
      isLoading = true;
    });
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String userId = user.uid;
        final data = await apiService.getProgram(userId);
        setState(() {
          programData = data;
          isLoading = false;
        });
      } else {
        _showSnackBar('Chưa có người dùng đăng nhập');
        setState(() {
          isLoading = false;
        });
      }
    } catch (error) {
      _showSnackBar('Lỗi khi lấy dữ liệu chương trình: $error');
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chương Trình Của Tôi'),
        backgroundColor: Colors.blueAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : programData == null
              ? _buildEmptyProgram()
              : _buildProgramDetails(),
    );
  }

  Widget _buildEmptyProgram() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Bạn chưa có chương trình nào!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateProgramPage()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text('Tạo Chương Trình Mới'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgramDetails() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            margin: const EdgeInsets.only(bottom: 20),
            elevation: 5,
            color: Colors.blue[50],
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mức độ: ${programData!['level']}'),
                  Text('Mục tiêu: ${programData!['goals']}'),
                  const SizedBox(height: 10),
                  const Text('Lịch học:'),
                  ..._buildScheduleList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildScheduleList() {
    List<Widget> scheduleWidgets = [];
    for (var item in programData!['schedule']) {
      scheduleWidgets.add(Text('${item['day']}: ${item['lesson']}'));
    }
    return scheduleWidgets;
  }
}
