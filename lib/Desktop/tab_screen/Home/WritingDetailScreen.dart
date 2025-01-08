import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:my_project/Api/ExerciseService.dart';

class WritingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> writing;
  final Function(String) setState;

  const WritingDetailScreen({
    required this.writing,
    required this.setState,
    super.key,
  });

  @override
  _WritingDetailScreenState createState() => _WritingDetailScreenState();
}

class _WritingDetailScreenState extends State<WritingDetailScreen> {
  final TextEditingController _writingController = TextEditingController();
  String evaluationResult = "";
  Map<String, dynamic>? sentimentAnalysis;
  bool _isLoading = false;
  
  // Thêm biến tính điểm
  int totalScore = 0;
  int grammarScore = 0;
  int sentimentScore = 0;
  int contentScore = 0;

  Future<void> evaluateWriting(String text) async {
    setState(() {
      _isLoading = true;
      evaluationResult = "Evaluating...";
      totalScore = 0;
      grammarScore = 0;
      sentimentScore = 0;
      contentScore = 0;
    });

    try {
      // Đánh giá ngữ pháp bằng LanguageTool
      await evaluateWithLanguageTool(text);

      // Phân tích cảm xúc và nội dung
      final sentimentResult = await ExerciseService().analyzeSentiment(
        text: text, 
        topic: widget.writing["title"] ?? "general"
      );

      setState(() {
        sentimentAnalysis = sentimentResult;
        evaluationResult += "\n\nSentiment Analysis:\n";
        
        // Tính điểm từ kết quả phân tích cảm xúc
        sentimentResult.forEach((key, value) {
          evaluationResult += "$key: $value\n";
          
          // Logic tính điểm dựa trên kết quả phân tích
          if (key == 'sentiment') {
            sentimentScore = _calculateSentimentScore(value);
          }
          if (key == 'coherence') {
            contentScore = _calculateContentScore(value);
          }
        });

        // Tính tổng điểm
        totalScore = _calculateTotalScore();
      });
    } catch (e) {
      setState(() {
        evaluationResult += "\nError in sentiment analysis: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> evaluateWithLanguageTool(String text) async {
    const String apiUrl = "https://api.languagetool.org/v2/check";
    final Map<String, String> body = {
      "text": text,
      "language": "en-US",
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        body: body,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> matches = data["matches"];

        // Tính điểm ngữ pháp dựa trên số lỗi
        grammarScore = _calculateGrammarScore(matches.length);

        if (matches.isEmpty) {
          evaluationResult = "No grammar issues found. Your writing is great!";
        } else {
          String result = "Found ${matches.length} grammar issues:\n";
          for (var match in matches) {
            result += "- ${match['message']}\n";
            if (match['replacements'] != null && match['replacements'].isNotEmpty) {
              result += "  Suggested fix: ${match['replacements'][0]['value']}\n";
            }
          }
          evaluationResult = result;
        }
      } else {
        evaluationResult = "Failed to evaluate writing. Please try again.";
      }
    } catch (e) {
      evaluationResult = "An error occurred: ${e.toString()}";
    }
  }

  // Các phương thức hỗ trợ tính điểm
  int _calculateGrammarScore(int errorCount) {
    // Logic tính điểm ngữ pháp
    if (errorCount == 0) return 30;
    if (errorCount <= 2) return 25;
    if (errorCount <= 5) return 20;
    if (errorCount <= 8) return 15;
    return 10;
  }

  int _calculateSentimentScore(dynamic sentimentValue) {
    // Logic tính điểm cảm xúc 
    if (sentimentValue == 'positive') return 25;
    if (sentimentValue == 'neutral') return 20;
    return 15;
  }

  int _calculateContentScore(dynamic coherenceValue) {
    // Logic tính điểm nội dung
    if (coherenceValue == 'high') return 25;
    if (coherenceValue == 'medium') return 20;
    return 15;
  }

  int _calculateTotalScore() {
    // Tổng điểm từ các tiêu chí
    return grammarScore + sentimentScore + contentScore;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.writing["title"]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.writing["description"],
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _writingController,
              maxLines: 10,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Write your essay here",
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (_writingController.text.isNotEmpty) {
                  evaluateWriting(_writingController.text);
                }
              },
              child: const Text("Evaluate"),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const CircularProgressIndicator(),
            Text(
              evaluationResult,
              style: const TextStyle(fontSize: 16),
            ),
            // Hiển thị điểm số
            if (!_isLoading && totalScore > 0) ...[
              const SizedBox(height: 16),
              Text(
                'Total Score: $totalScore/80',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Text(
                'Grammar Score: $grammarScore/30',
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                'Sentiment Score: $sentimentScore/25',
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                'Content Score: $contentScore/25',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
