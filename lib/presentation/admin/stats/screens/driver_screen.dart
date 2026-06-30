import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/driver_filter_component.dart';
import '../components/drivers_orders_summary_component.dart';
import '../controller/driver_controller.dart';


class DriverScreen extends StatelessWidget {
  const DriverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DriverController controller = Get.put(DriverController());

    return Scaffold(
      appBar: AppBar(title: const Text('إحصائيات السائقين')),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // 🔹 فلتر التواريخ
            DriverFilterComponent(controller: controller),
        
            // 🔹 عرض البيانات
            Expanded(
              child: Obx(() {
                if (controller.driversOrdersSummaryLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
        
                final stats = controller.listDriversOrdersSummaryModel;
                if (stats.isEmpty) {
                  return const Center(child: Text("لا توجد بيانات"));
                }
        
                // حساب أعلى قيم لاستخدامها في الرسم البياني
                double maxOrdersCount = 0;
                double maxTotalAmount = 0;
        
                for (var driver in stats) {
                  if ((driver.ordersCount ?? 0) > maxOrdersCount) {
                    maxOrdersCount = driver.ordersCount ?? 0;
                  }
                  if ((driver.totalOrderAmount ?? 0) > maxTotalAmount) {
                    maxTotalAmount = driver.totalOrderAmount ?? 0;
                  }
                }
        
                return ListView.builder(
                  controller: controller.scroll,
                  shrinkWrap: true,
                  itemCount: stats.length + 1,
                  itemBuilder: (BuildContext context, int index) {
                    if (index == stats.length) {
                      if (controller.isFinish) {
                        return const SizedBox();
                      } else {
                        return const Center(child: CircularProgressIndicator());
                      }
                    } else {
                      final driver = stats[index];
                      return DriversOrdersSummaryComponent(
                        driversOrdersSummaryModel: driver,
                        maxOrdersCount: maxOrdersCount,
                        maxTotalAmount: maxTotalAmount,
                      );
                    }
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}


