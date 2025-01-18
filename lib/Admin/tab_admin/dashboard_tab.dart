import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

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
          _buildHeader(),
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

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xfff5f5f5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Text(
                'Pages',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 16, color: Colors.grey),
              SizedBox(width: 4),
              Text(
                'Dashboard',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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
                    labelText: 'Type here...',
                    labelStyle:
                        const TextStyle(color: Color(0xff828282), fontSize: 10),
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
                        const TextStyle(fontSize: 10, color: Color(0xff828282)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  foregroundColor: Colors.red,
                  side: BorderSide(color: Colors.red.shade400),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: const Text(
                  'Online Builder',
                  style: TextStyle(fontSize: 10),
                ),
              ),
              const SizedBox(width: 12),
              Row(
                children: [
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.settings, size: 16),
                    color: Colors.grey,
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none, size: 16),
                    color: Colors.grey,
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.person_outline, size: 16),
                    color: Colors.grey,
                  ),
                ],
              ),
            ],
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
