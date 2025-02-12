import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class TransactionTrends extends StatelessWidget {
  final List<FlSpot> lineChartData;
  final NumberFormat currencyFormat;

  const TransactionTrends({
    super.key,
    required this.lineChartData,
    required this.currencyFormat,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Color.fromARGB(
            51, 
            (Colors.green.r * 255).toInt(), 
            (Colors.green.g * 255).toInt(), 
            (Colors.green.b * 255).toInt(),
          ),
        ),

      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Xu hướng giao dịch',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: lineChartData.isEmpty
                  ? const Center(child: Text('Không có dữ liệu'))
                  : LineChart(
                      LineChartData(
                        lineBarsData: [
                          LineChartBarData(
                            spots: lineChartData,
                            isCurved: true,
                            gradient: const LinearGradient(
                              colors: [Colors.green, Colors.greenAccent],
                            ),
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    Color.fromARGB(
                                      51, 
                                      (Colors.green.r * 255).toInt(), 
                                      (Colors.green.g * 255).toInt(), 
                                      (Colors.green.b * 255).toInt()
                                    ),  
                                    Color.fromARGB(
                                      0, 
                                      (Colors.greenAccent.r * 255).toInt(), 
                                      (Colors.greenAccent.g * 255).toInt(), 
                                      (Colors.greenAccent.b * 255).toInt()
                                    ),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                            ),
                          ),
                        ],
                        gridData: FlGridData(
                          horizontalInterval: 1000000,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Color.fromARGB(
                                51, 
                                (Colors.grey.r * 255).toInt(), 
                                (Colors.grey.g * 255).toInt(), 
                                (Colors.grey.b * 255).toInt()
                              ),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 60,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  currencyFormat
                                      .format(value)
                                      .replaceAll(',000', 'K'),
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          bottomTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          topTitles: const AxisTitles(),
                        ),
                        borderData: FlBorderData(show: false),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
