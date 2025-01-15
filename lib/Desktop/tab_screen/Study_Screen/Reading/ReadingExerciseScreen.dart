import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/ReadingDetailScreen.dart';
import 'package:iconsax/iconsax.dart'; // Import iconsax
import 'package:my_project/reusable_card.dart'; // Import ReusableCard

class ReadingExerciseScreen extends StatefulWidget {
  final Map<String, dynamic>? reading;
  const ReadingExerciseScreen({
    super.key,
    required this.reading,
  });

  @override
  // ignore: library_private_types_in_public_api
  _ReadingExerciseScreenState createState() => _ReadingExerciseScreenState();
}

class _ReadingExerciseScreenState extends State<ReadingExerciseScreen> {
  String errorMessage = "";
  final bool _isLoading = false; // Thêm trạng thái loading

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
        color: const Color(0xFFF8F9FA), // Nền của body
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage.isNotEmpty
                ? Center(
                    child: Padding(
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
                    : Center(
                        child: SizedBox(
                          width: 800, // Giới hạn chiều rộng
                          child: ListView.builder(
                            padding: const EdgeInsets.all(8.0),
                            itemCount: widget.reading!.length,
                            itemBuilder: (context, index) {
                              final key = widget.reading!.keys.elementAt(index);
                              final exercise = widget.reading![key];
                              final content = exercise["content"] as String;

                              final title = content.split("\n")[0].trim();
                              final subtitle = exercise["subtitle"] ??
                                  "Click to view details";

                              return ReusableCard(
                                title: title,
                                subtitle: subtitle,
                                iconData: Iconsax.document_text,
                                iconColor: Colors.purple,
                                iconBgColor: Colors.purple.withOpacity(0.1),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ReadingDetailScreen(
                                        reading: exercise,
                                        isTest: false,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
      ),
    );
  }
}
