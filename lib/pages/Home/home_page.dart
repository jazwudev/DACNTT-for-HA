import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:my_project/pages/Home/widgets/LearningHistoryWidget.dart';
import 'package:my_project/pages/Home/widgets/PersonalizedRecommendationsWidget.dart';
import 'package:my_project/pages/Study/Courses/CourseTabPage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NetworkException implements Exception {
  final String? message;
  NetworkException([this.message]);
}
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with AutomaticKeepAliveClientMixin {
  static const _sectionPadding = 16.0;
  static const _sectionSpacing = 24.0;

  final _isLoadingNotifier = ValueNotifier<bool>(false);
  final _scrollController = ScrollController();
  
  List<Map<String, dynamic>> _learningHistory = [];
  List<dynamic> _personalizedRecommendations = [];
  String? _userId;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    _userId = await _getUserId();
    if (_userId != null) {
      await _loadData();
    }
  }

  Future<String?> _getUserId() async {
    try {
      return kIsWeb
        ? await const FlutterSecureStorage().read(key: 'userId')
        : (await SharedPreferences.getInstance()).getString('userId');
    } catch (e) {
      debugPrint('Error getting user ID: $e');
      return null;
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
      final history = await PersonalizedService().getLearningHistory(userId: _userId!);

      setState(() => _learningHistory = history.isNotEmpty ? history : []);
    } catch (e) {
      // _showErrorSnackBar('Không thể tải lịch sử học tập');
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  Future<void> _fetchPersonalizedRecommendations() async {
    try {
      final recommendations = await PersonalizedService().getPersonalizedRecommendations(_userId!);
      setState(() {
        _personalizedRecommendations = recommendations['recommendations'] ?? [];
      });
    } catch (e) {
      _showErrorSnackBar('Không thể tải gợi ý bài học');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _sectionPadding,
        vertical: _sectionPadding / 2,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Gợi ý bài học'),
        PersonalizedRecommendationsWidget(
          recommendations: _personalizedRecommendations,
        ),
      ],
    );
  }

  Widget _buildLearningHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Lịch sử học tập'),
        ValueListenableBuilder<bool>(
          valueListenable: _isLoadingNotifier,
          builder: (context, isLoading, _) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: LearningHistoryWidget(
                learningHistory: _learningHistory,
                isLoading: isLoading,
                onRefresh: _fetchLearningHistory,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHomeContent() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_sectionPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRecommendationsSection(),
                    const SizedBox(height: _sectionSpacing),
                    _buildLearningHistorySection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFf3f3f3),
        appBar: AppBar(
          toolbarHeight: kToolbarHeight * 0.5,
          backgroundColor: Colors.white,
          bottom: const TabBar(
            tabAlignment: TabAlignment.center,
            labelColor: Color(0XFF070707),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF1c49ff),
            indicatorWeight: 3,
            labelStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            tabs: [
              Tab(text: 'Trang Chủ'),
              Tab(text: 'Khoá Học'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildHomeContent(),
            const CourseTabPage(),
          ],
        ),
      ),
    );
  }
}
