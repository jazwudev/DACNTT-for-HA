import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class StreakWidget extends StatefulWidget {
  final int streak;
  const StreakWidget({
    super.key,
    required this.streak,
  });

  @override
  State<StreakWidget> createState() => _StreakWidgetState();
}

class _StreakWidgetState extends State<StreakWidget> {
  @override
  Widget build(BuildContext context) {
    final bool isFireActive = widget.streak >= 3;

    return Column(
      children: [
        Icon(
          FontAwesomeIcons.fire,
          color: isFireActive ? Colors.orange : Colors.grey,
          size: 60,
        ),
        const SizedBox(height: 8),
        Text(
          '${widget.streak} ngày',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isFireActive ? Colors.orange : Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isFireActive ? 'Ngọn lửa đang cháy!' : 'Hãy tiếp tục điểm danh!',
          style: TextStyle(
            fontSize: 12,
            color: isFireActive ? Colors.orange : Colors.black54,
          ),
        ),
      ],
    );
  }
}
