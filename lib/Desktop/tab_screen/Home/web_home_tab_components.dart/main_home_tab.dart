import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/widgets/LearningHistoryWidget.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/widgets/PersonalizedRecommendationsWidget.dart';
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
<<<<<<< Updated upstream
<<<<<<< Updated upstream

=======
=======
>>>>>>> Stashed changes
  String errorMessage = '';
  Map<String, dynamic>? _userData;
  
>>>>>>> Stashed changes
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
    } else {
      setState(() {
        errorMessage = 'User ID not found. Please log in again.';
      });
    }
  }

  Future<void> _loadData() async {
    await Future.wait([
      _fetchLearningHistory(),
      _fetchPersonalizedRecommendations(),
      _loadUserInfo(),
    ]);
  }

  Future<void> _loadUserInfo() async {
    try {
      if (userId == null) {
        throw 'User not found';
      }
      _userData = await UserService().getUserProfile(userId!);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load user info: $e')),
        );
      }
    }
  }

  Future<void> _fetchLearningHistory() async {
    if (userId == null) return;
    _isLoadingNotifier.value = true;
    try {
<<<<<<< Updated upstream
<<<<<<< Updated upstream
      final history =
          await PersonalizedService().getLearningHistory(userId: userId!);
      setState(() => _learningHistory = history);
=======
=======
>>>>>>> Stashed changes
      final history = await PersonalizedService().getLearningHistory(userId: userId!);
      if (mounted) {
        setState(() => _learningHistory = history);
      }
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
    } catch (e) {
      if (mounted) {
        debugPrint("Error fetching history: $e");
      }
    } finally {
      if (mounted) {
        _isLoadingNotifier.value = false;
      }
    }
  }

  Future<void> _fetchPersonalizedRecommendations() async {
    if (userId == null) {
      if (mounted) {
        setState(() {
          errorMessage = 'User ID is null. Cannot fetch recommendations.';
        });
      }
      return;
    }

    try {
      final recommendations =
          await PersonalizedService().getPersonalizedRecommendations(userId!);
      setState(() {
        _personalizedRecommendations = (recommendations['recommendations'] as List<dynamic>?) ?? [];
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Error fetching recommendations: $e';
        });
      }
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
    if (userId == null || _userData == null) {
      return const Center(
        child: Text(
          'UserData is null. Please log in again.',
          style: TextStyle(color: Colors.red, fontSize: 16),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Gợi ý bài học'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _sectionTitlePadding),
          child: PersonalizedRecommendationsWidget(
            recommendations: _personalizedRecommendations,
            userId: userId!,
            userData: _userData
          ),
        ),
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
    if (userId == null) {
      return Center(
        child: Text(
          errorMessage.isNotEmpty ? errorMessage : 'Loading user information...',
          style: const TextStyle(color: Colors.red, fontSize: 16),
        ),
      );
    }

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