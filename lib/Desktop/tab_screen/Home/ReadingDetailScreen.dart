import 'package:flutter/material.dart';

class ReadingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> reading;
  final bool isTest;
  final Function(int)? onTestCompleted; // Callback để trả về kết quả

  const ReadingDetailScreen({
    super.key,
    required this.reading,
    required this.isTest,
    this.onTestCompleted, // Thêm callback
  });

  @override
  // ignore: library_private_types_in_public_api
  _ReadingDetailScreenState createState() => _ReadingDetailScreenState();
}

class _ReadingDetailScreenState extends State<ReadingDetailScreen> {
  late List<Map<String, dynamic>> questions;
  late List<String?> selectedAnswers;
  late List<bool> isCorrect;
  int correctCount = 0;
  int incorrectCount = 0;

  @override
  void initState() {
    super.initState();
    final extractedData =
        extractQuestionsAndSolution(widget.reading["content"]);
    questions = extractedData["questions"] as List<Map<String, dynamic>>;
    selectedAnswers = List.filled(questions.length, null);
    isCorrect = List.filled(questions.length, false);
  }

  Map<String, dynamic> extractQuestionsAndSolution(String content) {
    final questionPart = content.split("Did you understand the text?\n")[1];
    final List<Map<String, dynamic>> questions = [];
    final questionRegex = RegExp(r'(\d+)\)(.*?)\n(.*?)\n(.*?)\n(.*?)\n(.*?)\)');
    final matches = questionRegex.allMatches(questionPart);

    for (final match in matches) {
      final questionText = match.group(2)?.trim() ?? '';
      final options = [
        'a) ${match.group(3)?.trim() ?? ''}',
        'b) ${match.group(4)?.trim() ?? ''}',
        'c) ${match.group(5)?.trim() ?? ''}',
        'd) ${match.group(6)?.trim() ?? ''}'
      ];

      questions.add({
        "question": questionText,
        "options": options,
        "correctAnswer": options[0],
      });
    }

    return {
      "questions": questions,
    };
  }

  void checkAnswers() {
    int correct = 0;
    int incorrect = 0;

    for (int i = 0; i < questions.length; i++) {
      if (selectedAnswers[i] == questions[i]["correctAnswer"]) {
        isCorrect[i] = true;
        correct++;
      } else {
        isCorrect[i] = false;
        incorrect++;
      }
    }

    setState(() {
      correctCount = correct;
      incorrectCount = incorrect;
    });

    // Nếu là bài test, gọi callback để trả về kết quả
    if (widget.isTest && widget.onTestCompleted != null) {
      widget.onTestCompleted!(correctCount);
    }

    // Trả về kết quả để TestScreen có thể tiếp tục
    Navigator.pop(context, correctCount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Reading: ${widget.reading["content"].split("\n")[0].trim()}",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: const Color(0xFFfdfdfd),
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Container(
          width: 1200,
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      child: Text(
                        widget.reading["content"]
                            .split("Did you understand the text?")[0]
                            .trim(),
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Phần bên phải: Câu hỏi
              Expanded(
                flex: 1,
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Questions",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                ...questions.map<Widget>((question) {
                                  final index = questions.indexOf(question);
                                  return Card(
                                    elevation: 1,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Container(
                                      color: Colors.white,
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            question["question"],
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          ...question["options"]
                                              .map<Widget>((option) {
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 4),
                                              child: Row(
                                                children: [
                                                  Radio<String>(
                                                    value: option,
                                                    groupValue:
                                                        selectedAnswers[index],
                                                    onChanged: (value) {
                                                      setState(() {
                                                        selectedAnswers[index] =
                                                            value;
                                                      });
                                                    },
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      option,
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.black87,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8),
                                            child: Text(
                                              isCorrect[index]
                                                  ? "Correct!"
                                                  : "Incorrect!",
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: isCorrect[index]
                                                    ? Colors.green
                                                    : Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: ElevatedButton(
                            onPressed: checkAnswers,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xffe5e5e5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              "Check Answers",
                              style: TextStyle(
                                color: Color(0xffafafaf),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Container(
                            color: Colors.white,
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      "Correct",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      "$correctCount",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text(
                                      "Incorrect",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      "$incorrectCount",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
