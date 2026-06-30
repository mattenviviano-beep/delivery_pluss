import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../model/drivers_orders_summary_model.dart';

class DriversOrdersSummaryComponent extends StatelessWidget {
  const DriversOrdersSummaryComponent({
    super.key,
    required this.driversOrdersSummaryModel,
    required this.maxOrdersCount,
    required this.maxTotalAmount,
  });

  final DriversOrdersSummaryModel driversOrdersSummaryModel;
  final double maxOrdersCount;
  final double maxTotalAmount;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with driver info
            _buildHeader(),
            const SizedBox(height: 16),

            // Stats grid
            _buildStatsGrid(),
            const SizedBox(height: 12),

            // Mini chart
            // _buildChartSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade600, Colors.blue.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              driversOrdersSummaryModel.name?.substring(0, 1) ?? 'D',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                driversOrdersSummaryModel.name ?? 'بدون اسم',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(Icons.phone, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    driversOrdersSummaryModel.phoneNumber ?? '-',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${driversOrdersSummaryModel.ordersCount?.toInt() ?? 0}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3.0,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      children: [
        _buildStatItem(
          Icons.shopping_basket,
          "إجمالي المنتجات",
          driversOrdersSummaryModel.totalProductsPrice,
          Colors.green,
        ),
        _buildStatItem(
          Icons.local_shipping,
          "رسوم التوصيل",
          driversOrdersSummaryModel.totalDeliveryFee,
          Colors.orange,
        ),
        _buildStatItem(
          Icons.attach_money,
          "المبلغ الكلي",
          driversOrdersSummaryModel.totalOrderAmount,
          Colors.purple,
        ),
        _buildPerformanceItem(),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String title, double? value, Color color) {
    final formattedValue = value?.toStringAsFixed(0) ?? '0';

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              // crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  formattedValue,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceItem() {
    final efficiency = _calculateEfficiency();

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.trending_up, size: 16, color: Colors.blue),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "الكفاءة",
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  "${efficiency.toStringAsFixed(1)}%",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _calculateEfficiency() {
    final orders = driversOrdersSummaryModel.ordersCount ?? 0;
    final totalAmount = driversOrdersSummaryModel.totalOrderAmount ?? 0;

    if (maxOrdersCount > 0 && maxTotalAmount > 0) {
      final ordersRatio = (orders / maxOrdersCount) * 50;
      final amountRatio = (totalAmount / maxTotalAmount) * 50;
      return ordersRatio + amountRatio;
    }
    return 0;
  }

  Widget _buildChartSection() {
    final orders = driversOrdersSummaryModel.ordersCount ?? 0;
    final totalAmount = driversOrdersSummaryModel.totalOrderAmount ?? 0;

    final ordersPercent = maxOrdersCount > 0 ? (orders / maxOrdersCount) * 100 : 0;
    final amountPercent = maxTotalAmount > 0 ? (totalAmount / maxTotalAmount) * 100 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "مقارنة الأداء",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 60,
          child: BarChart(
            BarChartData(
              barTouchData: BarTouchData(enabled: false),
              alignment: BarChartAlignment.spaceAround,
              maxY: 100,
              groupsSpace: 12,
              barGroups: [
                BarChartGroupData(
                  x: 0,
                  barRods: [
                    BarChartRodData(
                      toY: ordersPercent.toDouble(),
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade600, Colors.blue.shade400],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                      width: 20,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
                BarChartGroupData(
                  x: 1,
                  barRods: [
                    BarChartRodData(
                      toY: amountPercent.toDouble(),
                      gradient: LinearGradient(
                        colors: [Colors.purple.shade600, Colors.purple.shade400],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                      width: 20,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ],
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) {
                        return const Padding(
                          padding: EdgeInsets.only(top: 4.0),
                          child: Text(
                            "الطلبات",
                            style: TextStyle(fontSize: 10),
                          ),
                        );
                      } else if (value == 1) {
                        return const Padding(
                          padding: EdgeInsets.only(top: 4.0),
                          child: Text(
                            "المبلغ",
                            style: TextStyle(fontSize: 10),
                          ),
                        );
                      }
                      return const Text("");
                    },
                  ),
                ),
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
      ],
    );
  }
}