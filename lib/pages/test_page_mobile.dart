import 'package:flutter/material.dart';
import 'package:my_project/Api/TestService.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/TestDetailScreen.dart';
import 'package:my_project/Desktop/widgets/test_button.dart';

class TestPageMobile extends StatefulWidget {
  const TestPageMobile({super.key});

  @override
  State<TestPageMobile> createState() => _TestPageMobileState();
}

class _TestPageMobileState extends State<TestPageMobile> {
  Map<String, dynamic>? tests;
  bool isLoading = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchTests();
  }

  Future<void> fetchTests() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final data = await TestService.getTests();
      if (mounted) {
        setState(() {
          tests = data;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Failed to load tests: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf3f3f3),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                )
              : tests == null || tests!.isEmpty
                  ? const Center(
                      child: Text(
                        "Không có bài kiểm tra nào",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            "Các bài kiểm tra hiện có",
                            style: TextStyle(
                                fontSize: 18,
                                color: Color(0xff090909),
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16.0),
                            itemCount: tests!.length,
                            itemBuilder: (context, index) {
                              final entry = tests!.entries.elementAt(index);
                              final test = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: TestButton(
                                  title: test["title"],
                                  description: test["description"],
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            TestDetailScreen(testId: entry.key),
                                      ),
                                    );
                                  },
                                  imagePath:
                                      'assets/images/testimages/TI$index.png',
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }
}
