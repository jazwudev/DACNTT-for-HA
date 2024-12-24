import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/MyPersonalizedProgram/CreateProgramPage.dart';

class PersonalizedProgramPage extends StatefulWidget {
  const PersonalizedProgramPage({super.key});

  @override
  State<PersonalizedProgramPage> createState() =>
      _PersonalizedProgramPageState();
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
      _showSnackBar('Không thể tải dữ liệu. Vui lòng kiểm tra kết nối mạng!');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _updateUserProgress() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String userId = user.uid;
        final progress = programData?['progress'];
        if (progress != null && progress['completedLessons'] < progress['totalLessons']) {
          int newCompletedLessons = progress['completedLessons'] + 1;
          int totalLessons = progress['totalLessons'];

          await apiService.updateProgress(userId, {
            'completedLessons': newCompletedLessons,
            'totalLessons': totalLessons,
          });

          setState(() {
            programData!['progress']['completedLessons'] = newCompletedLessons;
          });
          _showSnackBar('Tiến độ học tập đã được cập nhật!');

          // Gửi thông báo
          Map<String, dynamic> notification = {
            'title': 'Cập nhật tiến độ học',
            'body': 'Bạn đã hoàn thành bài học $newCompletedLessons / $totalLessons!',
            'userId': userId, // Thêm thông tin người dùng
          };
          await apiService.sendNotification(notification);
        }
      } else {
        _showSnackBar('Chưa có người dùng đăng nhập.');
      }
    } catch (error) {
      _showSnackBar('Lỗi khi cập nhật tiến độ: $error');
    }
  }

  Future<void> _deleteProgram() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String userId = user.uid;
        await apiService.deleteProgram(userId);
        setState(() {
          programData = null;
        });
        _showSnackBar('Chương trình đã được xóa thành công!');

        // Gửi thông báo
        Map<String, dynamic> notification = {
          'title': 'Chương trình đã được xóa',
          'body': 'Chương trình học của bạn đã bị xóa.',
          'userId': userId, // Thêm thông tin người dùng
        };
        await apiService.sendNotification(notification);
      } else {
        _showSnackBar('Chưa có người dùng đăng nhập');
      }
    } catch (error) {
      _showSnackBar('Lỗi khi xóa chương trình: $error');
    }
  }

  Future<void> _confirmDeleteProgram() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text('Bạn có chắc chắn muốn xóa chương trình này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (shouldDelete == true) {
      _deleteProgram();
    }
  }

  Future<void> _checkAndSendNotificationForSchedule() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String userId = user.uid;
        final schedule = programData?['schedule'] ?? [];

        // Lấy thời gian hiện tại
        final currentTime = DateTime.now();
        bool sentNotification = false;

        for (var item in schedule) {
          final String scheduledDay = item['day'] ?? '';
          final String scheduledTime = item['time'] ?? '';

          // Chuyển đổi thời gian trong lịch học thành đối tượng DateTime
          DateTime scheduledDateTime = _getScheduledDateTime(scheduledDay, scheduledTime);

          if (_isSameTime(currentTime, scheduledDateTime)) {
            // Gửi thông báo khi đến thời gian
            Map<String, dynamic> notification = {
              'title': 'Đến giờ làm bài!',
              'body': 'Bây giờ là thời gian để làm bài "${item['lesson']}".',
              'userId': userId, // Thêm thông tin người dùng
            };
            await apiService.sendNotification(notification);
            sentNotification = true;
            break;
          }
        }

        if (!sentNotification) {
          _showSnackBar('Chưa đến giờ làm bài.');
        }
      } else {
        _showSnackBar('Chưa có người dùng đăng nhập.');
      }
    } catch (error) {
      _showSnackBar('Lỗi khi kiểm tra lịch học: $error');
    }
  }

  // Hàm chuyển đổi ngày giờ từ chuỗi sang DateTime
  DateTime _getScheduledDateTime(String day, String time) {
    final format = DateFormat("yyyy-MM-dd HH:mm");
    final currentYear = DateTime.now().year;
    final currentMonth = DateTime.now().month;
    final currentDay = DateTime.now().day;

    // Giả sử bạn có cách để xác định ngày trong tuần và chuyển thành ngày thực tế
    String formattedDate = '$currentYear-$currentMonth-$currentDay $time';
    return format.parse(formattedDate);
  }

  // Hàm kiểm tra nếu thời gian hiện tại trùng với thời gian đã lên lịch
  bool _isSameTime(DateTime currentTime, DateTime scheduledTime) {
    return currentTime.year == scheduledTime.year &&
           currentTime.month == scheduledTime.month &&
           currentTime.day == scheduledTime.day &&
           currentTime.hour == scheduledTime.hour &&
           currentTime.minute == scheduledTime.minute;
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
      body: RefreshIndicator(
        onRefresh: _fetchProgramData,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : programData == null
                ? _buildEmptyProgram()
                : _buildProgramDetails(),
      ),
    );
  }

  Widget _buildEmptyProgram() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Bạn chưa có chương trình nào!',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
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
    final progress = programData?['progress'];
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
                  Text('Mức độ: ${programData?['level'] ?? 'Không xác định'}'),
                  Text('Mục tiêu: ${programData?['goals'] ?? 'Không xác định'}'),
                  const SizedBox(height: 10),
                  _buildProgress(),
                  const SizedBox(height: 10),
                  const Text('Lịch học:'),
                  ..._buildScheduleList(),
                ],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateProgramPage(existingProgram: programData),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text('Chỉnh sửa chương trình'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _confirmDeleteProgram,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Xóa chương trình'),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildProgress() {
    final progress = programData?['progress'];
    if (progress == null) {
      return const Text('Tiến độ học: Không xác định');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tiến độ học:'),
        LinearProgressIndicator(
          value: progress['completedLessons'] / progress['totalLessons'],
          backgroundColor: Colors.grey[300],
          color: progress['completedLessons'] == progress['totalLessons']
              ? Colors.green
              : Colors.blueAccent,
        ),
        Text(
          '${progress['completedLessons']} / ${progress['totalLessons']} bài học đã hoàn thành',
        ),
      ],
    );
  }

  List<Widget> _buildScheduleList() {
    final schedule = programData?['schedule'] ?? [];
    if (schedule.isEmpty) {
      return [const Text('Không có lịch học.')];
    }
    return schedule.map<Widget>((item) {
      final day = item['day'] ?? 'Không xác định';
      final lesson = item['lesson'] ?? 'Không xác định';
      final progress = programData?['progress'];

      bool isCompleted = progress != null && progress['completedLessons'] > 0;

      return ListTile(
        title: Text('$day: $lesson'),
        trailing: Icon(
          isCompleted ? Icons.check_circle : Icons.circle,
          color: isCompleted ? Colors.green : Colors.grey,
        ),
        onTap: () {
          if (!isCompleted) {
            _updateUserProgress();
          }
        },
      );
    }).toList();
  }
}
