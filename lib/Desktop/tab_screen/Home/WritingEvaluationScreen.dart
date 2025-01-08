import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WritingEvaluationScreen extends StatefulWidget {
  const WritingEvaluationScreen({super.key});

  @override
  _WritingEvaluationScreenState createState() => _WritingEvaluationScreenState();
}

class _WritingEvaluationScreenState extends State<WritingEvaluationScreen> {
  final TextEditingController _writingController = TextEditingController();
  String evaluationResult = "";
  bool isLoading = false;

  Future<void> evaluateWriting(String text) async {
    setState(() {
      isLoading = true;
    });

    // Đánh giá độ dài và từ vựng
    int ruleBasedScore = evaluateWritingManually(text);

    // Gọi LanguageTool API để kiểm tra ngữ pháp
    final languageToolResult = await evaluateWithLanguageTool(text);

    setState(() {
      evaluationResult = """
Rule-based Score: $ruleBasedScore/10
LanguageTool Issues: ${languageToolResult['matches'].length}
""";
      isLoading = false;
    });
  }

  int evaluateWritingManually(String text) {
    int score = 0;
    int wordCount = text.split(" ").length;
    if (wordCount >= 100) {
      score += 3;
    } else if (wordCount >= 50) score += 2;
    else score += 1;

    final uniqueWords = text.split(" ").toSet();
    if (uniqueWords.length > 20) score += 2;

    return score;
  }

  Future<Map<String, dynamic>> evaluateWithLanguageTool(String text) async {
    const String apiUrl = "https://api.languagetool.org/v2/check";

    final response = await http.post(
      Uri.parse(apiUrl),
      body: {
        "text": text,
        "language": "vi",
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to call LanguageTool API");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Writing Evaluation"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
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
            isLoading
                ? const CircularProgressIndicator()
                : Text(
                    evaluationResult,
                    style: const TextStyle(fontSize: 16),
                  ),
          ],
        ),
      ),
    );
  }
}