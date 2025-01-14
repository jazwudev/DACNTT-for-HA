import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/reusable_card.dart';
import 'ReadingDetailScreen.dart';

class ReadingExerciseScreen extends StatefulWidget {
  final Map<String, dynamic>? readingList;

  const ReadingExerciseScreen({
    super.key,
    required this.readingList,
  });

  @override
  // ignore: library_private_types_in_public_api
  _ReadingExerciseScreenState createState() => _ReadingExerciseScreenState();
}

class _ReadingExerciseScreenState extends State<ReadingExerciseScreen> {
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFfdfdfd),
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        title: const Text(
          "Reading Exercises",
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
      body: Container(
        color: const Color(0xFFF8F9FA),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (errorMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "Error: $errorMessage",
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (widget.readingList != null && widget.readingList!.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.readingList!.length,
                    itemBuilder: (context, index) {
                      // ignore: collection_methods_unrelated_type
                      final key = widget.readingList!.keys.elementAt(index);
                      final exercise = widget.readingList![key];
                      final content = exercise["content"] as String;

                      final title = content.split("\n")[0].trim();
                      final subtitle =
                          exercise["subtitle"] ?? "Click to view details";

                      return ReusableCard(
                        title: title,
                        subtitle: subtitle,
                        iconData: Iconsax.book_1,
                        iconColor: Colors.purple,
                        iconBgColor: Colors.purple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReadingDetailScreen(
                                reading: exercise, isTest: false,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                )
              else
                const Center(
                  child: Text(
                    "No reading exercises available.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
