import 'package:flutter/material.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onTopicPressed;
  final VoidCallback onCoursePressed;
  final VoidCallback onReadingPressed;
  final VoidCallback onListeningPressed;
  final VoidCallback onWritingPressed;

  const HomeScreen({
    super.key,
    required this.onTopicPressed,
    required this.onCoursePressed, 
    required this.onReadingPressed, 
    required this.onListeningPressed, 
    required this.onWritingPressed,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            SingleChildScrollView(
              child: Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildOutlinedButton(context, 'Topic', widget.onTopicPressed),
                    const SizedBox(height: 20),
                    _buildOutlinedButton(context, 'Course', widget.onCoursePressed),
                    const SizedBox(height: 20),
                    _buildOutlinedButton(context, 'Reading', widget.onReadingPressed),
                    const SizedBox(height: 20),
                    _buildOutlinedButton(context, 'Listening', widget.onListeningPressed),
                    const SizedBox(height: 20),
                    _buildOutlinedButton(context, 'Writing', widget.onWritingPressed),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  InforContainer(
                    title: 'Title',
                    buttonText: 'Xem thêm',
                    imagePath: 'assets/images/cardcourseimage/CC001.png',
                    description:
                        'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này.',
                    onButtonPressed: () {},
                  ),
                  const SizedBox(height: 20),
                  InforContainer(
                    title: 'Title',
                    buttonText: 'Xem thêm',
                    imagePath: 'assets/images/cardcourseimage/CC001.png',
                    description:
                        'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này.',
                    onButtonPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutlinedButton(
      BuildContext context, String label, VoidCallback onPressed) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.4,
      height: MediaQuery.of(context).size.height * 0.2,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF1c49ff)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          foregroundColor: Colors.black,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}
