import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class PieChartWidget extends StatelessWidget {
  final Map<String, int> statusCounts;

  const PieChartWidget({
    Key? key,
    required this.statusCounts,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Tỷ lệ trạng thái bài học',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 150,
              child: PieChart(
                PieChartData(
                  sections: statusCounts.entries.map((entry) {
                    return PieChartSectionData(
                      value: entry.value.toDouble(),
                      color: entry.key == 'Đã kiểm tra'
                          ? Colors.green
                          : entry.key == 'Lỗi chính tả'
                              ? Colors.red
                              : Colors.orange,
                      title: '${entry.value}',
                      radius: 40,
                      titleStyle: const TextStyle(fontSize: 12),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
