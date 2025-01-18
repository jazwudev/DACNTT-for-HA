import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/User/widgets/add_course.dart';
import 'package:my_project/Admin/tab_admin/User/widgets/edit_course_dialog.dart';

class CoursesTab extends StatefulWidget {
  const CoursesTab({super.key});

  @override
  State<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<CoursesTab> {
  final List<Map<String, dynamic>> courses = [
    {
      'name': 'Tiếng Anh Giao Tiếp Cơ Bản',
      'language': 'Tiếng Anh',
      'level': 'Cơ bản',
      'status': 'Đang hoạt động',
      'instructor': 'Nguyễn Thị Hương',
      'enrolledStudents': 120,
      'category': 'Giao tiếp',
    },
    {
      'name': 'Tiếng Anh Thương Mại',
      'language': 'Tiếng Anh',
      'level': 'Trung cấp',
      'status': 'Đang hoạt động',
      'instructor': 'Trần Văn Nam',
      'enrolledStudents': 80,
      'category': 'Thương mại',
    },
    {
      'name': 'Luyện Thi IELTS',
      'language': 'Tiếng Anh',
      'level': 'Nâng cao',
      'status': 'Sắp ra mắt',
      'instructor': 'Lê Thị Mai',
      'enrolledStudents': 60,
      'category': 'Luyện thi',
    },
    {
      'name': 'Tiếng Anh Cho Trẻ Em',
      'language': 'Tiếng Anh',
      'level': 'Cơ bản',
      'status': 'Đang hoạt động',
      'instructor': 'Phạm Thị Lan',
      'enrolledStudents': 150,
      'category': 'Trẻ em',
    },
    {
      'name': 'Phát Âm Tiếng Anh Chuẩn',
      'language': 'Tiếng Anh',
      'level': 'Trung cấp',
      'status': 'Đã ẩn',
      'instructor': 'Đỗ Văn Hùng',
      'enrolledStudents': 90,
      'category': 'Phát âm',
    },
    {
      'name': 'Tiếng Anh Du Lịch',
      'language': 'Tiếng Anh',
      'level': 'Cơ bản',
      'status': 'Đang hoạt động',
      'instructor': 'Nguyễn Thị Thu',
      'enrolledStudents': 70,
      'category': 'Du lịch',
    },
  ];

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey.shade300,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DataTable(
                      dataRowColor: MaterialStateProperty.all(Colors.white),
                      columns: const [
                        DataColumn(
                            label: Text('Tên khóa học',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ))),
                        DataColumn(
                            label: Text('Ngôn ngữ',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ))),
                        DataColumn(
                            label: Text('Cấp độ',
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
                            label: Text('Giảng viên',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ))),
                        DataColumn(
                            label: Text('Số học viên',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ))),
                        DataColumn(
                            label: Text('Danh mục',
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
                      rows: courses
                          .where((course) =>
                              _selectedCategory == 'All' ||
                              course['category'] == _selectedCategory)
                          .map(
                            (course) => DataRow(
                              cells: [
                                DataCell(Text(course['name'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(Text(course['language'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(Text(course['level'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(
                                  Text(
                                    course['status'],
                                    style: TextStyle(
                                      fontSize: 10,
                                      color:
                                          course['status'] == 'Đang hoạt động'
                                              ? Colors.green
                                              : course['status'] == 'Sắp ra mắt'
                                                  ? Colors.orange
                                                  : Colors.red,
                                    ),
                                  ),
                                ),
                                DataCell(Text(course['instructor'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(Text(
                                    course['enrolledStudents'].toString(),
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(Text(course['category'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 14),
                                        onPressed: () {
                                          _editCourse(courses.indexOf(course));
                                        },
                                      ),
                                      IconButton(
                                        icon:
                                            const Icon(Icons.delete, size: 14),
                                        onPressed: () {
                                          _deleteCourse(
                                              courses.indexOf(course));
                                        },
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          course['status'] == 'Đang hoạt động'
                                              ? Icons.lock
                                              : Icons.lock_open,
                                          size: 14,
                                        ),
                                        onPressed: () {
                                          _toggleCourseStatus(
                                              courses.indexOf(course));
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.visibility,
                                            size: 14),
                                        onPressed: () {
                                          _viewCourseDetails(
                                              courses.indexOf(course));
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
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCourse,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _toggleCourseStatus(int index) {
    setState(() {
      courses[index]['status'] = courses[index]['status'] == 'Đang hoạt động'
          ? 'Đã ẩn'
          : courses[index]['status'] == 'Sắp ra mắt'
              ? 'Đang hoạt động'
              : 'Sắp ra mắt';
    });
  }

  void _addCourse() {
    showDialog(
      context: context,
      builder: (context) {
        return AddCourseDialog(
          onAddCourse: (course) {
            setState(() {
              courses.add(course);
            });
          },
        );
      },
    );
  }

   void _editCourse(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return EditCourseDialog(
          course: courses[index],
          onSave: (updatedCourse) {
            setState(() {
              courses[index] = updatedCourse;
            });
          },
        );
      },
    );
  }


  Widget _buildTextField(String label, Function(String) onChanged,
      {String? initialValue}) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller:
            TextEditingController(text: initialValue), 
        cursorColor: const Color(0xFF1c49ff),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          hintStyle: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 10),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value,
      ValueChanged<String?> onChanged) {
    return SizedBox(
      height: 40,
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          filled: true,
          fillColor: Colors.grey[200],
        ),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, style: const TextStyle(fontSize: 10)),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  void _deleteCourse(int index) {
    // Logic để xóa khóa học
    setState(() {
      courses.removeAt(index);
    });
  }

  void _viewCourseDetails(int index) {
    // Logic để xem chi tiết khóa học
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(courses[index]['name'],
              style: const TextStyle(fontSize: 10)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ngôn ngữ: ${courses[index]['language']}',
                  style: const TextStyle(fontSize: 10)),
              Text('Cấp độ: ${courses[index]['level']}',
                  style: const TextStyle(fontSize: 10)),
              Text('Trạng thái: ${courses[index]['status']}',
                  style: const TextStyle(fontSize: 10)),
              Text('Giảng viên: ${courses[index]['instructor']}',
                  style: const TextStyle(fontSize: 10)),
              Text('Số học viên: ${courses[index]['enrolledStudents']}',
                  style: const TextStyle(fontSize: 10)),
              Text('Danh mục: ${courses[index]['category']}',
                  style: const TextStyle(fontSize: 10)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Đóng', style: TextStyle(fontSize: 10)),
            ),
          ],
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
                'Courses',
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
                  value: _selectedCategory,
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCategory = newValue!;
                    });
                  },
                  items: <String>[
                    'All',
                    'Lập trình',
                    'Thiết kế',
                    'Khoa học dữ liệu'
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
