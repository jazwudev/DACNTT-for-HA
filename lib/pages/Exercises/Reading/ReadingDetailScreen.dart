import 'package:flutter/material.dart';

class ReadingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> reading;

  const ReadingDetailScreen({
    super.key,
    required this.reading,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Reading: ${widget.reading["content"].split("\n")[0].trim()}",
          style: const TextStyle(
            fontSize: 18, // Giảm kích thước font chữ
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0), // Giảm padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2, // Giảm độ nâng của Card
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // Giảm bán kính bo tròn
              ),
              child: SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12.0), // Giảm padding
                  child: Text(
                    widget.reading["content"]
                        .split("Did you understand the text?")[0]
                        .trim(),
                    style: const TextStyle(
                      fontSize: 16, // Giảm kích thước font chữ
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16), // Giảm khoảng cách
            Text(
              "Questions",
              style: TextStyle(
                fontSize: 20, // Giảm kích thước font chữ
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12), // Giảm khoảng cách
            ...questions.map<Widget>((question) {
              final index = questions.indexOf(question);
              return Card(
                elevation: 1, // Giảm độ nâng của Card
                margin: const EdgeInsets.only(bottom: 12), // Giảm margin
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(8), // Giảm bán kính bo tròn
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0), // Giảm padding
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question["question"],
                        style: const TextStyle(
                          fontSize: 16, // Giảm kích thước font chữ
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                      const SizedBox(height: 8), // Giảm khoảng cách
                      ...question["options"].map<Widget>((option) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Radio<String>(
                                value: option,
                                groupValue: selectedAnswers[index],
                                onChanged: (value) {
                                  setState(() {
                                    selectedAnswers[index] = value;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  option,
                                  style: const TextStyle(
                                    fontSize: 14, // Giảm kích thước font chữ
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          isCorrect[index] ? "Correct!" : "Incorrect!",
                          style: TextStyle(
                            fontSize: 14, // Giảm kích thước font chữ
                            fontWeight: FontWeight.bold,
                            color: isCorrect[index] ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16), // Giảm khoảng cách
            Center(
              child: ElevatedButton(
                onPressed: checkAnswers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12), // Giảm padding
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Check Answers",
                  style: TextStyle(
                    fontSize: 16, // Giảm kích thước font chữ
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16), // Giảm khoảng cách
            Card(
              elevation: 1, // Giảm độ nâng của Card
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // Giảm bán kính bo tròn
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0), // Giảm padding
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          "Correct",
                          style: TextStyle(
                            fontSize: 14, // Giảm kích thước font chữ
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          "$correctCount",
                          style: const TextStyle(
                            fontSize: 20, // Giảm kích thước font chữ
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
                            fontSize: 14, // Giảm kích thước font chữ
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          "$incorrectCount",
                          style: const TextStyle(
                            fontSize: 20, // Giảm kích thước font chữ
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
    );
  }
}
