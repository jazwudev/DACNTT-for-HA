import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class FillBlankGame extends StatefulWidget {
  final String levelId;
  final Map<String, dynamic> levelData;

  const FillBlankGame({
    super.key,
    required this.levelId,
    required this.levelData,
  });

  @override
  State<FillBlankGame> createState() => _FillBlankGameState();
}

class _FillBlankGameState extends State<FillBlankGame> {
  String? selectedAnswer;
  bool isFooterChanged = false;
  bool? isCorrect;
  int currentQuestionIndex = 0;
  double progressValue = 0.0;
  final TextEditingController _answerController = TextEditingController();
  TtsState ttsState = TtsState.stopped;
  bool isSpeaking = false;
  final FlutterTts flutterTts = FlutterTts();

  List<Map<String, dynamic>> get questions {
    return widget.levelData.entries
        .map((entry) => entry.value as Map<String, dynamic>)
        .toList();
  }

  Map<String, dynamic> get currentQuestion {
    return questions[currentQuestionIndex];
  }

  String get correctAnswer {
    return currentQuestion['correctAnswer'] ?? '';
  }

  void toggleSpeak() async {
    if (isSpeaking) {
      await flutterTts.stop();
      setState(() {
        isSpeaking = false;
      });
    } else {
      if (correctAnswer.isNotEmpty) {
        await speakAnswer(correctAnswer);
      }
    }
  }

  Future<void> speakAnswer(String text) async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.8);
    await flutterTts.speak(text);
    setState(() {
      isSpeaking = true;
    });
  }

  void handleAnswer(String answer) {
    setState(() {
      selectedAnswer = answer;
    });
  }

  void checkAnswer() {
    if (selectedAnswer == null || selectedAnswer!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng nhập câu trả lời')));
      return;
    }

    setState(() {
      isCorrect = (selectedAnswer?.toLowerCase().trim() ==
          correctAnswer.toLowerCase().trim());
      isFooterChanged = true;
    });
  }

  void nextQuestion() {
    setState(() {
      if (currentQuestionIndex < questions.length - 1) {
        currentQuestionIndex++;
        selectedAnswer = null;
        _answerController.clear();
        isFooterChanged = false;
        isCorrect = null;
        progressValue = (currentQuestionIndex + 1) / questions.length;
      } else {
        Navigator.pop(context);
      }
    });
  }

  void resetFooter() {
    setState(() {
      isFooterChanged = false;
      selectedAnswer = null;
      _answerController.clear();
    });
  }

  @override
  void dispose() {
    _answerController.dispose();
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildHeader(),
            _buildQuestionAndAnswerSection(),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    double screenWidth = MediaQuery.of(context).size.width;
    double progressBarWidth = screenWidth * 0.5;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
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
                value: progressValue,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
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
    );
  }

  Widget _buildQuestionAndAnswerSection() {
    return Expanded(
      child: SingleChildScrollView(
        padding:
            const EdgeInsets.symmetric(horizontal: 16.0), 
        child: Column(
          children: [
            const SizedBox(height: 20), 
            const Text(
              'Fill in the blank!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20), 
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/gamebuttonimages/fillblank.png',
                  width: 100,
                  height: 100,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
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
                          currentQuestion['sentence'] ??
                              "Question: ______ is what?",
                          style: const TextStyle(
                            color: Color(0xff4b4b4b),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                          softWrap: true, 
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20), 
            IconButton(
              onPressed: toggleSpeak,
              icon: Icon(
                isSpeaking ? EvaIcons.volumeOff : EvaIcons.volumeUp,
                size: 40,
                color: const Color(0xff1cb0f6),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16.0), 
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: const Color(0xFFe5e5e5),
                    width: 2.0,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: TextField(
                    controller: _answerController,
                    onChanged: handleAnswer,
                    maxLines: null, 
                    decoration: const InputDecoration(
                      hintText: "Nhập đáp án của bạn",
                      border: InputBorder.none, 
                      focusedBorder:
                          InputBorder.none, 
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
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
              color: isCorrect!
                  ? const Color(0xffd7ffb8)
                  : const Color(0xffffd1d1),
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
                                  ? const Color(0xff59a700)
                                  : const Color(0xffd9534f),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isCorrect! ? "Great!" : "Try Again!",
                              style: TextStyle(
                                color: isCorrect!
                                    ? const Color(0xff59a700)
                                    : const Color(0xffd9534f),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: nextQuestion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isCorrect!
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
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!isCorrect!)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Text(
                          "Correct Answer: $correctAnswer",
                          style: const TextStyle(
                            color: Color(0xffd9534f),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                          softWrap: true, 
                        ),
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
                    onPressed:
                        selectedAnswer != null && selectedAnswer!.isNotEmpty
                            ? checkAnswer
                            : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff1cb0f6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      disabledBackgroundColor: Colors.grey[300],
                    ),
                    child: const Text(
                      "Kiểm tra",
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
    );
  }
}

enum TtsState { playing, stopped }
