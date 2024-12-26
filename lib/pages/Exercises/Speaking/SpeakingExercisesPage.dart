// ignore: file_names
import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Exercises/Speaking/AddSpeakingExercisePage.dart';
import 'package:my_project/pages/Exercises/Speaking/SpeakingExerciseDetailPage.dart';

class SpeakingExercisesPage extends StatefulWidget {
  const SpeakingExercisesPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SpeakingExercisesPageState createState() => _SpeakingExercisesPageState();
}

class _SpeakingExercisesPageState extends State<SpeakingExercisesPage> {
  String selectedButton = 'Hot';
  Map<int, int> likes = {};

  final ApiService apiService = ApiService();

  Future<List<Map<String, dynamic>>> _fetchSpeakingExercises() async {
    return await apiService.getSpeakingExercises();
  }

  Widget _buildCard(Map<String, dynamic> item, int index) {
  return Padding(
    padding: const EdgeInsets.only(top: 10.0),
    child: Card(
      color: const Color(0XFFfdfdfd),
      elevation: 4.0,
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SpeakingExerciseDetailPage(exercise: item),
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
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          item["subtitle"],
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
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
    ),
  );
}


  Widget _buildButtonRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildButton('Hot', Icons.local_fire_department),
        _buildButton('Mới', Iconsax.clock5),
        _buildButton('Đứng đầu hôm nay', Iconsax.chart_15),
      ],
    );
  }

  Widget _buildButton(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: ElevatedButton.icon(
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _buildButtonRow(),
            ),
          ),
          FutureBuilder<List<Map<String, dynamic>>>(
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
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    return _buildCard(exercises[index], index);
                  },
                );
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddSpeakingExercisePage()),
                ).then((_) {
                  _fetchSpeakingExercises();
                  setState(() {});
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                textStyle: const TextStyle(fontSize: 16),
              ),
              child: const Text('Add Speaking Exercise'),
            ),

          ),
        ],
      ),
    );
  }
}
