import 'package:flutter/material.dart';

class ReadingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> reading;
  final bool isTest;
  final Function(int)? onTestCompleted;

  const ReadingDetailScreen({
    super.key,
    required this.reading,
    required this.isTest,
    this.onTestCompleted,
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
    questions = _parseQuestions(widget.reading["questions"]);
    selectedAnswers = List.filled(questions.length, null);
    isCorrect = List.filled(questions.length, false);
  }

  List<Map<String, dynamic>> _parseQuestions(dynamic rawQuestions) {
    if (rawQuestions is List) {
      return rawQuestions
          .map<Map<String, dynamic>>((item) => {
                "question": item["question"] ?? "No question available",
                "options": _parseOptions(item["options"]),
                "answer": item["answer"] ?? "",
              })
          .toList();
    }
    return [];
  }

  List<String> _parseOptions(dynamic rawOptions) {
    if (rawOptions is List) {
      return rawOptions.map((option) => option.toString()).toList();
    }
    return [];
  }

  void checkAnswers() {
    int correct = 0;
    int incorrect = 0;

    for (int i = 0; i < questions.length; i++) {
      if (selectedAnswers[i] == questions[i]["answer"]) {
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

    if (widget.isTest && widget.onTestCompleted != null) {
      widget.onTestCompleted!(correctCount);
    }

    Navigator.pop(context, correctCount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Reading: ${widget.reading["title"]}",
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
                        widget.reading["content"] ?? "No content available",
                        style: const TextStyle(
                          fontSize: 18,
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
                              children: questions.isNotEmpty
                                  ? questions.map<Widget>((question) {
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
                                                question["question"] ??
                                                    "No question available",
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              ...(question["options"]
                                                      as List<String>)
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
                                    }).toList()
                                  : [
                                      const Center(
                                        child: Text(
                                          "No questions available",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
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