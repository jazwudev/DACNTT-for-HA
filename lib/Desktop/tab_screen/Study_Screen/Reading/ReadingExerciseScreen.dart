import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Reading/ReadingDetailScreen.dart';
import 'package:zap/reusable_card.dart';

class ReadingExerciseScreen extends StatefulWidget {
  final Map<String, dynamic>? reading;
  final String? userId;
  const ReadingExerciseScreen({
    super.key,
    required this.reading, required this.userId,
  });

  @override
  State<ReadingExerciseScreen> createState() => _ReadingExerciseScreenState();
}

class _ReadingExerciseScreenState extends State<ReadingExerciseScreen> {
  String errorMessage = "";
  final bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                // Header với tiêu đề và nút close bên phải
                Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: MediaQuery.of(context).padding.top + 8,
                    bottom: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Reading Exercises",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 24,
                          color: Colors.black54,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
                // Nội dung hiển thị các bài tập
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : errorMessage.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    errorMessage,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.red,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        errorMessage = "";
                                      });
                                    },
                                    child: const Text("Retry"),
                                  ),
                                ],
                              ),
                            )
                          : widget.reading == null || widget.reading!.isEmpty
                              ? const Center(
                                  child: Text(
                                    "No reading exercises available.",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                )
                              : SizedBox(
                                  width: 800,
                                  child: GridView.builder(
                                    padding: const EdgeInsets.all(8.0),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 8.0,
                                      mainAxisSpacing: 8.0,
                                      childAspectRatio: 3,
                                    ),
                                    itemCount: widget.reading!.length,
                                    itemBuilder: (context, index) {
                                      final key =
                                          widget.reading!.keys.elementAt(index);
                                      final exercise = widget.reading![key];
                                      final title = exercise["title"] ?? '';
                                      final subtitle = exercise["subtitle"] ??
                                          "Click to view details";
                                      return ReusableCard(
                                        title: title,
                                        subtitle: subtitle,
                                        iconData: Iconsax.document_text,
                                        iconColor: Colors.purple,
                                        iconBgColor: Colors.purple
                                            .withAlpha((0.1 * 255).toInt()),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ReadingDetailScreen(
                                                exerciseId: key,
                                                reading: exercise,
                                                isTest: false, 
                                                userId: widget.userId,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
