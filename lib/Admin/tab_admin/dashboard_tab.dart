import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:my_project/Admin/tab_admin/User/widgets/header.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: Column(
        children: [
          const Header(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatCards(context),
                  const SizedBox(height: 12),
                  _buildChartsRow(context),
                  const SizedBox(height: 12),
                  _buildLearningProgressSection(),
                  const SizedBox(height: 12),
                  _buildActivitySection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCards(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildStatCard('Người dùng mới', '1,200', '+12%', Colors.green),
        _buildStatCard('Tổng người dùng', '15,000', '+5%', Colors.blue),
        _buildStatCard('Người dùng hoạt động', '8,500', '+8%', Colors.orange),
        _buildStatCard('Khóa học đang hoạt động', '320', '+3%', Colors.purple),
      ],
    );
  }

  Widget _buildStatCard(
      String title, String value, String change, Color changeColor) {
    return Expanded(
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
          side: const BorderSide(
            color: Color(0xffe5e5e5),
            width: 1.0,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                change,
                style: TextStyle(fontSize: 8, color: changeColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildChartCard('Doanh thu từ gói trả phí',
              'Tổng doanh thu: \$120,000', _buildBarChart()),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildChartCard('Tiến độ học tập',
              'Trung bình bài học hoàn thành: 45%', _buildLineChart()),
        ),
      ],
    );
  }

  Widget _buildChartCard(String title, String subtitle, Widget chart) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
        side: const BorderSide(
          color: Color(0xffe5e5e5),
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 8, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            SizedBox(height: 150, child: chart),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: false),
        barGroups: [
          for (int i = 0; i < 7; i++)
            BarChartGroupData(
                x: i, barRods: [BarChartRodData(toY: (i + 1) * 5000)])
        ],
      ),
    );
  }

  Widget _buildLineChart() {
    return LineChart(
      LineChartData(
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            spots: [
              for (int i = 0; i < 12; i++)
                FlSpot(i.toDouble(), (i % 5 + 1) * 10),
            ],
            color: Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildLearningProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tiến độ học tập',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
            side: const BorderSide(
              color: Color(0xffe5e5e5),
              width: 1.0,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                _buildProgressRow('Trung bình bài học hoàn thành', '45%'),
                _buildProgressRow('Tỉ lệ hoàn thành khóa học', '60%'),
                _buildProgressRow('Số bài kiểm tra đã thực hiện', '1,200'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hoạt động người dùng',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
            side: const BorderSide(
              color: Color(0xffe5e5e5),
              width: 1.0,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                _buildActivityRow('Số bài kiểm tra đã thực hiện', '1,200'),
                _buildActivityRow('Tỷ lệ hoàn thành thử thách', '75%'),
                _buildActivityRow('Số giao dịch thành công', '850'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
