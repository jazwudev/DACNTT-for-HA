import 'dart:async';

import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/pages/setting_page.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:my_project/Services/authService.dart' as service_auth;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_project/Api/ApiService.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  DateTime _focusedDay =
      DateTime.now(); // Đảm bảo khởi tạo ngày tháng chính xác
  DateTime? _selectedDay;
  List<String> _checkedInDays = [];

  final Map<String, List<String>> _events = {
    '2024-12-10': ['Học toán', 'Làm bài tập Flutter'],
    '2024-12-12': ['Kiểm tra giữa kỳ'],
    '2024-12-15': ['Dự án nhóm'],
  };

  List<String> _getEventsForDay(DateTime day) {
    final formattedDay = day.toIso8601String().split('T')[0];
    return _events[formattedDay] ?? [];
  }

  Future<void> _loadCheckInDays() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _checkedInDays = prefs.getStringList('checkedInDays') ?? [];
    });
  }

  Future<void> _checkIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final formattedDay = _focusedDay
        .toIso8601String()
        .split('T')[0]; // Đảm bảo rằng _focusedDay có giá trị hợp lệ

    if (!_checkedInDays.contains(formattedDay)) {
      setState(() {
        _checkedInDays.add(formattedDay);
      });
      bool success = await prefs.setStringList('checkedInDays', _checkedInDays);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Điểm danh thành công!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Lỗi khi lưu danh sách ngày điểm danh.')),
        );
      }
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Thông báo'),
          content: const Text('Bạn đã điểm danh hôm nay.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void scheduleDailyNotification() {
    final now = DateTime.now();
    final eightPM = DateTime(now.year, now.month, now.day, 20);

    final initialDelay = eightPM.isAfter(now)
        ? eightPM.difference(now)
        : eightPM.add(const Duration(days: 1)).difference(now);

    Timer(initialDelay, () async {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('Không tìm thấy người dùng.');
        return;
      }
      final userId = user.uid;

      Map<String, dynamic> notification = {
        'userId': userId,
        'title': 'Nhắc nhở học tập',
        'message': 'Đừng quên học bài và điểm danh hôm nay!',
        'createdAt': DateTime.now().toIso8601String(),
      };

      bool result = await ApiService().sendNotification(notification);
      if (!result) {
        debugPrint('Gửi thông báo thất bại.');
      }

      Timer.periodic(const Duration(days: 1), (timer) async {
        bool result = await ApiService().sendNotification(notification);
        if (!result) {
          debugPrint('Gửi thông báo thất bại.');
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    _loadCheckInDays();
    scheduleDailyNotification();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final isTodaySelected = _selectedDay != null &&
        _selectedDay!.year == today.year &&
        _selectedDay!.month == today.month &&
        _selectedDay!.day == today.day;

    final User? user = FirebaseAuth.instance.currentUser;
    final service_auth.AuthService authService = service_auth.AuthService();

    if (user == null) {
      return const Center(
        child: Text(
          'Bạn chưa đăng nhập!',
          style: TextStyle(fontSize: 18, color: Colors.red),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(EvaIcons.settings2Outline),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: SizedBox(
        child: Container(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (user.photoURL != null)
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: NetworkImage(user.photoURL!),
                    )
                  else
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.blueAccent,
                      child:
                          Icon(Iconsax.profile, size: 70, color: Colors.white),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    user.displayName ?? 'Không có tên hiển thị',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.email ?? 'Không có email',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "Thành tích",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        10,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            children: [
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.black38.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.black38),
                                ),
                                child: const Icon(
                                  Iconsax.star,
                                  size: 40,
                                  color: Colors.black38,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Hạng ${index + 1}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "Lịch sử học tập",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TableCalendar(
                    focusedDay: _focusedDay,
                    firstDay: DateTime(2020),
                    lastDay: DateTime(2030),
                    calendarFormat: CalendarFormat.month,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                    eventLoader: _getEventsForDay,
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, day, focusedDay) {
                        final formattedDay =
                            day.toIso8601String().split('T')[0];
                        if (_checkedInDays.contains(formattedDay)) {
                          return Container(
                            margin: const EdgeInsets.all(6.0),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              day.day.toString(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_selectedDay != null &&
                      _getEventsForDay(_selectedDay!).isNotEmpty)
                    Column(
                      children: _getEventsForDay(_selectedDay!).map((event) {
                        return ListTile(
                          leading: const Icon(Icons.event_note,
                              color: Colors.blueAccent),
                          title: Text(event),
                        );
                      }).toList(),
                    )
                  else
                    const Text(
                      'Không có sự kiện học tập nào trong ngày này.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  const SizedBox(height: 16),
                  if (isTodaySelected)
                    ElevatedButton(
                      onPressed: _checkIn,
                      child: const Text('Điểm danh ngay'),
                    )
                  else if (_selectedDay != null)
                    const Text(
                      'Chỉ có thể điểm danh vào ngày hiện tại.',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
