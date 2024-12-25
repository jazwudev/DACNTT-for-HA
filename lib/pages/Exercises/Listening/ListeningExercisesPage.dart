import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Exercises/Listening/AddListeningExercisePage.dart';
import 'package:my_project/pages/Exercises/Listening/ListeningExerciseDetailPage.dart'; // Thêm import này

class ListeningExercisesPage extends StatefulWidget {
  const ListeningExercisesPage({super.key});

  @override
  _ListeningExercisesPageState createState() => _ListeningExercisesPageState();
}

class _ListeningExercisesPageState extends State<ListeningExercisesPage> {
  List<Map<String, dynamic>> exercises = [];
  bool isLoading = true;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    fetchListeningExercises();
  }

  Future<void> fetchListeningExercises() async {
    try {
      final data = await apiService.getListeningExercises();
      setState(() {
        exercises = List<Map<String, dynamic>>.from(data);
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Listening Exercises'),
        // Trong ListeningExercisesPage.dart
        actions: [
          IconButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddListeningExercisePage(),
                ),
              );
              fetchListeningExercises(); // Refresh data sau khi quay về
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final exercise = exercises[index];
          return ListTile(
            title: Text(exercise['title'] ?? 'No Title'),
            subtitle: Text('Level: ${exercise['level'] ?? 'Unknown'}'),
            onTap: () {
              // Chuyển đến trang chi tiết bài tập
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ListeningExerciseDetailPage(
                    exercise: exercise,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
