import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/DashboardController.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/stat_card.dart';

class StatCardsGrid extends StatelessWidget {
  final DashboardController controller;

  const StatCardsGrid({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 2,
        crossAxisSpacing: 4,
        childAspectRatio: 2.5,
        children: [
          StatCard(
            title: 'Doanh thu hôm nay',
            value: controller.currencyFormat.format(controller.todayRevenue),
            icon: Icons.today,
            color: Colors.blue,
          ),
          StatCard(
            title: 'Doanh thu tháng này',
            value: controller.currencyFormat.format(controller.monthlyRevenue),
            icon: Icons.calendar_month,
            color: Colors.green,
          ),
          StatCard(
            title: 'Tổng doanh thu',
            value: controller.currencyFormat.format(controller.totalRevenue),
            icon: Icons.account_balance_wallet,
            color: Colors.orange,
          ),
          StatCard(
            title: 'Tổng giao dịch',
            value: controller.totalTransactions.toString(),
            icon: Icons.receipt_long,
            color: Colors.purple,
          ),
        ],
      ),
    );
  }
}
