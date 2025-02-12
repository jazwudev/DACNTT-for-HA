import 'package:flutter/material.dart';

class MatchingGameWidget extends StatefulWidget {
  final Map<String, dynamic> exercise;
  final Function(Map<int, dynamic>) onAnswerChanged;

  const MatchingGameWidget({
    super.key, 
    required this.exercise,
    required this.onAnswerChanged, required bool isSubmitted
  });

  @override
  _MatchingGameWidgetState createState() => _MatchingGameWidgetState();
}

class _MatchingGameWidgetState extends State<MatchingGameWidget> {
  List<String> shuffledLeftItems = [];
  List<String> shuffledRightItems = [];
  List<bool> isMatched = [];
  List<int> selectedIndices = [-1, -1];
  Map<int, dynamic> userAnswers = {};

  @override
  void initState() {
    super.initState();
    _initializeMatchingGame();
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
          userAnswers[selectedIndices[0]] = {
            'left': shuffledLeftItems[selectedIndices[0]],
            'right': shuffledRightItems[selectedIndices[1]]
          };
        }
        selectedIndices = [-1, -1];
        widget.onAnswerChanged(userAnswers);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
              ? Colors.green.withAlpha((0.1 * 255).toInt())
              : isSelected
                  ? Colors.blue.withAlpha((0.1 * 255).toInt())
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
}
