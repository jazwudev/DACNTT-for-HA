import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:js' as js;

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

  void toggleSpeak() {
    if (kIsWeb) {
      if (!isSpeaking && correctAnswer.isNotEmpty) {
        speakAnswerWeb(correctAnswer);
      } else {
        js.context.callMethod('eval', ['''
          if ('speechSynthesis' in window) {
            window.speechSynthesis.cancel();
          }
        ''']);
        setState(() {
          isSpeaking = false;
        });
      }
    }
  }

  void speakAnswerWeb(String text) {
    if (kIsWeb && js.context.hasProperty('speechSynthesis')) {
      js.context.callMethod('eval', ['''
        function speakText(text) {
          if ('speechSynthesis' in window) {
            const utterance = new SpeechSynthesisUtterance(text);
            utterance.lang = 'en-US';
            utterance.rate = 0.8;
            window.speechSynthesis.speak(utterance);
          }
        }
        speakText("$text");
      ''']);
      setState(() {
        isSpeaking = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trình duyệt không hỗ trợ phát âm'))
      );
    }
  }

  void handleAnswer(String answer) {
    setState(() {
      selectedAnswer = answer;
    });
  }

  void checkAnswer() {
    if (selectedAnswer == null || selectedAnswer!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập câu trả lời'))
      );
      return;
    }

    setState(() {
      isCorrect = (selectedAnswer?.toLowerCase().trim() == correctAnswer.toLowerCase().trim());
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
    if (kIsWeb) {
      js.context.callMethod('eval', ['''
        if ('speechSynthesis' in window) {
          window.speechSynthesis.cancel();
        }
      ''']);
    }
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
    return Column(
      children: [
        const Text(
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
            const SizedBox(width: 10),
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
                    currentQuestion['sentence'] ?? "Question: ______ is what?",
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
        IconButton(
          onPressed: toggleSpeak,
          icon: Icon(
            ttsState == TtsState.playing ? EvaIcons.volumeOff : EvaIcons.volumeUp,
            size: 40,
            color: const Color(0xff1cb0f6),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.6,
          child: TextField(
            controller: _answerController,
            onChanged: handleAnswer,
            decoration: InputDecoration(
              hintText: "Nhập đáp án của bạn",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xffe5e5e5),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xff1cb0f6),
                ),
              ),
            ),
          ),
        ),
      ],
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
              color: isCorrect! ? const Color(0xffd7ffb8) : const Color(0xffffd1d1),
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
                              isCorrect! ? EvaIcons.checkmarkCircle2 : EvaIcons.closeCircle,
                              size: 40,
                              color: isCorrect! ? const Color(0xff59a700) : const Color(0xffd9534f),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isCorrect! ? "Great!" : "Try Again!",
                              style: TextStyle(
                                color: isCorrect! ? const Color(0xff59a700) : const Color(0xffd9534f),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: nextQuestion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isCorrect! ? const Color(0xff58cc06) : const Color(0xffff4c4b),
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
                      Text(
                        "Correct Answer: $correctAnswer",
                        style: const TextStyle(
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
                    onPressed: selectedAnswer != null && selectedAnswer!.isNotEmpty ? checkAnswer : null,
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