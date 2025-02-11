import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/widgets/LearningHistoryWidget.dart';
import 'package:my_project/Mobile_Screen/LoginOptionScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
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
      final history =
          await PersonalizedService().getLearningHistory(userId: userId!);
      setState(() => _learningHistory = history);
    } catch (e) {
      debugPrint("Error fetching history: $e");
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  Future<void> _fetchPersonalizedRecommendations() async {
    try {
      final recommendations =
          await PersonalizedService().getPersonalizedRecommendations(userId!);
      setState(() {
        _personalizedRecommendations = recommendations['recommendations'] ?? [];
      });
    } catch (e) {
      debugPrint("Error fetching personalized recommendations: $e");
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
          left: _sectionTitlePadding,
          right: _sectionTitlePadding,
          top: _sectionTitlePadding + 8,
          bottom: _sectionTitlePadding),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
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
        // Padding(
        //   padding: const EdgeInsets.symmetric(horizontal: _sectionTitlePadding),
        //   child: PersonalizedRecommendationsWidget(
        //     recommendations: _personalizedRecommendations,
        //   ),
        // ),
        TextButton(onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginOptionScreen()));
        }, child: Text("GET OUT"))
      ],
    );
  }

  Widget _buildLearningHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Lịch sử học tập'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _sectionTitlePadding),
          child: ValueListenableBuilder<bool>(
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
        ),
      ],
    );
  }

  Widget _buildBody() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRecommendationsSection(),
              _buildLearningHistorySection(),
              const SizedBox(height: _sectionSpacing),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: _buildBody()),
        ),
      ),
    );
  }
}