import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/DashboardContent.dart';
import 'package:my_project/Admin/tab_admin/Dashboard/widgets/DashboardController.dart';
import 'package:my_project/Admin/tab_admin/User/widgets/header.dart';
import 'package:provider/provider.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardController()..init(),
      child: const DashboardTabView(),
    );
  }
}

class DashboardTabView extends StatelessWidget {
  const DashboardTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: Header()),
              SliverToBoxAdapter(
                child: DashboardContent(
                  isLoading: controller.isLoading,
                ),
              ),
            ],
          ),
          if (controller.isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<DashboardController>().fetchDashboardData(),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}