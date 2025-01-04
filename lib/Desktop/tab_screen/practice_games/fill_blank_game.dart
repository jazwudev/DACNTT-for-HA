import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class FillBlankGame extends StatefulWidget {
  const FillBlankGame({super.key});

  @override
  State<FillBlankGame> createState() => _FillBlankGameState();
}

class _FillBlankGameState extends State<FillBlankGame> {
  final List<Map<String, dynamic>> answers = [
    {"order": 1, "answer": "Answer 1"},
    {"order": 2, "answer": "Answer 2"},
    {"order": 3, "answer": "Answer 3"},
    {"order": 4, "answer": "Answer 4"},
  ];

  final int correctAnswer = 2;
  int? selectedAnswer;
  bool isFooterChanged = false;
  bool? isCorrect;

  void handleAnswer(int order) {
    setState(() {
      selectedAnswer = order;
      isCorrect = (order == correctAnswer);
      isFooterChanged = true;
    });
    print("Selected Answer: Order $order, Correct: $isCorrect");
  }

  String getQuestionText() {
    if (selectedAnswer != null) {
      final selected = answers.firstWhere((a) => a['order'] == selectedAnswer);
      return "Question: ${selected['answer']} is what?";
    }
    return "Question: ______ is what?";
  }

  void resetFooter() {
    setState(() {
      isFooterChanged = false;
      selectedAnswer = null; // Reset selected answer
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double progressBarWidth = screenWidth * 0.5;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      EvaIcons.close,
                      color: Color(0xffafafaf),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: progressBarWidth,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: const LinearProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                        backgroundColor: Colors.transparent,
                        value: 0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      EvaIcons.heart,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            // Question and Answer Section
            Column(
              children: [
                Text(
                  'Fill in the blank!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/gamebuttonimages/fillblank.png',
                      width: 100,
                      height: 100,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: const Color(0xFFe5e5e5),
                          width: 2.0,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Center(
                          child: Text(
                            selectedAnswer != null
                                ? "Question: ${answers.firstWhere((a) => a['order'] == selectedAnswer)['answer']} is what?"
                                : "Question: ______ is what?",
                            style: const TextStyle(
                              color: Color(0xff4b4b4b),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                  ],
                ),
                SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: answers.map((answer) {
                    bool isSelected = selectedAnswer == answer["order"];
                    return ElevatedButton(
                      onPressed: () => handleAnswer(answer["order"]),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isSelected ? Colors.green : Colors.white,
                        side: BorderSide(
                          color: isSelected ? Colors.green : Color(0xffafafaf),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        answer["answer"],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Color(0xffafafaf),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            // Footer
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Color(0xFFe5e5e5),
                    width: 1.0,
                  ),
                ),
              ),
              child: isFooterChanged
                  ? Container(
                      color: isCorrect! ? Color(0xffd7ffb8) : Color(0xffffd1d1),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isCorrect!
                                          ? EvaIcons.checkmarkCircle2
                                          : EvaIcons.closeCircle,
                                      size: 40,
                                      color: isCorrect!
                                          ? Color(0xff59a700)
                                          : Color(0xffd9534f),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      isCorrect! ? "Great!" : "Try Again!",
                                      style: TextStyle(
                                        color: isCorrect!
                                            ? Color(0xff59a700)
                                            : Color(0xffd9534f),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                ElevatedButton(
                                  onPressed: resetFooter,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isCorrect!
                                        ? Color(0xff58cc06)
                                        : Color(0xffff4c4b),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    "Tiếp tục",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (!isCorrect!)
                              Text(
                                "Correct Answer: ${answers.firstWhere((a) => a['order'] == correctAnswer)['answer']}",
                                style: TextStyle(
                                  color: Color(0xffd9534f),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(
                                color: Color(0xffe5e5e5),
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              "Bỏ qua",
                              style: TextStyle(
                                color: Color(0xffafafaf),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xffe5e5e5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              "Kiểm tra",
                              style: TextStyle(
                                color: Color(0xffafafaf),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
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
