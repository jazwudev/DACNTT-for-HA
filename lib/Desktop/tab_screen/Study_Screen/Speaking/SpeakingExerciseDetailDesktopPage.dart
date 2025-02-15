import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Speaking/StartSpeakingPageWeb.dart';

class SpeakingExerciseDetailDesktopPage extends StatefulWidget {
  final Map<String, dynamic> exercise;
  final String? exerciseId;
  final String? userId;
  const SpeakingExerciseDetailDesktopPage({
    super.key,
    required this.exercise,
    this.exerciseId,
    required this.userId
  });

  @override
  State<SpeakingExerciseDetailDesktopPage> createState() => _SpeakingExerciseDetailDesktopPageState();
}

class _SpeakingExerciseDetailDesktopPageState extends State<SpeakingExerciseDetailDesktopPage> {
  @override
  Widget build(BuildContext context) {
    List<String> dialogues = List<String>.from(widget.exercise['sample_sentences']);

    return Scaffold(
      backgroundColor: Color(0xfff2f4fa),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.exercise['title'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(FontAwesomeIcons.xmark,
                              color: Colors.black54))
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.exercise['subtitle'],
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  if (widget.exercise['image_url'] != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          widget.exercise['image_url'],
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  const Text(
                    'Dialogues:',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...dialogues.map((dialogue) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Card(
                        elevation: 6.0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        shadowColor:
                            Colors.black.withAlpha((0.2 * 255).toInt()),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16.0),
                          title: Text(
                            dialogue,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StartSpeakingPageWeb(
                                exerciseId: widget.exerciseId,
                                sampleSentences: dialogues, 
                                userId: widget.userId
                              ,),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF1c49ff),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: const Text(
                        "Start speaking",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
