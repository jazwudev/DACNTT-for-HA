import 'package:flutter/material.dart';

class CourseDetailsCard extends StatelessWidget {
  final Map<String, dynamic> courseData;

  const CourseDetailsCard({super.key, required this.courseData});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.trending_up, 'Cấp độ',
                courseData['level'] ?? 'Không có cấp độ'),
            const Divider(),
            _buildDetailRow(Icons.timer, 'Thời lượng',
                courseData['duration'] ?? 'Không xác định'),
            const Divider(),
            _buildDetailRow(Icons.monetization_on, 'Giá',
                courseData['price'] ?? 'Miễn phí'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.deepPurple[400], size: 24),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const Spacer(),
        Text(value, style: TextStyle(color: Colors.grey[700])),
      ],
    );
  }
}
