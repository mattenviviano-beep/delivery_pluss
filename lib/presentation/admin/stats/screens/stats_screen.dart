import 'package:delivery_plus/presentation/admin/stats/screens/driver_screen.dart';
import 'package:delivery_plus/widgets/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/colors.dart';
import '../components/filter_component.dart';
import '../components/order_stats_component.dart';
import '../components/sales_profit_stats_component.dart';
import '../controller/stats_controller.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Directionality(textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // 🔹 بطاقة اختيار التاريخ
            const FilterComponent(),

            // 🔹 المكونات الأخرى
            SalesProfitStatsComponent(),
            OrderStatsComponent(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ButtonWidget(
                text: 'احصائيات السائقين',
                onTap: () {
                  Get.to(const DriverScreen());
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}



