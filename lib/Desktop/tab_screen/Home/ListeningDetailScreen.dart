import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class ListeningDetailScreen extends StatefulWidget {
  final Map<String, dynamic> video;
  final Function(String) setState;

  const ListeningDetailScreen({
    super.key,
    required this.video,
    required this.setState,
  });

  @override
  _ListeningDetailScreenState createState() => _ListeningDetailScreenState();
}

class _ListeningDetailScreenState extends State<ListeningDetailScreen> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.video["videoId"],
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.video["title"]),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            YoutubePlayer(
              controller: _controller,
              showVideoProgressIndicator: true,
              progressIndicatorColor: Colors.blueAccent,
              progressColors: const ProgressBarColors(
                playedColor: Colors.blue,
                handleColor: Colors.blueAccent,
              ),
              onReady: () {
                print("Video is ready to play.");
              },
            ),
            const SizedBox(height: 16),
            Text(
              widget.video["description"],
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
            const SizedBox(height: 24),
            ..._buildQuestions(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildQuestions() {
    return [
      const Text(
        "Questions",
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      const QuestionWidget(
        question: "What is the main topic of the video?",
        options: ["Weather", "Food", "Travel"],
        correctAnswer: "Weather",
      ),
      const QuestionWidget(
        question: "Where are the speakers?",
        options: ["At home", "In a restaurant", "At the airport"],
        correctAnswer: "In a restaurant",
      ),
    ];
  }
}

class QuestionWidget extends StatefulWidget {
  final String question;
  final List<String> options;
  final String correctAnswer;

  const QuestionWidget({super.key, 
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  @override
  _QuestionWidgetState createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  String? selectedAnswer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.question,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        ...widget.options.map<Widget>((option) {
          return RadioListTile(
            value: option,
            groupValue: selectedAnswer,
            onChanged: (value) {
              setState(() {
                selectedAnswer = value;
              });
              if (value == widget.correctAnswer) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Correct!")),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Incorrect!")),
                );
              }
            },
            title: Text(option),
          );
        }),
      ],
    );
  }
}