import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';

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
  String evaluationResult = "";
  bool _isLoading = false;
  int totalScore = 0;
  int grammarScore = 0;
  int sentimentScore = 0;
  int contentScore = 0;
  Map<String, dynamic> evaluationDetails = {};

  Future<void> evaluateWriting(String text) async {
    setState(() {
      _isLoading = true;
      evaluationResult = "Evaluating...";
    });

    try {
      final grammarResult = await ExerciseService().evaluateGrammar(text);
      this.grammarScore = _calculateGrammarScore(grammarResult["matches"]?.length ?? 0);

      final sentimentResult = await ExerciseService().analyzeSentiment(
        text: text,
        topic: widget.writing["topic"] ?? "general",
      );

      if (sentimentResult["evaluation"] == null || sentimentResult["details"] == null) {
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
      appBar: AppBar(
        title: Text(
          widget.writing["topic"] ?? "No Topic",
          style: const TextStyle(
            fontSize: 18, // Giảm kích thước font chữ
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue,
        elevation: 2, // Giảm độ nâng của AppBar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0), // Giảm padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.writing["topic"] ?? "No Topic",
              style: const TextStyle(
                fontSize: 18, // Giảm kích thước font chữ
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12), // Giảm khoảng cách
            TextField(
              controller: _writingController,
              maxLines: 8, // Giảm số dòng hiển thị
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8), // Bo tròn viền
                ),
                labelText: "Write your essay here",
                labelStyle: const TextStyle(fontSize: 14), // Giảm kích thước font chữ
              ),
            ),
            const SizedBox(height: 12), // Giảm khoảng cách
            Center(
              child: ElevatedButton(
                onPressed: () {
                  if (_writingController.text.isNotEmpty) {
                    evaluateWriting(_writingController.text);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Vui lòng nhập bài viết trước khi đánh giá"),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), // Giảm padding
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8), // Bo tròn viền
                  ),
                ),
                child: const Text(
                  "Evaluate",
                  style: TextStyle(
                    fontSize: 16, // Giảm kích thước font chữ
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12), // Giảm khoảng cách
            if (_isLoading)
              const Center(child: CircularProgressIndicator()),
            if (!_isLoading && evaluationResult.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    evaluationResult,
                    style: const TextStyle(
                      fontSize: 16, // Giảm kích thước font chữ
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12), // Giảm khoảng cách
                  if (totalScore > 0) ...[
                    Text(
                      'Tổng điểm: $totalScore',
                      style: const TextStyle(
                        fontSize: 16, // Giảm kích thước font chữ
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 12), // Giảm khoảng cách
                    const Text(
                      'Chi tiết đánh giá:',
                      style: TextStyle(
                        fontSize: 16, // Giảm kích thước font chữ
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8), // Giảm khoảng cách
                    _buildEvaluationDetailItem('Độ liên quan', evaluationDetails["relevanceScore"]),
                    _buildEvaluationDetailItem('Từ vựng', evaluationDetails["vocabularyScore"]),
                    _buildEvaluationDetailItem('Tính mạch lạc', evaluationDetails["coherenceScore"]),
                    _buildEvaluationDetailItem('Ngữ pháp', evaluationDetails["grammarScore"]),
                    _buildEvaluationDetailItem('Cảm xúc', evaluationDetails["sentimentScore"]),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEvaluationDetailItem(String label, dynamic score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // Giảm padding
      child: Row(
        children: [
          Text(
            '- $label: ',
            style: const TextStyle(
              fontSize: 14, // Giảm kích thước font chữ
            ),
          ),
          Text(
            '$score',
            style: const TextStyle(
              fontSize: 14, // Giảm kích thước font chữ
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}