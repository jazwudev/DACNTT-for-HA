import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Mobile_Screen/LoginOptionScreen%20.dart';
import 'package:my_project/pages/setting_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:my_project/Services/authService.dart' as service_auth;
import 'package:my_project/Api/ApiService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceModel {
  final String userId;
  final String date;
  final DateTime timestamp;

  AttendanceModel({
    required this.userId,
    required this.date,
    required this.timestamp,
  });

  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return AttendanceModel(
      userId: data['userId'],
      date: data['date'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': date,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<String> _checkedInDays = [];
  int _attendanceStreak = 0;
  String? _userId;
  bool isLoading = true;
  Map<String, dynamic>? userData;


  @override
  void initState() {
    super.initState();
    _scheduleDailyNotification();
    loadUserInfo();
  _loadAttendanceData();
  }


  final Map<String, List<String>> _events = {
    '2024-12-10': ['Học toán', 'Làm bài tập Flutter'],
    '2024-12-12': ['Kiểm tra giữa kỳ'],
    '2024-12-15': ['Dự án nhóm'],
  };

  List<String> _getEventsForDay(DateTime day) {
    final formattedDay = day.toIso8601String().split('T')[0];
    return _events[formattedDay] ?? [];
  }

  Future<void> _loadAttendanceData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        print('Bắt đầu tải dữ liệu điểm danh');
        print('User ID: ${user.uid}');

        final querySnapshot = await FirebaseFirestore.instance
            .collection('attendance')
            .where('userId', isEqualTo: user.uid)
            .orderBy('timestamp', descending: true)
            .limit(10) // Giới hạn số lượng bản ghi
            .get();


        print('Tổng số bản ghi điểm danh: ${querySnapshot.docs.length}');

        List<AttendanceModel> attendances = querySnapshot.docs
            .map((doc) => AttendanceModel.fromFirestore(doc))
            .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

        for (var attendance in attendances) {
          print('Ngày điểm danh: ${attendance.date}, Timestamp: ${attendance.timestamp}');
        }

        setState(() {
          _checkedInDays = attendances.map((attendance) => attendance.date).toList();

          print('Các ngày đã điểm danh: $_checkedInDays');

          _calculateAttendanceStreak(attendances);
        });
      } catch (e) {
        print('Lỗi tải dữ liệu điểm danh: $e');

        if (e is FirebaseException) {
          print('Chi tiết lỗi Firebase: ${e.code}');
          print('Thông báo lỗi: ${e.message}');
        }
      }
    } else {
      print('Không có người dùng đăng nhập');
    }
  }

  void _calculateAttendanceStreak(List<AttendanceModel> attendances) {
    if (attendances.isEmpty) {
      _attendanceStreak = 0;
      return;
    }

    // Sắp xếp attendances theo ngày tăng dần
    attendances.sort((a, b) =>
        DateTime.parse(a.date).compareTo(DateTime.parse(b.date)));

    int streak = 1;
    DateTime lastCheckedDay = DateTime.parse(attendances.last.date);
    DateTime today = DateTime.now();

    // Kiểm tra xem ngày cuối cùng có phải là hôm nay không
    bool isLastAttendanceToday =
        lastCheckedDay.year == today.year &&
            lastCheckedDay.month == today.month &&
            lastCheckedDay.day == today.day;

    if (!isLastAttendanceToday) {
      return;
    }

    // Đi ngược lại để tính streak
    for (int i = attendances.length - 2; i >= 0; i--) {
      DateTime currentDay = DateTime.parse(attendances[i].date);
      DateTime nextDay = DateTime.parse(attendances[i + 1].date);

      // Kiểm tra xem các ngày có liên tiếp không
      if (nextDay.difference(currentDay).inDays == 1) {
        streak++;
      } else {
        break;
      }
    }

    _attendanceStreak = streak;
  }




  Future<void> _checkIn() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      print('❌ Không thể điểm danh - Chưa đăng nhập');
      return;
    }

    final formattedDay = _focusedDay.toIso8601String().split('T')[0];
    print('📅 Ngày điểm danh: $formattedDay');
    // Kiểm tra xem đã điểm danh chưa
    bool alreadyCheckedIn = _checkedInDays.contains(formattedDay);
    print('✅ Đã điểm danh chưa: $alreadyCheckedIn');
    if (!alreadyCheckedIn) {
      try {
        // Tạo bản ghi điểm danh mới
        AttendanceModel attendanceRecord = AttendanceModel(
          userId: user.uid,
          date: formattedDay,
          timestamp: DateTime.now(),
        );

        // Lưu vào Firestore
        await FirebaseFirestore.instance
            .collection('attendance')
            .add(attendanceRecord.toMap());

        // Gửi thông báo điểm danh thành công
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Điểm danh thành công! Chuỗi điểm danh: $_attendanceStreak'),
          ),
        );

        // Làm mới dữ liệu
        await _loadAttendanceData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi điểm danh: $e')),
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

  void _scheduleDailyNotification() {
    final now = DateTime.now();
    final eightPM = DateTime(now.year, now.month, now.day, 20);

    final initialDelay = eightPM.isAfter(now)
        ? eightPM.difference(now)
        : eightPM.add(const Duration(days: 1)).difference(now);

    Timer(initialDelay, () async {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      Map<String, dynamic> notification = {
        'userId': user.uid,
        'title': 'Nhắc nhở học tập',
        'message': 'Đừng quên học bài và điểm danh hôm nay!',
        'createdAt': DateTime.now().toIso8601String(),
      };

      await ApiService().sendNotification(notification);
    });
  }
  final User? user = FirebaseAuth.instance.currentUser;
  Map<String, dynamic>? userToMap(User? user) {
    if (user == null) return null;

    return {
      'uid': user.uid,
      'email': user.email,
      'displayName': user.displayName,
      'photoURL': user.photoURL,
      'phoneNumber': user.phoneNumber,
      'isAnonymous': user.isAnonymous,
      'providerData': user.providerData.map((e) => {
        'providerId': e.providerId,
        'uid': e.uid,
        'displayName': e.displayName,
        'email': e.email,
        'photoURL': e.photoURL,
      }).toList(),
    };
  }

  Future<void> loadUserInfo() async {
  setState(() {
    isLoading = true;
  });

  try {
    // Thực hiện công việc bất đồng bộ trước
    Map<String, dynamic>? userInfo;
    if (user == null) {
      userInfo = await getUserInfoFromSharedPreferences();
    } else {
      userInfo = userToMap(user);
    }

    // Sau khi công việc bất đồng bộ hoàn thành, cập nhật lại giao diện
    setState(() {
      userData = userInfo;
      isLoading = false;
    });
  } catch (e) {
    print('Error loading user info: $e');
    setState(() {
      isLoading = false;
    });
  }
}



  Future<Map<String, dynamic>?> getUserInfoFromSharedPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Kiểm tra trạng thái đăng nhập
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (!isLoggedIn) {
      print(' Người dùng chưa đăng nhập.');
      return null;
    }

    // Lấy thông tin người dùng dưới dạng chuỗi JSON
    String? userInfoJson = prefs.getString('userInfo');
    if (userInfoJson != null) {
      // Chuyển đổi chuỗi JSON thành Map
      Map<String, dynamic> userInfo = jsonDecode(userInfoJson);
      return userInfo;
    }

    print(' Không tìm thấy thông tin người dùng.');
    return null;
  }


  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final isTodaySelected = _selectedDay != null &&
        _selectedDay!.year == today.year &&
        _selectedDay!.month == today.month &&
        _selectedDay!.day == today.day;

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
        body:
        isLoading
            ? const Center(child: CircularProgressIndicator())
            :SizedBox(
          child: Container(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16),
              child: SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Phần avatar và thông tin người dùng
                      if (userData?["photoURL"] != null)
                        CircleAvatar(
                          radius: 30,
                          backgroundImage: NetworkImage(userData?["photoURL"]),
                        )
                      else
                        const CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.blueAccent,
                          child: Icon(Iconsax.profile,
                              size: 70, color: Colors.white),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            userData?['displayName'] ?? 'Không có tên hiển thị',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          if (_attendanceStreak >= 3)
                            const Icon(
                                Icons.local_fire_department,
                                color: Colors.orange,
                                size: 30
                            ),
                        ],
                      ),

                      const SizedBox(height: 8),
                      Text(
                        userData?["email"]  ?? 'Không có email',
                        style:
                            const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      // Hiển thị chuỗi điểm danh
                      Text(
                        'Chuỗi điểm danh: $_attendanceStreak ngày',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Phần thành tích (giữ nguyên)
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
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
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

                      // Phần lịch sử học tập (giữ nguyên)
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
                        selectedDayPredicate: (day) =>
                            isSameDay(_selectedDay, day),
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

                      // Phần sự kiện (giữ nguyên)
                      if (_selectedDay != null &&
                          _getEventsForDay(_selectedDay!).isNotEmpty)
                        Column(
                          children:
                              _getEventsForDay(_selectedDay!).map((event) {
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
                        Builder(
                          builder: (context) {
                            final formattedToday =
                                today.toIso8601String().split('T')[0];
                            final isCheckedIn =
                                _checkedInDays.contains(formattedToday);

                            return isCheckedIn
                                ? const SizedBox.shrink()
                                : ElevatedButton(
                                    onPressed: _checkIn,
                                    child: const Text('Điểm danh ngay'),
                                  );
                          },
                        )
                      else if (_selectedDay != null)
                        const Text(
                          'Chỉ có thể điểm danh vào ngày hiện tại.',
                          style: TextStyle(color: Colors.red),
                        ),
                    ]),
              ),
            ),
          ),
        ));
  }
}