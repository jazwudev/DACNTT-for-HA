import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Exercises/Listening/AddListeningExercisePage.dart';
import 'package:file_picker/file_picker.dart'; // Đảm bảo đã import thư viện này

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
      final data = await apiService.getListeningExercises(null);
      setState(() {
        exercises = data;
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
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddListeningExercisePage(),
                ),
              );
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
                    // Handle navigation to detailed exercise view
                  },
                );
              },
            ),
    );
  }
}
