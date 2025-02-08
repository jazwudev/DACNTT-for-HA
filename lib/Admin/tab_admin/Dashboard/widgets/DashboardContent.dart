import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/DashboardController.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/StatCardsGrid.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/revenue_chart.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/time_range_selector.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/transaction_trends.dart';
import 'package:provider/provider.dart';

class DashboardContent extends StatelessWidget {
  final bool isLoading;

  const DashboardContent({
    super.key,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TimeRangeSelector(
            selectedTimeRange: controller.selectedTimeRange,
            onSelectionChanged: controller.updateTimeRange,
          ),
          const SizedBox(height: 16),
          StatCardsGrid(controller: controller),
          const SizedBox(height: 24),
          RevenueChart(
            barChartData: controller.barChartData,
            currencyFormat: controller.currencyFormat,
            bottomTitles: _getBottomTitles(controller.selectedTimeRange),
            selectedPeriod: controller.selectedTimeRange,
          ),
          const SizedBox(height: 24),
          TransactionTrends(
            lineChartData: controller.lineChartData,
            currencyFormat: controller.currencyFormat,
          ),
        ],
      ),
    );
  }

  List<String> _getBottomTitles(String timeRange) {
    switch (timeRange) {
      case 'Tuần này':
        return ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
      case 'Tháng này':
        return List.generate(31, (i) => '${i + 1}');
      case '6 tháng':
        return ['T1', 'T2', 'T3', 'T4', 'T5', 'T6'];
      default:
        return [];
    }
  }
}