import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

class MultiChoiceGame extends StatefulWidget {
  final String? levelId;
  final Map<String, dynamic> levelData;

  const MultiChoiceGame({
    super.key,
    required this.levelId,
    required this.levelData,
  });

  @override
  State<MultiChoiceGame> createState() => _MultiChoiceGameState();
}

class _MultiChoiceGameState extends State<MultiChoiceGame> {
  bool? isAnswerCorrect;
  int currentQuestionIndex = 0;
  bool showResult = false;
  String resultMessage = "";
  Color resultColor = Colors.transparent;

  List<Map<String, dynamic>> get questions {
    return widget.levelData.entries
        .map((entry) => entry.value as Map<String, dynamic>)
        .toList();
  }

  void handleAnswer(int selectedAnswerIndex) {
    final currentQuestion = questions[currentQuestionIndex];
    final correctAnswerIndex = currentQuestion['correctAnswer'];

    setState(() {
      isAnswerCorrect = selectedAnswerIndex == correctAnswerIndex;
      showResult = true;
      if (isAnswerCorrect == true) {
        resultMessage = "Tuyệt vời!";
        resultColor = const Color(0xffd7ffb8);
      } else {
        resultMessage =
            "Đáp án đúng: ${currentQuestion['options'][correctAnswerIndex]}";
        resultColor = const Color(0xffffdfdf);
      }
    });
  }

  void nextQuestion() {
    setState(() {
      if (currentQuestionIndex < questions.length - 1) {
        currentQuestionIndex++;
        isAnswerCorrect = null;
        showResult = false;
      } else {
        if (context.mounted) Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentQuestionIndex];
    final questionText = currentQuestion['question'];
    final options = currentQuestion['options'];

    final screenWidth = MediaQuery.of(context).size.width;
    // Sử dụng 60% của chiều rộng màn hình cho progress bar
    final progressBarWidth = screenWidth * 0.6;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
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
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: (currentQuestionIndex + 1) / questions.length,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.green),
                          backgroundColor: Colors.grey[300],
                          minHeight: 8,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      EvaIcons.heart,
                      color: Colors.red,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            // Nội dung chính: câu hỏi và đáp án
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    children: [
                      const Text(
                        'Chọn nghĩa đúng',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Hiển thị hình ảnh và câu hỏi
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/gamebuttonimages/GI001.png',
                            width: 80,
                            height: 80,
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFe5e5e5),
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                questionText,
                                style: const TextStyle(
                                  color: Color(0xff4b4b4b),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Danh sách đáp án
                      Column(
                        children: options.asMap().entries.map<Widget>((entry) {
                          final index = entry.key;
                          final option = entry.value;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 6.0, horizontal: 12.0),
                            child: SizedBox(
                              width: screenWidth * 0.8,
                              height: 40,
                              child: ElevatedButton(
                                onPressed: () => handleAnswer(index),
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
                                child: Text(
                                  "(${index + 1}) $option",
                                  style: const TextStyle(
                                    color: Color(0xffafafaf),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: showResult
                  ? Container(
                      color: resultColor,
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isAnswerCorrect == true
                                        ? EvaIcons.checkmarkCircle2
                                        : EvaIcons.closeCircleOutline,
                                    size: 36,
                                    color: isAnswerCorrect == true
                                        ? const Color(0xff59a700)
                                        : const Color(0xffea2c2b),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    resultMessage,
                                    style: TextStyle(
                                      color: isAnswerCorrect == true
                                          ? const Color(0xff59a700)
                                          : const Color(0xffea2c2b),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton(
                                onPressed: nextQuestion,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isAnswerCorrect == true
                                      ? const Color(0xff58cc06)
                                      : const Color(0xffff4c4b),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  "Tiếp tục",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (isAnswerCorrect == false)
                            Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Text(
                                "Đáp án đúng: ${currentQuestion['options'][currentQuestion['correctAnswer']]}",
                                style: const TextStyle(
                                  color: Color(0xffea2c2b),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: nextQuestion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: Color(0xffe5e5e5),
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                          ),
                          child: const Text(
                            "Bỏ qua",
                            style: TextStyle(
                              color: Color(0xffafafaf),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            // Nếu chưa chọn đáp án, không cho kiểm tra
                            if (showResult == false) {
                              handleAnswer(-1);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff1cb0f6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                          ),
                          child: const Text(
                            "Kiểm tra",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
