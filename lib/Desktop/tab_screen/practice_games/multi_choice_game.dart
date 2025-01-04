import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/mc_widget_correct_answer.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/mc_widget_wrong_answer.dart';

import 'list_game_level.dart';

class MultiChoiceGame extends StatefulWidget {
  const MultiChoiceGame({super.key});

  @override
  State<MultiChoiceGame> createState() => _MultiChoiceGameState();
}

class _MultiChoiceGameState extends State<MultiChoiceGame> {
  final List<Map<String, dynamic>> answers = [
    {"order": 1, "answer": "Answer 1"},
    {"order": 2, "answer": "Answer 2"},
    {"order": 3, "answer": "Answer 3"},
  ];

  bool? isAnswerCorrect;

  void handleAnswer(int order, String answer) {
    // Giả sử câu trả lời đúng là "Answer 1"
    bool correct = answer == "Answer 1";
    setState(() {
      isAnswerCorrect = correct;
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
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/gamebuttonimages/exit_image.png',
                  height: 100,
                  width: 100,
                ),
                SizedBox(height: 20),
                Text(
                  'Đợi chút, đừng đi mà! Bạn sẽ mất hết tiến trình của bài học này nếu thoát bây giờ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff1cb0f6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      minimumSize: Size(120, 40),
                    ),
                    child: Text(
                      'Tiếp tục học',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: ElevatedButton(
                    onPressed: () {
                     Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ListGameLevel()),
    );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      minimumSize: Size(120, 40),
                    ),
                    child: Text(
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
    if (isAnswerCorrect == true) {
      return Scaffold(
        body: CorrectAnswerWidget(
          progressBarWidth: MediaQuery.of(context).size.width * 0.5,
          onNext: () {
            setState(() {
              isAnswerCorrect = null;
            });
          },
        ),
      );
    } else if (isAnswerCorrect == false) {
      return Scaffold(
        body: WrongAnswerWidget(
          progressBarWidth: MediaQuery.of(context).size.width * 0.5,
          onNext: () {
            setState(() {
              isAnswerCorrect = null;
            });
          },
        ),
      );
    }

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
                    onPressed: _showExitDialog,
                    icon: Icon(
                      EvaIcons.close,
                      color: Color(0xffafafaf),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 10),
                    width: progressBarWidth,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                        backgroundColor: Colors.transparent,
                        value: 0.5, // Example value for progress
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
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
                  'Chọn nghĩa đúng',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 10),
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
                            "Câu hỏi",
                            style: TextStyle(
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
                // Dynamically generate buttons
                ...answers.map((answer) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.4,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () =>
                            handleAnswer(answer['order'], answer['answer']),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: Color(0xffe5e5e5),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          "(${answer['order']}) ${answer['answer']}",
                          style: TextStyle(
                            color: Color(0xffafafaf),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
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
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: Color(0xffe5e5e5),
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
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
                        backgroundColor: Color(0xffe5e5e5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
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
