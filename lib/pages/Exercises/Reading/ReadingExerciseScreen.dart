import 'package:flutter/material.dart';

import 'ReadingDetailScreen.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Reading Exercises",
          style: TextStyle(
            fontSize: 20, // Giảm kích thước font chữ
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Colors.blue,
        elevation: 2, // Giảm độ nâng của AppBar
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0), // Giảm padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (errorMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(8), // Giảm padding
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "Error: $errorMessage",
                  style: const TextStyle(color: Colors.red, fontSize: 14), // Giảm kích thước font chữ
                ),
              ),
            const SizedBox(height: 12), // Giảm khoảng cách
            if (widget.reading != null)
              Expanded(
                child: ListView.builder(
                  itemCount: widget.reading!.length,
                  itemBuilder: (context, index) {
                    final key = widget.reading!.keys.elementAt(index);
                    final exercise = widget.reading![key];
                    final content = exercise["content"] as String;

                    final title = content.split("\n")[0].trim();

                    return Card(
                      elevation: 2, // Giảm độ nâng của Card
                      margin: const EdgeInsets.symmetric(vertical: 6), // Giảm margin
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8), // Giảm bán kính bo tròn
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8), // Giảm bán kính bo tròn
                        onTap: () {
                          Navigator.push(context, 
                            MaterialPageRoute(builder: (context) => ReadingDetailScreen(reading: exercise))
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12.0), // Giảm padding
                          child: Row(
                            children: [
                              const Icon(
                                Icons.article,
                                size: 30, // Giảm kích thước icon
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 12), // Giảm khoảng cách
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        fontSize: 16, // Giảm kích thước font chữ
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4), // Giảm khoảng cách
                                    Text(
                                      "Click to view details",
                                      style: TextStyle(
                                        fontSize: 12, // Giảm kích thước font chữ
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16, // Giảm kích thước icon
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}