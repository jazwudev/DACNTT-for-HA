import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _NotificationsPageState createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late Future<List<Map<String, dynamic>>> notifications;
  late String userId;

  @override
  void initState() {
    super.initState();
    _getUserId();
  }

void _getUserId() async {
  User? user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    setState(() {
      userId = user.uid;
    });
    notifications = ApiService().getNotifications(userId);
  } else {
    setState(() {
      notifications = Future.error("Không có người dùng đăng nhập");
    });
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: notifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            List<Map<String, dynamic>> notifications = snapshot.data!;
            return ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                var notification = notifications[index];
                return ListTile(
                  title: Text(notification['title'] ?? 'Thông báo không có tiêu đề'),
                  subtitle: Text(notification['message'] ?? 'Không có nội dung'),
                  trailing: const Icon(Icons.notifications),
                  onTap: () {
                    // Thực hiện hành động khi nhấn vào thông báo, ví dụ: xem chi tiết
                    if (kDebugMode) {
                      print('Thông báo: ${notification['title']}');
                    }
                  },
                );
              },
            );
          } else {
            return const Center(child: Text('Không có thông báo'));
          }
        },
      ),
    );
  }
}
