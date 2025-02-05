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

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  static const double _sectionTitlePadding = 16.0;
  static const double _sectionSpacing = 24.0;

  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> _learningHistory = [];
  List<dynamic> _personalizedRecommendations = [];
  String? userId;
  
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
      setState(() => userId = id);
      await _loadData();
    }
  }

  Future<void> _loadData() async {
    await Future.wait([
      _fetchLearningHistory(),
      _fetchPersonalizedRecommendations(),
    ]);
  }

  Future<void> _fetchLearningHistory() async {
    _isLoadingNotifier.value = true;
    try {
      final history = await PersonalizedService().getLearningHistory(userId: userId!);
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
      appBar: AppBar(
        title: const Text('Lịch sử học tập'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isLoadingNotifier,
            builder: (context, isLoading, _) {
              return RefreshIndicator(
                onRefresh: _fetchLearningHistory,
                child: isLoading && _learningHistory.isEmpty
                    ? ListView(
                        // ListView dummy để RefreshIndicator hoạt động khi loading.
                        children: const [
                          SizedBox(
                            height: 300,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        ],
                      )
                    : _learningHistory.isNotEmpty
                        ? ListView.builder(
                            itemCount: _learningHistory.length,
                            itemBuilder: (context, index) {
                              final item = _learningHistory[index];
                              return _buildHistoryCard(item);
                            },
                          )
                        : ListView(
                            children: const [
                              SizedBox(
                                height: 300,
                                child: Center(
                                  child: Text(
                                    'Không có dữ liệu',
                                    style: TextStyle(fontSize: 18, color: Colors.grey),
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
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Kĩ năng: ${item['lessonType']}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "Bài học: ${item['lessonId']}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }
}