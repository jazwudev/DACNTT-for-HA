import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';
import 'package:my_project/pages/Courses/CourseDetailPage.dart';
import 'package:my_project/reusable_card.dart';
import 'package:iconsax/iconsax.dart';

class CourseTabPage extends StatefulWidget {
  const CourseTabPage({super.key});

  @override
  _CourseTabPageState createState() => _CourseTabPageState();
}

class _CourseTabPageState extends State<CourseTabPage> {
  late Future<List<dynamic>> lessons;
  late Future<dynamic> courses;
  final _formKey = GlobalKey<FormState>();
  String courseName = '';
  String courseDescription = '';
  String courseLevel = 'Beginner';
  String coursePrice = 'Free';
  String courseDuration = '30 days';
  List<String> selectedLessons = [];

  @override
  void initState() {
    super.initState();
    courses = ApiService().getCourses();
    lessons = ApiService().getAllLessons();
  }

  void _addNewCourse() async {
    if (_formKey.currentState!.validate()) {
      Map<String, dynamic> courseData = {
        'name': courseName,
        'description': courseDescription,
        'level': courseLevel,
        'price': coursePrice,
        'duration': courseDuration,
        'lessons': selectedLessons.map((lessonDocId) => {'lessonId': lessonDocId}).toList(),
      };

      try {
        var response = await ApiService().addCourse(courseData);
        setState(() {
          courses = ApiService().getCourses();
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Course added successfully!')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add course: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFf3f3f3),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Khoá học đã hoàn thành',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xff090909),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ReusableCard(
                        title: 'Trời se lạnh.',
                        subtitle: "It's chilly.",
                        iconData: Iconsax.profile_circle,
                        iconColor: Colors.orange,
                        iconBgColor: Colors.orange,
                        onTap: () {},
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.only(left: 16.0),
                  child: Text(
                    'Khoá học mới',
                    style: TextStyle(
                    fontSize: 18,
                    color: Color(0xff090909),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              FutureBuilder<dynamic>(
                future: courses,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data.isEmpty) {
                    return const Center(child: Text('No courses available.'));
                  } else {
                    var courseList = snapshot.data as List;
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: ListView.builder(
                        itemCount: courseList.length,
                        itemBuilder: (context, index) {
                          var course = courseList[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: ReusableCard(
                              title: course['name'],
                              subtitle: course['description'],
                              iconData: Iconsax.book,
                              iconColor: const Color(0xFF1c49ff),
                              iconBgColor: const Color(0xFF1c49ff),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CourseDetailPage(course: course),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text('Add New Course'),
                        content: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextFormField(
                                decoration: const InputDecoration(labelText: 'Course Name'),
                                onChanged: (value) => courseName = value,
                                validator: (value) => value!.isEmpty ? 'Please enter course name' : null,
                              ),
                              TextFormField(
                                decoration: const InputDecoration(labelText: 'Description'),
                                onChanged: (value) => courseDescription = value,
                                validator: (value) => value!.isEmpty ? 'Please enter description' : null,
                              ),
                              TextFormField(
                                decoration: const InputDecoration(labelText: 'Course Level'),
                                onChanged: (value) => courseLevel = value,
                                validator: (value) => value!.isEmpty ? 'Please enter course level' : null,
                              ),
                              TextFormField(
                                decoration: const InputDecoration(labelText: 'Course Price'),
                                onChanged: (value) => coursePrice = value,
                                validator: (value) => value!.isEmpty ? 'Please enter course price' : null,
                              ),
                              TextFormField(
                                decoration: const InputDecoration(labelText: 'Course Duration'),
                                onChanged: (value) => courseDuration = value,
                                validator: (value) => value!.isEmpty ? 'Please enter course duration' : null,
                              ),
                              const SizedBox(height: 10),
                              const Text('Select Lessons'),
                              FutureBuilder<List<dynamic>>(
                                future: lessons,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const CircularProgressIndicator();
                                  } else if (snapshot.hasError) {
                                    return Text('Error: ${snapshot.error}');
                                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                    return const Text('No lessons available.');
                                  } else {
                                    var lessonList = snapshot.data!;
                                    return Column(
                                      children: lessonList.map((lesson) {
                                        return CheckboxListTile(
                                          title: Text(lesson['title']),
                                          value: selectedLessons.contains(lesson['id']),
                                          onChanged: (bool? value) {
                                            setState(() {
                                              if (value == true) {
                                                selectedLessons.add(lesson['id']);
                                              } else {
                                                selectedLessons.remove(lesson['id']);
                                              }
                                            });
                                          },
                                        );
                                      }).toList(),
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _addNewCourse,
                                child: const Text('Add Course'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                child: const Text('Add New Course'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
