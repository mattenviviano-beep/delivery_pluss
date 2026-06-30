import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/colors.dart';
import '../controller/stats_controller.dart';

class FilterComponent extends StatefulWidget {
  const FilterComponent({super.key});

  @override
  State<FilterComponent> createState() => _FilterComponentState();
}

class _FilterComponentState extends State<FilterComponent> {
  final statsController = Get.put(StatsController()); // 🔹 نفترض عندك StatsController فيه الدوال

  DateTime? startDate;
  DateTime? endDate;

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return "اختر التاريخ";
    return DateFormat('yyyy/MM/dd').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickDate(isStart: true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(formatDate(startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickDate(isStart: false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(formatDate(endDate)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🔹 زر تطبيق الفلتر
                ElevatedButton.icon(
                  onPressed: () {
                    if (startDate != null && endDate != null) {
                      statsController.getOrderStats(from: startDate, to: endDate);
                      statsController.getSalesProfitStats(from: startDate, to: endDate);
                      Get.snackbar("تم", "تم طلب الفلتر من ${formatDate(startDate)} إلى ${formatDate(endDate)} ✅");
                    } else {
                      Get.snackbar("تنبيه", "الرجاء اختيار تاريخ البداية والنهاية");
                    }
                  },
                  icon: const Icon(Icons.filter_alt,color: AppColors.whiteColor),
                  label: const Text("تطبيق الفلتر",style: TextStyle(color: AppColors.whiteColor),),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
                const SizedBox(width: 12),
                // 🔹 زر إلغاء الفلتر
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      startDate = null;
                      endDate = null;
                    });
                    statsController.getOrderStats(); // بدون فلتر
                    statsController.getSalesProfitStats(); // بدون فلتر
                    Get.snackbar("تم", "تم إلغاء الفلتر ✅");
                  },
                  icon: const Icon(Icons.clear,color: AppColors.whiteColor),
                  label: const Text("إلغاء الفلتر",style: TextStyle(color: AppColors.whiteColor),),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}