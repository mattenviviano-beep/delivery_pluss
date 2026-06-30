import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/colors.dart';
import '../controller/driver_controller.dart';

/// 🔹 ويدجت الفلتر
class DriverFilterComponent extends StatefulWidget {
  final DriverController controller;
  const DriverFilterComponent({super.key, required this.controller});

  @override
  State<DriverFilterComponent> createState() => _DriverFilterComponentState();
}

class _DriverFilterComponentState extends State<DriverFilterComponent> {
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

  String formatDate(DateTime? date, {String placeholder = "اختر التاريخ"}) {
    if (date == null) return placeholder;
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
                      child: Text("من: ${formatDate(startDate)}"),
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
                      child: Text("إلى: ${formatDate(endDate)}"),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // زر تطبيق الفلتر
                ElevatedButton.icon(
                  onPressed: () {
                    if (startDate != null && endDate != null) {
                      widget.controller.applyFilter(startDate!, endDate!);
                      Get.snackbar("تم", "تطبيق الفلتر من ${formatDate(startDate)} إلى ${formatDate(endDate)} ✅");
                    } else {
                      Get.snackbar("تنبيه", "الرجاء اختيار تاريخ البداية والنهاية");
                    }
                  },
                  icon: const Icon(Icons.filter_alt,color: AppColors.whiteColor,),
                  label: const Text("تطبيق الفلتر",style: TextStyle(color: AppColors.whiteColor),),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
                const SizedBox(width: 12),
                // زر إلغاء الفلتر
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      startDate = null;
                      endDate = null;
                    });
                    widget.controller.clearFilter();
                    Get.snackbar("تم", "تم إلغاء الفلتر ✅");
                  },
                  icon: const Icon(Icons.clear,color: AppColors.whiteColor,),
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