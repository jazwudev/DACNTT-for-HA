import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/Lesson/Chart/bar_chart_lesson.dart';
import 'package:my_project/Admin/tab_admin/Lesson/Chart/line_chart_lesson.dart';
import 'package:my_project/Admin/tab_admin/Lesson/manage_content_dialog.dart';
import 'package:my_project/Admin/tab_admin/Lesson/Chart/pie_chart_lesson.dart';
import 'package:my_project/Admin/tab_admin/Lesson/view_lesson_details_dialog.dart';
import 'package:my_project/Admin/tab_admin/Lesson/add_lesson_dialog.dart';
import 'package:my_project/Admin/tab_admin/Lesson/edit_lesson_dialog.dart';

class LessonTab extends StatefulWidget {
  const LessonTab({super.key});

  @override
  State<LessonTab> createState() => _LessonTabState();
}

class _LessonTabState extends State<LessonTab> {
  final List<String> skills = [
    'Vocabulary',
    'Reading',
    'Listening',
    'Speaking',
    'Writing',
    'Grammar',
    'Kiểm tra',
  ];

  final List<Map<String, dynamic>> lessons = [
    {
      'title': 'Bài 1: Từ vựng cơ bản',
      'skill': 'Vocabulary',
      'status': 'Đã kiểm tra',
      'content': {
        'video': 'https://example.com/video1',
        'exercises': ['Bài tập 1', 'Bài tập 2'],
        'images': ['https://example.com/image1.jpg'],
        'errors': [],
      },
    },
    {
      'title': 'Bài 2: Đọc hiểu cơ bản',
      'skill': 'Reading',
      'status': 'Lỗi chính tả',
      'content': {
        'video': 'https://example.com/video2',
        'exercises': ['Bài tập 3'],
        'images': ['https://example.com/image2.jpg'],
        'errors': ['Lỗi chính tả trong bài tập 3'],
      },
    },
    {
      'title': 'Bài 3: Nghe cơ bản',
      'skill': 'Listening',
      'status': 'Chưa kiểm tra',
      'content': {
        'video': 'https://example.com/video3',
        'exercises': ['Bài tập 4'],
        'images': ['https://example.com/image3.jpg'],
        'errors': [],
      },
    },
    {
      'title': 'Bài 4: Phát âm cơ bản',
      'skill': 'Speaking',
      'status': 'Đã kiểm tra',
      'content': {
        'video': 'https://example.com/video4',
        'exercises': ['Bài tập 5'],
        'images': ['https://example.com/image4.jpg'],
        'errors': [],
      },
    },
    {
      'title': 'Bài 5: Viết câu đơn giản',
      'skill': 'Writing',
      'status': 'Chưa kiểm tra',
      'content': {
        'video': 'https://example.com/video5',
        'exercises': ['Bài tập 6'],
        'images': ['https://example.com/image5.jpg'],
        'errors': [],
      },
    },
    {
      'title': 'Bài 6: Ngữ pháp cơ bản',
      'skill': 'Grammar',
      'status': 'Đã kiểm tra',
      'content': {
        'video': 'https://example.com/video6',
        'exercises': ['Bài tập 7'],
        'images': ['https://example.com/image6.jpg'],
        'errors': [],
      },
    },
  ];

  String _selectedSkill = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildHeader(),
              _buildCharts(),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    dataRowColor: MaterialStateProperty.all(Colors.white),
                    columns: const [
                      DataColumn(
                          label: Text('Tiêu đề bài học',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ))),
                      DataColumn(
                          label: Text('Kỹ năng',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ))),
                      DataColumn(
                          label: Text('Trạng thái',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ))),
                      DataColumn(
                          label: Text('Hành động',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ))),
                    ],
                    rows: lessons
                        .where((lesson) =>
                            _selectedSkill == 'All' ||
                            lesson['skill'] == _selectedSkill)
                        .map(
                          (lesson) => DataRow(
                            cells: [
                              DataCell(Text(lesson['title'],
                                  style: const TextStyle(fontSize: 10))),
                              DataCell(Text(lesson['skill'],
                                  style: const TextStyle(fontSize: 10))),
                              DataCell(
                                Text(
                                  lesson['status'],
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: lesson['status'] == 'Đã kiểm tra'
                                        ? Colors.green
                                        : lesson['status'] == 'Lỗi chính tả'
                                            ? Colors.red
                                            : Colors.orange,
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 14),
                                      onPressed: () {
                                        _editLesson(lessons.indexOf(lesson));
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 14),
                                      onPressed: () {
                                        _deleteLesson(lessons.indexOf(lesson));
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.visibility,
                                          size: 14),
                                      onPressed: () {
                                        _viewLessonDetails(
                                            lessons.indexOf(lesson));
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.assignment,
                                          size: 14),
                                      onPressed: () {
                                        _manageContent(lessons.indexOf(lesson));
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addLesson,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCharts() {
    final Map<String, int> skillCounts = {};
    for (var lesson in lessons) {
      skillCounts[lesson['skill']] = (skillCounts[lesson['skill']] ?? 0) + 1;
    }

    final Map<String, int> statusCounts = {};
    for (var lesson in lessons) {
      statusCounts[lesson['status']] =
          (statusCounts[lesson['status']] ?? 0) + 1;
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        const Text(
          'Thống kê bài học',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: BarChartWidget(
                skillCounts: skillCounts,
                skills: skills,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PieChartWidget(
                statusCounts: statusCounts,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _addLesson() {
    showDialog(
      context: context,
      builder: (context) {
        return AddLessonDialog(
          skills: skills,
          onAddLesson: (newLesson) {
            setState(() {
              lessons.add(newLesson);
            });
          },
        );
      },
    );
  }

  void _editLesson(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return EditLessonDialog(
          lesson: lessons[index],
          skills: skills,
          onSave: (updatedLesson) {
            setState(() {
              lessons[index] = updatedLesson;
            });
          },
        );
      },
    );
  }

  void _deleteLesson(int index) {
    setState(() {
      lessons.removeAt(index);
    });
  }

  void _viewLessonDetails(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return ViewLessonDetailsDialog(
          lesson: lessons[index],
        );
      },
    );
  }

  void _manageContent(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return ManageContentDialog(
          lesson: lessons[index],
          onSave: (updatedContent) {
            setState(() {
              lessons[index]['content'] = updatedContent;
            });
          },
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Text(
                'Pages',
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
              SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 14, color: Colors.grey),
              SizedBox(width: 4),
              Text(
                'Lessons',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Row(
            children: [
              SizedBox(
                height: 40,
                width: 200,
                child: TextField(
                  cursorColor: const Color(0xFF1c49ff),
                  decoration: InputDecoration(
                    labelText: 'Searching...',
                    labelStyle:
                        const TextStyle(color: Colors.grey, fontSize: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Colors.grey.shade500,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 12,
                    ),
                    isDense: true,
                    hintStyle:
                        const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _selectedSkill,
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedSkill = newValue!;
                    });
                  },
                  items: <String>[
                    'All',
                    'Vocabulary',
                    'Reading',
                    'Listening',
                    'Speaking',
                    'Writing',
                    'Grammar',
                    'Kiểm tra'
                  ].map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }).toList(),
                  underline: const SizedBox(),
                  icon: const Icon(Icons.arrow_drop_down, size: 16),
                  isDense: true,
                  dropdownColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
