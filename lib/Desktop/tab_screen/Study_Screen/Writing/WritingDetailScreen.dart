import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WritingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> writing;

  const WritingDetailScreen({
    required this.writing,
    super.key,
  });

  @override
  _WritingDetailScreenState createState() => _WritingDetailScreenState();
}

class _WritingDetailScreenState extends State<WritingDetailScreen> {
  final TextEditingController _writingController = TextEditingController();
  final PersonalizedService _personalizedService = PersonalizedService();

  String evaluationResult = "";
  bool _isLoading = false;
  int totalScore = 0;
  int grammarScore = 0;
  int sentimentScore = 0;
  int contentScore = 0;
  Map<String, dynamic> evaluationDetails = {};
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  void _loadUserId() async {
    if (kIsWeb) {
      FlutterSecureStorage storage = const FlutterSecureStorage();
      setState(() async {
        userId = await storage.read(key: 'userId');
      });
    } else {
      SharedPreferences pref = await SharedPreferences.getInstance();
      setState(() {
        userId = pref.getString('userId');
      });
    }
  }

  Future<void> evaluateWriting(String text) async {
    setState(() {
      _isLoading = true;
      evaluationResult = "Evaluating...";
    });

    try {
      final grammarResult = await ExerciseService().evaluateGrammar(text);
      this.grammarScore =
          _calculateGrammarScore(grammarResult["matches"]?.length ?? 0);

      final sentimentResult = await ExerciseService().analyzeSentiment(
        text: text,
        topic: widget.writing["topic"] ?? "general",
      );

      if (sentimentResult["evaluation"] == null ||
          sentimentResult["details"] == null) {
        throw Exception("Dữ liệu phân tích cảm xúc không hợp lệ");
      }

      final evaluation = sentimentResult["evaluation"];
      final totalScore = evaluation["totalScore"] ?? 0;
      final rating = evaluation["rating"] ?? "Không xác định";

      final relevanceScore = evaluation["criteria"]["relevance"] ?? 0;
      final vocabularyScore = evaluation["criteria"]["vocabulary"] ?? 0;
      final coherenceScore = evaluation["criteria"]["coherence"] ?? 0;
      final grammarScore = evaluation["criteria"]["grammar"] ?? 0;
      final sentimentScore = evaluation["criteria"]["sentiment"] ?? 0;

      setState(() {
        this.totalScore = totalScore.toInt();
        evaluationDetails = {
          "rating": rating,
          "relevanceScore": relevanceScore,
          "vocabularyScore": vocabularyScore,
          "coherenceScore": coherenceScore,
          "grammarScore": grammarScore,
          "sentimentScore": sentimentScore,
        };
        evaluationResult = "Đánh giá hoàn tất!";
      });

      await _personalizedService.addLearningHistory(
        userId: userId!,
        lessonType: "Writing",
        lessonId: widget.writing["id"].toString(),
        score: this.totalScore,
        duration: 120,
      );
    } catch (e) {
      setState(() {
        evaluationResult = "Lỗi: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  int _calculateGrammarScore(int errorCount) {
    if (errorCount == 0) return 30;
    if (errorCount <= 2) return 25;
    if (errorCount <= 5) return 20;
    if (errorCount <= 8) return 15;
    return 10;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
     
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.writing["topic"] ?? "No Topic",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          FontAwesomeIcons.close,
                          color: Colors.black54,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
  autofillHints: null,
                    cursorColor: const Color(0xFF1c49ff),
                    controller: _writingController,
                    maxLines: 8,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Colors.blue,
                          width: 1.5,
                        ),
                      ),
                      labelText: "Write your essay here",
                      labelStyle: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_writingController.text.isNotEmpty) {
                          evaluateWriting(_writingController.text);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  "Vui lòng nhập bài viết trước khi đánh giá"),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xffe5e5e5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Evaluate",
                        style: TextStyle(
                          color: Color(0xffafafaf),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator()),
                  if (!_isLoading && evaluationResult.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          evaluationResult,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (totalScore > 0) ...[
                          Text(
                            'Tổng điểm: $totalScore',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Chi tiết đánh giá:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildEvaluationDetailItem('Độ liên quan',
                              evaluationDetails["relevanceScore"]),
                          _buildEvaluationDetailItem(
                              'Từ vựng', evaluationDetails["vocabularyScore"]),
                          _buildEvaluationDetailItem('Tính mạch lạc',
                              evaluationDetails["coherenceScore"]),
                          _buildEvaluationDetailItem(
                              'Ngữ pháp', evaluationDetails["grammarScore"]),
                          _buildEvaluationDetailItem(
                              'Cảm xúc', evaluationDetails["sentimentScore"]),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEvaluationDetailItem(String label, dynamic score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '- $label: ',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          Text(
            '$score',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
