import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';

class CorrectAnswerWidget extends StatefulWidget {
  final double progressBarWidth;
  final Function onNext;

  const CorrectAnswerWidget({
    super.key,
    required this.progressBarWidth,
    required this.onNext,
  });

  @override
  State<CorrectAnswerWidget> createState() => _CorrectAnswerWidgetState();
}

class _CorrectAnswerWidgetState extends State<CorrectAnswerWidget> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const Spacer(), // Đẩy nội dung xuống dưới cùng
          Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Color(0xFFe5e5e5),
                  width: 1.0,
                ),
              ),
            ),
            child: Container(
              color: const Color(0xffd7ffb8),
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          EvaIcons.checkmarkCircle2,
                          size: 40,
                          color: Color(0xff59a700),
                        ),
                        Text(
                          "Tuyệt vời",
                          style: TextStyle(
                            color: Color(0xff59a700),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        widget.onNext();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff58cc06),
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
          ),
        ],
      ),
    );
  }
}