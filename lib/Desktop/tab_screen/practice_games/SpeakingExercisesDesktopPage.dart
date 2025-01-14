import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/SpeakingExerciseDetailDesktopPage.dart';
import 'package:my_project/pages/Exercises/Speaking/AddSpeakingExercisePage.dart';

class SpeakingExercisesDesktopPage extends StatefulWidget {
  const SpeakingExercisesDesktopPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SpeakingExercisesDesktopPageState createState() => _SpeakingExercisesDesktopPageState();
}

class _SpeakingExercisesDesktopPageState extends State<SpeakingExercisesDesktopPage> {
  String selectedButton = 'Hot';
  Map<int, int> likes = {};

  Future<List<Map<String, dynamic>>> _fetchSpeakingExercises() async {
    return await ExerciseService().getSpeakingExercises();
  }

  Widget _buildCard(Map<String, dynamic> item, int index) {
    return Card(
      color: const Color(0XFFfdfdfd),
      elevation: 4.0,
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SpeakingExerciseDetailDesktopPage(exercise: item),
            ),
          );
        },
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            item["icon"],
            size: 25,
            color: Colors.orange,
          ),
        ),
        title: Text(
          item["title"],
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          item["subtitle"],
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                EvaIcons.heart,
                size: 20,
                color: likes[index] == 1 ? Colors.red : Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  likes[index] = (likes[index] ?? 0) == 1 ? 0 : 1;
                });
              },
            ),
            const SizedBox(width: 5),
            Text(
              '${likes[index] ?? 0}',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildButton('Hot', Icons.local_fire_department),
        const SizedBox(width: 16),
        _buildButton('Mới', Iconsax.clock5),
        const SizedBox(width: 16),
        _buildButton('Đứng đầu hôm nay', Iconsax.chart_15),
      ],
    );
  }

  Widget _buildButton(String label, IconData icon) {
    return ElevatedButton.icon(
      onPressed: () {
        setState(() {
          selectedButton = label;
        });
      },
      icon: Icon(
        icon,
        color: selectedButton == label
            ? const Color(0xFF010101)
            : const Color(0xFF898989),
      ),
      label: Text(
        label,
        style: TextStyle(
          color: selectedButton == label
              ? const Color(0xFF010101)
              : const Color(0xFF898989),
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: selectedButton == label
            ? const Color(0xFFFDFDFD)
            : const Color(0xFFE8E8E8),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speaking Exercises'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddSpeakingExercisePage(),
                ),
              ).then((_) {
                _fetchSpeakingExercises();
                setState(() {});
              });
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: _buildButtonRow(),
              ),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchSpeakingExercises(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No speaking exercises available.'));
                    } else {
                      final exercises = snapshot.data!;
                      return ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: exercises.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: _buildCard(exercises[index], index),
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}