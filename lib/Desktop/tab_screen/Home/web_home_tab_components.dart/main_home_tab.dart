import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  List<Map<String, dynamic>> _learningHistory = [];
  String? userId;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  static String _formatTimestamp(dynamic timestamp) {
    DateTime parsedDate;
    if (timestamp is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else if (timestamp is String) {
      parsedDate = DateTime.parse(timestamp);
    } else {
      return 'Invalid timestamp';
    }
    return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year} ${parsedDate.hour}:${parsedDate.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _loadUserId() async {
    String? id;
    if (kIsWeb) {
      const FlutterSecureStorage storage = FlutterSecureStorage();
      id = await storage.read(key: 'userId');
    } else {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      id = pref.getString('userId');
    }
    if (id != null) {
      setState(() {
        userId = id;
      });
      await _fetchLearningHistory();
    }
  }

  Future<void> _fetchLearningHistory() async {
    _isLoadingNotifier.value = true;
    try {
      final history =
          await PersonalizedService().getLearningHistory(userId: userId!);
      setState(() {
        _learningHistory = history;
      });
    } catch (e) {
      debugPrint("Error fetching history: $e");
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return RefreshIndicator(
                      onRefresh: _fetchLearningHistory,
                      child: isLoading && _learningHistory.isEmpty
                          ? ListView(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              children: const [
                                SizedBox(
                                  height: 300,
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                )
                              ],
                            )
                          : _learningHistory.isNotEmpty
                              ? ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _learningHistory.length,
                                  itemBuilder: (context, index) {
                                    final item = _learningHistory[index];
                                    return _buildHistoryCard(item);
                                  },
                                )
                              : ListView(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  children: const [
                                    Padding(
                                      padding: EdgeInsets.all(20.0),
                                      child: SizedBox(
                                        height: 300,
                                        child: Text(
                                          'Lịch sử sử dụng',
                                          style: TextStyle(
                                              fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Kĩ năng: ${item['lessonType']}",
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              Text(
                "Bài học: ${item['lessonId']}",
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.score, size: 20, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    "Điểm số: ${item['score']}",
                    style: const TextStyle(fontSize: 16, color: Colors.green),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.timer, size: 20, color: Colors.blue),
                  const SizedBox(width: 4),
                  Text(
                    "Thời gian: ${item['duration']} giây",
                    style: const TextStyle(fontSize: 16, color: Colors.blue),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 20, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    "Làm bài lúc: ${_formatTimestamp(item['timestamp'])}",
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
