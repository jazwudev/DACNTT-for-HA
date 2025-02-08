import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:my_project/Api/PaymentService.dart';

class DashboardController extends ChangeNotifier {
  final PaymentService _paymentService;
  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
  
  DashboardController({PaymentService? paymentService}) 
    : _paymentService = paymentService ?? PaymentService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _selectedTimeRange = 'Tuần này';
  String get selectedTimeRange => _selectedTimeRange;

  double _totalRevenue = 0.0;
  double get totalRevenue => _totalRevenue;

  double _todayRevenue = 0.0;
  double get todayRevenue => _todayRevenue;

  double _monthlyRevenue = 0.0;
  double get monthlyRevenue => _monthlyRevenue;

  int _totalTransactions = 0;
  int get totalTransactions => _totalTransactions;

  List<BarChartGroupData> _barChartData = [];
  List<BarChartGroupData> get barChartData => _barChartData;

  List<FlSpot> _lineChartData = [];
  List<FlSpot> get lineChartData => _lineChartData;

  Future<void> init() async {
    await fetchDashboardData();
  }

  void updateTimeRange(String newRange) {
    _selectedTimeRange = newRange;
    notifyListeners();
    fetchDashboardData();
  }

  DateTime _getStartDate() {
    final now = DateTime.now();
    switch (_selectedTimeRange) {
      case 'Tuần này':
        return now.subtract(Duration(days: now.weekday - 1));
      case 'Tháng này':
        return DateTime(now.year, now.month, 1);
      case '6 tháng':
        return DateTime(now.year, now.month - 6, 1);
      default:
        return now.subtract(const Duration(days: 7));
    }
  }

  Future<void> fetchDashboardData() async {
    try {
      _isLoading = true;
      notifyListeners();

      final transactions = await _paymentService.getCompletedTransactions();
      _processTransactionData(transactions);
    } catch (e) {
      debugPrint('Error fetching dashboard data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _processTransactionData(List<Map<String, dynamic>> transactions) {
    final startDate = _getStartDate();
    double sumRevenue = 0;
    double todayRev = 0;
    double monthRev = 0;
    Map<DateTime, double> dailyRevenue = {};
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final thisMonth = DateTime(now.year, now.month);

    // Filter transactions based on selected time range
    final filteredTransactions = transactions.where((tx) {
      final timestamp = tx['completedAt'] ?? tx['createdAt'] ?? 0;
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return date.isAfter(startDate);
    }).toList();

    for (var tx in filteredTransactions) {
      final timestamp = tx['completedAt'] ?? tx['createdAt'] ?? 0;
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final day = DateTime(date.year, date.month, date.day);
      final amount = (tx['amount'] as num).toDouble();

      sumRevenue += amount;
      dailyRevenue[day] = (dailyRevenue[day] ?? 0) + amount;

      if (day == today) todayRev += amount;
      if (date.isAfter(thisMonth)) monthRev += amount;
    }

    _updateChartData(dailyRevenue);
    
    _totalRevenue = sumRevenue;
    _todayRevenue = todayRev;
    _monthlyRevenue = monthRev;
    _totalTransactions = filteredTransactions.length;
    
    notifyListeners();
  }

  void _updateChartData(Map<DateTime, double> dailyRevenue) {
    final sortedDays = dailyRevenue.keys.toList()..sort();
    final barData = <BarChartGroupData>[];
    final lineData = <FlSpot>[];

    for (int i = 0; i < sortedDays.length; i++) {
      final day = sortedDays[i];
      final revenue = dailyRevenue[day]!;
      
      barData.add(BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: revenue,
            gradient: const LinearGradient(
              colors: [Colors.blue, Colors.blueAccent],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 20,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ));
      
      lineData.add(FlSpot(i.toDouble(), revenue));
    }

    _barChartData = barData;
    _lineChartData = lineData;
  }
}