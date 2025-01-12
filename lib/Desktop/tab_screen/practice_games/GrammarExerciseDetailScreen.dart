import 'package:flutter/material.dart';

class GrammarExerciseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const GrammarExerciseDetailScreen({super.key, required this.exercise});

  @override
  _GrammarExerciseDetailScreenState createState() =>
      _GrammarExerciseDetailScreenState();
}

class _GrammarExerciseDetailScreenState
    extends State<GrammarExerciseDetailScreen> {
  // Biến lưu trữ câu trả lời của người dùng
  Map<int, dynamic> userAnswers = {};

  // Biến cho trò chơi matching
  List<int> selectedIndices = [-1, -1]; // Lưu chỉ số của các mục được chọn
  List<bool> isMatched = []; // Kiểm tra xem cặp nào đã được ghép đúng
  List<String> shuffledLeftItems = []; // Danh sách các mục bên trái (đã xáo trộn)
  List<String> shuffledRightItems = []; // Danh sách các mục bên phải (đã xáo trộn)

  @override
  void initState() {
    super.initState();
    if (widget.exercise['type'] == 'matching') {
      _initializeMatchingGame(); // Khởi tạo trò chơi matching nếu loại bài tập là matching
    }
  }

  // Khởi tạo trò chơi matching
  void _initializeMatchingGame() {
    final questions = widget.exercise['questions'];
    final pairs = questions.map((question) => question['part1']).toList();
    shuffledLeftItems = List.from(pairs)..shuffle(); // Xáo trộn các mục bên trái
    shuffledRightItems = List.from(pairs.map((part1) {
      return questions.firstWhere((question) => question['part1'] == part1)['part2'];
    }))..shuffle(); // Xáo trộn các mục bên phải
    isMatched = List.filled(shuffledLeftItems.length, false); // Khởi tạo danh sách isMatched
  }

  // Kiểm tra xem hai mục được chọn có khớp nhau không
  bool isCorrectMatch(int leftIndex, int rightIndex) {
    final leftItem = shuffledLeftItems[leftIndex];
    final rightItem = shuffledRightItems[rightIndex];
    final question = widget.exercise['questions'].firstWhere(
      (question) => question['part1'] == leftItem,
    );
    return question['part2'] == rightItem;
  }

  // Xử lý khi người dùng chọn một mục
  void handleItemTap(int index, bool isLeft) {
    setState(() {
      if (isLeft) {
        selectedIndices[0] = index; // Chọn mục bên trái
      } else {
        selectedIndices[1] = index; // Chọn mục bên phải
      }

      // Nếu cả hai mục đã được chọn, kiểm tra xem chúng có khớp nhau không
      if (selectedIndices[0] != -1 && selectedIndices[1] != -1) {
        if (isCorrectMatch(selectedIndices[0], selectedIndices[1])) {
          isMatched[selectedIndices[0]] = true; // Đánh dấu là đã ghép đúng
        }
        selectedIndices = [-1, -1]; // Đặt lại chỉ số đã chọn
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exercise['instructions'] ?? 'Grammar Exercise Detail'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hiển thị hướng dẫn bài tập
            Text(
              widget.exercise['instructions'] ?? 'No instructions',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Hiển thị các câu hỏi dựa trên loại bài tập
            if (widget.exercise['type'] == 'matching')
              _buildMatchingGame(), // Hiển thị trò chơi matching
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

            // Nút nộp bài
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _submitAnswers,
                child: const Text('Submit Answers'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Xây dựng giao diện cho trò chơi matching
  Widget _buildMatchingGame() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: shuffledLeftItems
                  .asMap()
                  .entries
                  .map((entry) => _buildItem(entry.value, entry.key, true))
                  .toList(),
            ),
            Column(
              children: shuffledRightItems
                  .asMap()
                  .entries
                  .map((entry) => _buildItem(entry.value, entry.key, false))
                  .toList(),
            ),
          ],
        ),
      ],
    );
  }

  // Xây dựng một mục trong trò chơi matching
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
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Xử lý khi người dùng nộp bài
  void _submitAnswers() {
    // Kiểm tra các cặp đã được ghép
    if (widget.exercise['type'] == 'matching') {
      for (var i = 0; i < isMatched.length; i++) {
        if (isMatched[i]) {
          print('Pair ${i + 1}: Correct!');
        } else {
          print('Pair ${i + 1}: Incorrect.');
        }
      }
    } else {
      // Kiểm tra đáp án của người dùng cho các loại bài tập khác
      for (var entry in userAnswers.entries) {
        final questionId = entry.key;
        final userAnswer = entry.value;
        final correctAnswer = _getCorrectAnswer(questionId);

        if (userAnswer == correctAnswer) {
          print('Question $questionId: Correct!');
        } else {
          print('Question $questionId: Incorrect. Correct answer: $correctAnswer');
        }
      }
    }
  }

  // Lấy đáp án đúng từ câu hỏi
  dynamic _getCorrectAnswer(int questionId) {
    final questions = widget.exercise['questions'];
    for (var question in questions) {
      if (question['id'] == questionId) {
        return question['answer'];
      }
    }
    return null;
  }

  // Hiển thị câu hỏi dạng Multiple Choice
  Widget _buildMultipleChoiceQuestions(List<dynamic> questions) {
    return Column(
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(question['sentence'] ?? 'No sentence'),
              ),
              ...question['options'].map<Widget>((option) {
                return RadioListTile(
                  title: Text(option),
                  value: option,
                  groupValue: userAnswers[question['id']],
                  onChanged: (value) {
                    setState(() {
                      userAnswers[question['id']] = value;
                    });
                  },
                );
              }).toList(),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Hiển thị câu hỏi dạng Ordering
  Widget _buildOrderingQuestions(List<dynamic> questions) {
    return Column(
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Arrange the words: ${question['words'].join(', ')}'),
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Your answer',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    userAnswers[question['id']] = value;
                  });
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Hiển thị câu hỏi dạng Gap Fill
  Widget _buildGapFillQuestions(List<dynamic> questions) {
    return Column(
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(question['sentence'] ?? 'No sentence'),
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Your answer',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    userAnswers[question['id']] = value;
                  });
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Hiển thị câu hỏi dạng Grouping
  Widget _buildGroupingQuestions(List<dynamic> groups) {
    return Column(
      children: groups.map((group) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Text(group['name'] ?? 'No group name'),
            children: group['phrases'].map<Widget>((phrase) {
              return CheckboxListTile(
                title: Text(phrase),
                value: userAnswers[phrase] ?? false,
                onChanged: (value) {
                  setState(() {
                    userAnswers[phrase] = value;
                  });
                },
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  // Hiển thị câu hỏi dạng Error Correction
  Widget _buildErrorCorrectionQuestions(List<dynamic> questions) {
    return Column(
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(question['sentence'] ?? 'No sentence'),
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Corrected sentence',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    userAnswers[question['id']] = value;
                  });
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Hiển thị câu hỏi dạng True/False
  Widget _buildTrueFalseQuestions(List<dynamic> questions) {
    return Column(
      children: questions.map((question) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(question['sentence'] ?? 'No sentence'),
              ),
              Row(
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
        );
      }).toList(),
    );
  }
}