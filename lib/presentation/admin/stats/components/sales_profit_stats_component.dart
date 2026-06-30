import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/stats_controller.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controller/stats_controller.dart';

class SalesProfitStatsComponent extends StatelessWidget {
  const SalesProfitStatsComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final StatsController controller = Get.put(StatsController());

    return Obx(() {
      if (controller.salesProfitStatsLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final stats = controller.salesProfitStatsModel;
      if (stats == null) {
        return const Center(child: Text("لا توجد بيانات"));
      }

      // Prepare data for charts
      final List<BarChartGroupData> barChartData = _prepareBarChartData(stats);
      final List<PieChartSectionData> pieChartData = _preparePieChartData(stats);

      return SingleChildScrollView(
        child: Column(
          children: [


            // Pie Chart Card
            Card(
              margin: const EdgeInsets.all(16),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "توزيع الإيرادات",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: PieChart(
                        PieChartData(
                          pieTouchData: PieTouchData(
                            touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                          ),
                          sections: pieChartData,
                          centerSpaceRadius: 60,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPieChartLegend(pieChartData),
                  ],
                ),
              ),
            ),

            // Data Table Card
            Card(
              margin: const EdgeInsets.all(16),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "تفاصيل الإحصائيات",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      children: [
                        buildStatRow("إجمالي المبيعات (بالربح والتوصيل)", stats.totalSalesWithProfitAndDelivery),
                        buildStatRow("إجمالي المبيعات (بدون ربح والتوصيل)", stats.totalSalesWithoutProfitAndDelivery),
                        buildStatRow("إجمالي الربح من المنتجات فقط", stats.totalProfitFromProductsOnly),
                        buildStatRow("إجمالي رسوم التوصيل", stats.totalDeliveryFeesCollected),
                        buildStatRow("صافي الربح الكلي", stats.netTotalProfit),
                        buildStatRow("عدد الطلبات المكتملة", stats.completedOrdersCount),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  List<BarChartGroupData> _prepareBarChartData(stats) {
    return [
      BarChartGroupData(
        x: 0,
        barRods: [
          BarChartRodData(
            toY: (stats.totalSalesWithProfitAndDelivery ?? 0).toDouble(),
            color: Colors.blue,
            width: 20,
          ),
        ],
      ),
      BarChartGroupData(
        x: 1,
        barRods: [
          BarChartRodData(
            toY: (stats.totalSalesWithoutProfitAndDelivery ?? 0).toDouble(),
            color: Colors.green,
            width: 20,
          ),
        ],
      ),
      BarChartGroupData(
        x: 2,
        barRods: [
          BarChartRodData(
            toY: (stats.totalProfitFromProductsOnly ?? 0).toDouble(),
            color: Colors.orange,
            width: 20,
          ),
        ],
      ),
      BarChartGroupData(
        x: 3,
        barRods: [
          BarChartRodData(
            toY: (stats.totalDeliveryFeesCollected ?? 0).toDouble(),
            color: Colors.purple,
            width: 20,
          ),
        ],
      ),
      BarChartGroupData(
        x: 4,
        barRods: [
          BarChartRodData(
            toY: (stats.netTotalProfit ?? 0).toDouble(),
            color: Colors.red,
            width: 20,
          ),
        ],
      ),
    ];
  }

  List<PieChartSectionData> _preparePieChartData(stats) {
    final total = (stats.totalSalesWithProfitAndDelivery ?? 0).toDouble();
    if (total == 0) {
      return [
        PieChartSectionData(
          value: 100,
          color: Colors.grey,
          title: 'لا توجد بيانات',
          radius: 80,
        )
      ];
    }

    final baseSales = (stats.totalSalesWithoutProfitAndDelivery ?? 0).toDouble();
    final productProfit = (stats.totalProfitFromProductsOnly ?? 0).toDouble();
    final deliveryFees = (stats.totalDeliveryFeesCollected ?? 0).toDouble();

    return [
      PieChartSectionData(
        value: baseSales,
        color: Colors.blue,
        title: '${((baseSales / total) * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: productProfit,
        color: Colors.green,
        title: '${((productProfit / total) * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: deliveryFees,
        color: Colors.orange,
        title: '${((deliveryFees / total) * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];
  }

  double _getMaxYValue(stats) {
    final values = [
      stats.totalSalesWithProfitAndDelivery ?? 0,
      stats.totalSalesWithoutProfitAndDelivery ?? 0,
      stats.totalProfitFromProductsOnly ?? 0,
      stats.totalDeliveryFeesCollected ?? 0,
      stats.netTotalProfit ?? 0,
    ];

    // Add 20% padding to the max value
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    return maxValue * 1.2;
  }

  String _getBarTitle(int index) {
    switch (index) {
      case 0:
        return "المبيعات\n(بالربح والتوصيل)";
      case 1:
        return "المبيعات\n(بدون ربح والتوصيل)";
      case 2:
        return "الربح من\nالمنتجات";
      case 3:
        return "رسوم\nالتوصيل";
      case 4:
        return "صافي\nالربح";
      default:
        return "";
    }
  }

  Widget _buildPieChartLegend(List<PieChartSectionData> sections) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem("المبيعات الأساسية", Colors.blue),
        _buildLegendItem("ربح المنتجات", Colors.green),
        _buildLegendItem("رسوم التوصيل", Colors.orange),
      ],
    );
  }

  Widget _buildLegendItem(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget buildStatRow(String title, double? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
          Text(value?.toString() ?? "-", style: const TextStyle(color: Colors.blue)),
        ],
      ),
    );
  }
}