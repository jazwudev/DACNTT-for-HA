import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';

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
      print("Failed to load writing topics: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Writing Exercises",
          style: TextStyle(
            fontSize: 18, // Giảm kích thước font chữ
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue,
        elevation: 2, // Giảm độ nâng của AppBar
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12.0), // Giảm padding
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
      padding: const EdgeInsets.all(12.0), // Giảm padding
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18, // Giảm kích thước font chữ
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 8), // Giảm khoảng cách
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: topics.length,
            itemBuilder: (context, index) {
              final topic = topics[index];
              return Card(
                elevation: 2, // Giảm độ nâng của Card
                margin: const EdgeInsets.symmetric(vertical: 4), // Giảm margin
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8), // Giảm bán kính bo tròn
                ),
                child: ListTile(
                  title: Text(
                    topic["topic"],
                    style: const TextStyle(
                      fontSize: 16, // Giảm kích thước font chữ
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WritingDetailScreen(writing: topic),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}