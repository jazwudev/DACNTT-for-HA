import 'package:flutter/material.dart';
import 'package:my_project/Api/TestService.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/TestDetailScreen.dart';
import 'package:my_project/Desktop/widgets/game_button.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  _TestScreenState createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  Map<String, dynamic>? tests; // Danh sách bài kiểm tra
  bool isLoading = false; // Trạng thái loading
  String errorMessage = ''; // Thông báo lỗi

  @override
  void initState() {
    super.initState();
    fetchTests(); // Gọi API khi màn hình được khởi tạo
  }

  // Lấy danh sách bài kiểm tra từ API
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
      backgroundColor: Colors.white,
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
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      // scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(16.0),
                      itemCount: tests!.length,
                      itemBuilder: (context, index) {
                        final entry = tests!.entries.elementAt(index);
                        final test = entry.value;
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width*0.2,
                            child: GameButton(
                              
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
                              imagePath: 'assets/images/testimages/TI${index}.png',
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
