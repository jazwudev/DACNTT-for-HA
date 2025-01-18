import 'package:flutter/material.dart';

class CourseTable extends StatelessWidget {
  final List<Map<String, dynamic>> courses;
  final String selectedCategory;
  final Function(int) onEdit;
  final Function(int) onDelete;
  final Function(int) onToggleStatus;
  final Function(int) onViewDetails;

  const CourseTable({
    super.key,
    required this.courses,
    required this.selectedCategory,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
            dataRowColor: WidgetStateProperty.all(Colors.white),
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
            rows: courses.map(
                  (course) => DataRow(
                    cells: [
                      DataCell(Text(course['title'] ?? 'Không có tiêu đề',
                          style: const TextStyle(fontSize: 10))),
                      DataCell(Text(course['language'] ?? 'Không có ngôn ngữ',
                          style: const TextStyle(fontSize: 10))),
                      DataCell(Text(course['level'] ?? 'Không có cấp độ',
                          style: const TextStyle(fontSize: 10))),
                      DataCell(
                        Text(
                          course['status'] ?? 'Không có trạng thái',
                          style: TextStyle(
                            fontSize: 10,
                            color: course['status'] == 'Đang hoạt động'
                                ? Colors.green
                                : course['status'] == 'Sắp ra mắt'
                                    ? Colors.orange
                                    : Colors.red,
                          ),
                        ),
                      ),
                      DataCell(Text(course['instructor'] ?? 'Không có giảng viên',
                          style: const TextStyle(fontSize: 10))),
                      DataCell(Text(
                          course['enrolledStudents']?.toString() ?? '0',
                          style: const TextStyle(fontSize: 10))),
                      DataCell(Text(course['category'] ?? 'Không có danh mục',
                          style: const TextStyle(fontSize: 10))),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 14),
                              onPressed: () {
                                onEdit(courses.indexOf(course));
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, size: 14),
                              onPressed: () {
                                onDelete(courses.indexOf(course));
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
                                onToggleStatus(courses.indexOf(course));
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.visibility, size: 14),
                              onPressed: () {
                                onViewDetails(courses.indexOf(course));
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
    );
  }
}