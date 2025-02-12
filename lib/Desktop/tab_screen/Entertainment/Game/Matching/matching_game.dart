// ignore_for_file: deprecated_member_use, duplicate_ignore

import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MatchingGame extends StatefulWidget {
  final String levelId;
  final Map<String, dynamic> levelData;

  const MatchingGame({
    super.key,
    required this.levelId,
    required this.levelData,
  });

  @override
  State<MatchingGame> createState() => _MatchingGameState();
}

class _MatchingGameState extends State<MatchingGame> {
  int currentQuestionIndex = 0;
  double progressValue = 0.0;
  List<bool> isMatched = [];
  List<int> selectedIndices = [-1, -1];
  List<String> shuffledLeftItems = [];
  List<String> shuffledRightItems = [];

  List<Map<String, dynamic>> get questions {
    return widget.levelData.entries
        .where((entry) =>
            entry.value is Map<String, dynamic> &&
            entry.value['pairs'] is Map<String, dynamic>)
        .map((entry) => entry.value as Map<String, dynamic>)
        .toList();
  }

  Map<String, dynamic> get currentQuestion {
    return questions.isNotEmpty ? questions[currentQuestionIndex] : {};
  }

  List<String> get leftItems {
    final pairs = currentQuestion['pairs'];
    return pairs is Map<String, dynamic>
        ? pairs.keys.map((dynamic key) => key.toString()).toList()
        : [];
  }

  List<String> get rightItems {
    final pairs = currentQuestion['pairs'];
    return pairs is Map<String, dynamic>
        ? pairs.values.map((dynamic value) => value.toString()).toList()
        : [];
  }

  void shuffleItems() {
    shuffledLeftItems = List.from(leftItems)..shuffle();
    shuffledRightItems = List.from(rightItems)..shuffle();
  }

  bool isCorrectMatch(int leftIndex, int rightIndex) {
    String leftItem = shuffledLeftItems[leftIndex];
    String rightItem = shuffledRightItems[rightIndex];
    return currentQuestion['pairs'][leftItem] == rightItem;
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

void nextQuestion() {
  setState(() {
    if (currentQuestionIndex < questions.length - 1) {
      currentQuestionIndex++;
      isMatched = List.filled(shuffledLeftItems.length, false);
      selectedIndices = [-1, -1];
      progressValue = (currentQuestionIndex + 1) / questions.length;
      shuffleItems();
    } else {
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  });
}


  @override
  void initState() {
    super.initState();
    shuffleItems();
    isMatched = List.filled(shuffledLeftItems.length, false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _buildGameContent(),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildGameContent() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha((0.2 * 255).toInt()),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: _buildQuestionSection(),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(EvaIcons.arrowBack, color: Colors.black87),
          ).animate().fadeIn().slideX(begin: -0.1),
          Expanded(
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.6,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progressValue,
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
                    backgroundColor: Colors.transparent,
                  ),
                ),
              ),
            ),
          ),
          const Icon(
            EvaIcons.heart,
            color: Colors.red,
            size: 28,
          ).animate().shake(
            duration: 1.seconds,
            delay: 0.5.seconds,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: shuffledLeftItems
                  .asMap()
                  .entries
                  .map((entry) => _buildItem(entry.value, entry.key, true))
                  .toList(),
            ),
            const SizedBox(width: 20),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: shuffledRightItems
                  .asMap()
                  .entries
                  .map((entry) => _buildItem(entry.value, entry.key, false))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(String text, int index, bool isLeft) {
    bool isSelected = (isLeft && selectedIndices[0] == index) ||
        (!isLeft && selectedIndices[1] == index);
    bool isItemMatched = isLeft && isMatched[index];

    return GestureDetector(
      onTap: () => handleItemTap(index, isLeft),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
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
          boxShadow: isSelected || isItemMatched
              ? [
                  BoxShadow(
                    color: (isItemMatched ? Colors.green : Colors.blue).withAlpha((0.2 * 255).toInt()),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLeft)
              const Icon(
                EvaIcons.questionMarkCircle,
                color: Colors.blue,
                size: 20,
              ),
            const SizedBox(width: 8),
            Text(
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
          ],
        ),
      ).animate().fadeIn().scale(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1.0, 1.0),
            duration: 300.milliseconds,
          ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha((0.2 * 255).toInt()),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildElevatedButton(
            text: "Bỏ qua",
            onPressed: nextQuestion,
            isPrimary: false,
          ),
          _buildElevatedButton(
            text: "Tiếp tục",
            onPressed: isMatched.every((matched) => matched) ? nextQuestion : null,
            isPrimary: true,
          ),
        ],
      ),
    ).animate().slideY(begin: 0.5);
  }

  Widget _buildElevatedButton({
    required String text,
    required VoidCallback? onPressed,
    bool isPrimary = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? Color(0xFF4CAF50) : Colors.white,
        foregroundColor: isPrimary ? Colors.white : Colors.black87,
        side: isPrimary ? null : BorderSide(color: Colors.grey[300]!),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}