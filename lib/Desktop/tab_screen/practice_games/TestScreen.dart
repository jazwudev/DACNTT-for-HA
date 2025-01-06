import 'package:flutter/material.dart';
import 'package:my_project/Api/TestService.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/TestDetailScreen.dart';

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
      appBar: AppBar(
        title: const Text("Bài kiểm tra"),
      ),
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
                  : ListView(
                      padding: const EdgeInsets.all(16.0),
                      children: tests!.entries.map((entry) {
                        final test = entry.value;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16.0),
                          child: ListTile(
                            title: Text(test["title"]),
                            subtitle: Text(test["description"]),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TestDetailScreen(testId: entry.key),
                                ),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
    );
  }
}