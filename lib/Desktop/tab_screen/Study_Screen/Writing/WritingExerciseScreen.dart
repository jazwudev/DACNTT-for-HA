import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:zap/Api/ExerciseService.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Writing/WritingDetailScreen.dart';
import 'package:zap/reusable_card.dart';

class WritingExerciseScreen extends StatefulWidget {
  final String? userId;
  const WritingExerciseScreen({super.key, required this.userId});

  @override
  State<WritingExerciseScreen> createState() => _WritingExerciseScreenState();
}

class _WritingExerciseScreenState extends State<WritingExerciseScreen> {
  Map<String, dynamic> writingTopics = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWritingTopics();
  }

  Future<void> _loadWritingTopics() async {
    try {
      final topics = await ExerciseService().getWritingTopics();
      setState(() {
        writingTopics = topics;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (kDebugMode) {
        print("Failed to load writing topics: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff2f4fa),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SizedBox(
                width: 800,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.7,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Writing Exercises",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  FontAwesomeIcons.xmark,
                                  size: 24,
                                  color: Colors.black54,
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                          _buildCategorySection("Academic Writing",
                              writingTopics["academic_writing"]),
                          _buildCategorySection("Creative Writing",
                              writingTopics["creative_writing"]),
                          _buildCategorySection("Personal Writing",
                              writingTopics["personal_writing"]),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildCategorySection(String title, List<dynamic>? topics) {
    if (topics == null || topics.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Text(
          "No topics available for $title.",
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(8.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8.0,
              mainAxisSpacing: 8.0,
              childAspectRatio: 2,
            ),
            itemCount: topics.length,
            itemBuilder: (context, index) {
              final topic = topics[index];
              return ReusableCard(
                title: topic["topic"] ?? "Untitled Topic",
                subtitle: "Click to view details",
                iconData: Iconsax.edit,
                iconColor: Colors.green,
                iconBgColor: Colors.greenAccent.withAlpha((0.2 * 255).toInt()),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WritingDetailScreen(writing: topic, userId: widget.userId,),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
