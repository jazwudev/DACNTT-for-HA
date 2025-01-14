import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Desktop/tab_screen/Home/WritingDetailScreen.dart';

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
      print("Failed to load writing topics: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Writing Exercises"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategorySection("Academic Writing", writingTopics["academic_writing"]),
                  _buildCategorySection("Creative Writing", writingTopics["creative_writing"]),
                  _buildCategorySection("Personal Writing", writingTopics["personal_writing"]),
                ],
              ),
            ),
    );
  }

  Widget _buildCategorySection(String title, List<dynamic> topics) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: topics.length,
            itemBuilder: (context, index) {
              final topic = topics[index];
              return ListTile(
                title: Text(topic["topic"]),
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