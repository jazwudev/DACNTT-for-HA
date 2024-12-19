import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Lessons/LessonDetailPage.dart';

class PersonalizedProgramPage extends StatefulWidget {
  const PersonalizedProgramPage({super.key});

  @override
  State<PersonalizedProgramPage> createState() => _PersonalizedProgramPageState();
}

class _PersonalizedProgramPageState extends State<PersonalizedProgramPage> {
  final ApiService apiService = ApiService();
  bool isLoading = true;
  Map<String, dynamic>? programData;

  @override
  void initState() {
    super.initState();
    _fetchProgramData();
  }

  Future<void> _fetchProgramData() async {
    setState(() {
      isLoading = true;
    });
    try {
      final data = await apiService.getPersonalizedProgram('user123');
      setState(() {
        programData = data;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching program: $error')),
      );
    }
  }

Future<void> _createProgram() async {
  try {
    await apiService.createPersonalizedProgram(
      {
        'userId': 'user123',
        'level': 'beginner',
        'goals': 'Improve vocabulary, Practice listening',
      },
      userId: 'user123',
      level: 'beginner',
      goals: 'Improve vocabulary, Practice listening',
      schedule: [
        {'day': 'Monday', 'lesson': 'Lesson 1'},
        {'day': 'Wednesday', 'lesson': 'Lesson 2'},
      ],
    );
    _fetchProgramData(); 
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Program created successfully!')),
    );
  } catch (error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error creating program: $error')),
    );
  }
}


  Future<void> _updateProgress() async {
    try {
      await apiService.updateProgress(
        userId: 'user123',
        completedLessons: programData?['progress']['completedLessons'] + 1,
        totalLessons: programData?['progress']['totalLessons'],
      );
      _fetchProgramData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress updated successfully!')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating progress: $error')),
      );
    }
  }

  Future<void> _deleteProgram() async {
    try {
      await apiService.deletePersonalizedProgram('user123');
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Program deleted successfully!')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting program: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Program'),
        actions: [
          if (programData != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Program'),
                    content: const Text('Are you sure you want to delete this program?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _deleteProgram();
                        },
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : programData == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'You don\'t have a program yet!',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _createProgram,
                        child: const Text('Create New Program'),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Progress Section
                      Card(
                        child: ListTile(
                          title: const Text('Progress'),
                          subtitle: Text(
                              'Completed: ${programData?['progress']['completedLessons']} / ${programData?['progress']['totalLessons']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.refresh),
                            onPressed: _updateProgress,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // List of lessons
                      Expanded(
                        child: (programData?['lessons'] as List<dynamic>?)?.isNotEmpty ?? false
                            ? ListView.builder(
                                itemCount: (programData?['lessons'] as List).length,
                                itemBuilder: (context, index) {
                                  final lesson = programData?['lessons'][index];
                                  return Card(
                                    child: ListTile(
                                      title: Text('Lesson ${index + 1}: ${lesson['title']}'),
                                      subtitle: Text(
                                        'Status: ${lesson['completed'] ? "Completed" : "Pending"}',
                                      ),
                                      trailing: Icon(
                                        lesson['completed']
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked,
                                        color: lesson['completed'] ? Colors.green : Colors.grey,
                                      ),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => LessonDetailPage(lessonData: {},),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              )
                            : const Center(
                                child: Text('No lessons available'),
                              ),
                      )

                    ],
                  ),
                ),
    );
  }
}
