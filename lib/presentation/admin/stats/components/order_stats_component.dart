import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controller/stats_controller.dart';

class OrderStatsComponent extends StatelessWidget {
  const OrderStatsComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final StatsController controller = Get.put(StatsController());

    return Obx(() {
      if (controller.orderStatLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final stats = controller.orderStatsModel;
      if (stats == null) {
        return const Center(child: Text("لا توجد بيانات"));
      }

      // Prepare data for charts
      final List<PieChartSectionData> pieChartData = _preparePieChartData(stats);
      final List<BarChartGroupData> barChartData = _prepareBarChartData(stats);

      return SingleChildScrollView(
        child: Column(
          children: [
            // Pie Chart Card
            Card(
              margin: const EdgeInsets.all(16),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "توزيع حالة الطلبات",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "تفاصيل إحصائيات الطلبات",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      children: [
                        _buildStatRowWithColor("إجمالي الطلبات", stats.total, Colors.blue),
                        _buildStatRowWithColor("قيد الانتظار", stats.pending, Colors.orange),
                        _buildStatRowWithColor("قيد المعالجة", stats.processing, Colors.purple),
                        _buildStatRowWithColor("في الطريق", stats.onTheWay, Colors.teal),
                        _buildStatRowWithColor("مكتملة", stats.completed, Colors.green),
                        _buildStatRowWithColor("مرفوضة", stats.rejected, Colors.red),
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

  List<PieChartSectionData> _preparePieChartData(stats) {
    final total = (stats.total ?? 0).toDouble();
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

    final pending = (stats.pending ?? 0).toDouble();
    final processing = (stats.processing ?? 0).toDouble();
    final onTheWay = (stats.onTheWay ?? 0).toDouble();
    final completed = (stats.completed ?? 0).toDouble();
    final rejected = (stats.rejected ?? 0).toDouble();

    return [
      PieChartSectionData(
        value: pending,
        color: Colors.orange,
        title: '${((pending / total) * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: processing,
        color: Colors.purple,
        title: '${((processing / total) * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: onTheWay,
        color: Colors.teal,
        title: '${((onTheWay / total) * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: completed,
        color: Colors.green,
        title: '${((completed / total) * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: rejected,
        color: Colors.red,
        title: '${((rejected / total) * 100).toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];
  }

  List<BarChartGroupData> _prepareBarChartData(stats) {
    return [
      BarChartGroupData(
        x: 0,
        barRods: [
          BarChartRodData(
            toY: (stats.pending ?? 0).toDouble(),
            color: Colors.orange,
            width: 20,
          ),
        ],
      ),
      BarChartGroupData(
        x: 1,
        barRods: [
          BarChartRodData(
            toY: (stats.processing ?? 0).toDouble(),
            color: Colors.purple,
            width: 20,
          ),
        ],
      ),
      BarChartGroupData(
        x: 2,
        barRods: [
          BarChartRodData(
            toY: (stats.onTheWay ?? 0).toDouble(),
            color: Colors.teal,
            width: 20,
          ),
        ],
      ),
      BarChartGroupData(
        x: 3,
        barRods: [
          BarChartRodData(
            toY: (stats.completed ?? 0).toDouble(),
            color: Colors.green,
            width: 20,
          ),
        ],
      ),
      BarChartGroupData(
        x: 4,
        barRods: [
          BarChartRodData(
            toY: (stats.rejected ?? 0).toDouble(),
            color: Colors.red,
            width: 20,
          ),
        ],
      ),
    ];
  }



  Widget _buildPieChartLegend(List<PieChartSectionData> sections) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        _buildLegendItem("قيد الانتظار", Colors.orange),
        _buildLegendItem("قيد المعالجة", Colors.purple),
        _buildLegendItem("في الطريق", Colors.teal),
        _buildLegendItem("مكتملة", Colors.green),
        _buildLegendItem("مرفوضة", Colors.red),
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
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildStatRowWithColor(String title, double? value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Text(
            value?.toString() ?? "0",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}