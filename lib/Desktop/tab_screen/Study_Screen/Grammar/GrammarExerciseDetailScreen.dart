import 'package:flutter/material.dart';
import 'package:my_project/Desktop/widgets/custom_text_field.dart';

class GrammarExerciseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const GrammarExerciseDetailScreen({super.key, required this.exercise});

  @override
  _GrammarExerciseDetailScreenState createState() =>
      _GrammarExerciseDetailScreenState();
}

class _GrammarExerciseDetailScreenState
    extends State<GrammarExerciseDetailScreen> {
  Map<int, dynamic> userAnswers = {};

  List<int> selectedIndices = [-1, -1];
  List<bool> isMatched = [];
  List<String> shuffledLeftItems = [];
  List<String> shuffledRightItems = [];

  @override
  void initState() {
    super.initState();
    if (widget.exercise['type'] == 'matching') {
      _initializeMatchingGame();
    }
  }

  void _initializeMatchingGame() {
    final questions = widget.exercise['questions'];
    final pairs = questions.map((question) => question['part1']).toList();
    shuffledLeftItems = List.from(pairs)..shuffle();
    shuffledRightItems = List.from(pairs.map((part1) {
      return questions
          .firstWhere((question) => question['part1'] == part1)['part2'];
    }))
      ..shuffle();
    isMatched = List.filled(shuffledLeftItems.length, false);
  }

  bool isCorrectMatch(int leftIndex, int rightIndex) {
    final leftItem = shuffledLeftItems[leftIndex];
    final rightItem = shuffledRightItems[rightIndex];
    final question = widget.exercise['questions'].firstWhere(
      (question) => question['part1'] == leftItem,
    );
    return question['part2'] == rightItem;
  }

  void handleItemTap(int index, bool isLeft) {
    setState(() {
      if (isLeft) {
        selectedIndices[0] = index;
      } else {
        selectedIndices[1] = index;
      }

      if (selectedIndices[0] != -1 && selectedIndices[1] != -1) {
        if (isCorrectMatch(selectedIndices[0], selectedIndices[1])) {
          isMatched[selectedIndices[0]] = true;
        }
        selectedIndices = [-1, -1];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.exercise['instructions'] ?? 'Grammar Exercise Detail',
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
        child: SizedBox(
          width: 800, // Giới hạn chiều rộng của nội dung
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.exercise['instructions'] ?? 'No instructions',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (widget.exercise['type'] == 'matching') _buildMatchingGame(),
                if (widget.exercise['type'] == 'multiple_choice')
                  _buildMultipleChoiceQuestions(widget.exercise['questions']),
                if (widget.exercise['type'] == 'ordering')
                  _buildOrderingQuestions(widget.exercise['questions']),
                if (widget.exercise['type'] == 'gap_fill')
                  _buildGapFillQuestions(widget.exercise['questions']),
                if (widget.exercise['type'] == 'grouping')
                  _buildGroupingQuestions(widget.exercise['groups']),
                if (widget.exercise['type'] == 'error_correction')
                  _buildErrorCorrectionQuestions(widget.exercise['questions']),
                if (widget.exercise['type'] == 'true_false')
                  _buildTrueFalseQuestions(widget.exercise['questions']),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _submitAnswers,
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
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMatchingGame() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: shuffledLeftItems
                  .asMap()
                  .entries
                  .map((entry) => _buildItem(entry.value, entry.key, true))
                  .toList(),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: shuffledRightItems
                  .asMap()
                  .entries
                  .map((entry) => _buildItem(entry.value, entry.key, false))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItem(String text, int index, bool isLeft) {
    bool isSelected = (isLeft && selectedIndices[0] == index) ||
        (!isLeft && selectedIndices[1] == index);
    bool isItemMatched = isLeft && isMatched[index];

    return GestureDetector(
      onTap: () => handleItemTap(index, isLeft),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: isItemMatched
              ? Colors.green.withOpacity(0.1)
              : isSelected
                  ? Colors.blue.withOpacity(0.1)
                  : Colors.white,
          border: Border.all(
            color: isItemMatched
                ? Colors.green
                : isSelected
                    ? Colors.blue
                    : Colors.grey[300]!,
            width: 2.0,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isItemMatched
                ? Colors.green
                : isSelected
                    ? Colors.blue
                    : Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          softWrap: true,
          overflow: TextOverflow.visible,
        ),
      ),
    );
  }

  void _submitAnswers() {
    if (widget.exercise['type'] == 'matching') {
      for (var i = 0; i < isMatched.length; i++) {
        if (isMatched[i]) {
          print('Pair ${i + 1}: Correct!');
        } else {
          print('Pair ${i + 1}: Incorrect.');
        }
      }
    } else {
      for (var entry in userAnswers.entries) {
        final questionId = entry.key;
        final userAnswer = entry.value;
        final correctAnswer = _getCorrectAnswer(questionId);

        if (userAnswer == correctAnswer) {
          print('Question $questionId: Correct!');
        } else {
          print(
              'Question $questionId: Incorrect. Correct answer: $correctAnswer');
        }
      }
    }
  }

  dynamic _getCorrectAnswer(int questionId) {
    final questions = widget.exercise['questions'];
    for (var question in questions) {
      if (question['id'] == questionId) {
        return question['answer'];
      }
    }
    return null;
  }

Widget _buildMultipleChoiceQuestions(List<dynamic> questions) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: questions.map((question) {
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Hiển thị câu hỏi
              Text(
                question['sentence'] ?? 'No sentence',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Trường nhập liệu để người dùng nhập đáp án
              TextField(
                decoration: InputDecoration(
                  hintText: "Nhập đáp án của bạn",
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Colors.grey,
                      width: 1,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: (value) {
                  // Lưu đáp án của người dùng
                  setState(() {
                    userAnswers[question['id']] = value;
                  });
                },
              ),
            ],
          ),
        ),
      );
    }).toList(),
  );
}

  Widget _buildOrderingQuestions(List<dynamic> questions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Arrange the words: ${question['words'].join(', ')}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: TextEditingController(),
                  label: 'Your answer',
                  width: double.infinity,
                  onChanged: (value) {
                    setState(() {
                      userAnswers[question['id']] = value;
                    });
                  },
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGapFillQuestions(List<dynamic> questions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  question['sentence'] ?? 'No sentence',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: TextEditingController(),
                  label: 'Your answer',
                  width: double.infinity,
                  onChanged: (value) {
                    setState(() {
                      userAnswers[question['id']] = value;
                    });
                  },
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGroupingQuestions(List<dynamic> groups) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: groups.map((group) {
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hiển thị tên nhóm
              Text(
                group['name'] ?? 'No group name',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Hiển thị các cụm từ và cho phép người dùng chọn
              if (group['phrases'] != null)
                ...group['phrases'].map<Widget>((phrase) {
                  return DragTarget<String>(
                    onAcceptWithDetails: (data) {
                      setState(() {
                        // Thêm cụm từ vào nhóm hiện tại
                        if (!group['selectedPhrases'].contains(data)) {
                          group['selectedPhrases'].add(data);
                        }
                      });
                    },
                    builder: (context, candidateData, rejectedData) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          phrase,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),

              // Hiển thị các cụm từ đã được chọn vào nhóm
              if (group['selectedPhrases'] != null && group['selectedPhrases'].isNotEmpty)
                ...group['selectedPhrases'].map<Widget>((selectedPhrase) {
                  return Draggable<String>(
                    data: selectedPhrase,
                    feedback: Material(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          selectedPhrase,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    childWhenDragging: Container(), // Ẩn cụm từ khi đang kéo
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        selectedPhrase,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  );
                }).toList(),
            ],
          ),
        ),
      );
    }).toList(),
  );
}

  Widget _buildErrorCorrectionQuestions(List<dynamic> questions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  question['sentence'] ?? 'No sentence',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: TextEditingController(),
                  label: 'Corrected sentence',
                  width: double.infinity,
                  onChanged: (value) {
                    setState(() {
                      userAnswers[question['id']] = value;
                    });
                  },
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTrueFalseQuestions(List<dynamic> questions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  question['sentence'] ?? 'No sentence',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Radio(
                      value: true,
                      groupValue: userAnswers[question['id']],
                      onChanged: (value) {
                        setState(() {
                          userAnswers[question['id']] = value;
                        });
                      },
                    ),
                    const Text('True'),
                    Radio(
                      value: false,
                      groupValue: userAnswers[question['id']],
                      onChanged: (value) {
                        setState(() {
                          userAnswers[question['id']] = value;
                        });
                      },
                    ),
                    const Text('False'),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
