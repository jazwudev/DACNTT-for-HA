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
        resultColor = Color(0xffd7ffb8);
      } else {
        resultMessage = "Đáp án đúng: ${currentQuestion['options'][correctAnswerIndex]}";
        resultColor = Color(0xffffdfdf);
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
        if (context.mounted) {
          Navigator.pop(context);
        }
      }
    });
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          child: Container(
            width: 400,
            height: 300,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/gamebuttonimages/exit_image.png',
                  height: 100,
                  width: 100,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Đợi chút, đừng đi mà! Bạn sẽ mất hết tiến trình của bài học này nếu thoát bây giờ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: ElevatedButton(
                    onPressed: () {
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff1cb0f6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      minimumSize: const Size(120, 40),
                    ),
                    child: const Text(
                      'Tiếp tục học',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: ElevatedButton(
                    onPressed: () {
                      if (context.mounted) {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      minimumSize: const Size(120, 40),
                    ),
                    child: const Text(
                      'Dừng lại',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentQuestionIndex];
    final questionText = currentQuestion['question'];
    final options = currentQuestion['options'];

    double screenWidth = MediaQuery.of(context).size.width;
    double progressBarWidth = screenWidth * 0.5;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _showExitDialog,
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
                        child: LinearProgressIndicator(
                          value: (currentQuestionIndex + 1) / questions.length,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.green),
                          backgroundColor: Colors.transparent,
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
              Column(
                children: [
                  const Text(
                    'Chọn nghĩa đúng',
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
                        'assets/images/gamebuttonimages/GI001.png',
                        width: 100,
                        height: 100,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: Color(0xFFe5e5e5),
                            width: 2.0,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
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
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ...options.asMap().entries.map((entry) {
                    final index = entry.key;
                    final option = entry.value;
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.4,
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
                  }),
                ],
              ),
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFFe5e5e5),
                      width: 1.0,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                        onPressed: () {
                          // Kiểm tra đáp án
                          handleAnswer(-1); // -1 để không chọn đáp án nào
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xffe5e5e5),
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
          // Hiển thị kết quả
          if (showResult)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                color: resultColor,
                padding: const EdgeInsets.all(32.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isAnswerCorrect == true
                              ? EvaIcons.checkmarkCircle2
                              : EvaIcons.closeCircleOutline,
                          size: 40,
                          color: isAnswerCorrect == true
                              ? Color(0xff59a700)
                              : Color(0xffea2c2b),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          resultMessage,
                          style: TextStyle(
                            color: isAnswerCorrect == true
                                ? Color(0xff59a700)
                                : Color(0xffea2c2b),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAnswerCorrect == true
                            ? Color(0xff58cc06)
                            // ignore: use_full_hex_values_for_flutter_colors
                            : Color(0xff5ff4c4b),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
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
              ),
            ),
        ],
      ),
    );
  }
}