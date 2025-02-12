import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/reusable_card.dart';

import 'WritingDetailScreen.dart';

class WritingExerciseScreen extends StatefulWidget {
  const WritingExerciseScreen({super.key});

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
      appBar: AppBar(
        backgroundColor: Color(0xFFfdfdfd),
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        title: const Text(
          "Writing Exercises",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              color: Color(0xFFF8F9FA),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCategorySection(
                        "Academic Writing", writingTopics["academic_writing"]),
                    _buildCategorySection(
                        "Creative Writing", writingTopics["creative_writing"]),
                    _buildCategorySection(
                        "Personal Writing", writingTopics["personal_writing"]),
                  ],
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
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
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
                      builder: (context) => WritingDetailScreen(writing: topic),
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
