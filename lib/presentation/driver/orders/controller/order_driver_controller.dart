import 'dart:convert';

import 'package:delivery_plus/core/api_connect.dart';
import 'package:get/get.dart';
import '../model/order_driver_model.dart';

class OrderDriverController extends GetxController {
  RxList<OrderDriverModel> orders = <OrderDriverModel>[].obs;
  RxBool isLoading = false.obs;


  int currentPage = 1;
  int lastPage = 1;

  @override
  void onInit() {
    super.onInit();
    getOrders(); // أول ما يفتح يجيب الصفحة الأولى
  }

  Future<void> getOrders({int page = 1}) async {
    try {
      isLoading.value = true;

      final res = await ApiConnect().getData("driver/orders?page=$page");


      // فحص حالة الرد أولاً
      if (res.statusCode == 404) {
        orders.clear();
        return;
      }

      final data = jsonDecode(res.body);

      // فحص إذا كانت الرسالة تشير إلى عدم وجود طلبات
      if (data['message'] != null &&
          (data['message'].contains('لا توجد طلبات') ||
              data['message'].contains('لا يوجد'))) {
        orders.clear();
        return;
      }

      if (data != null && data['orders'] != null) {
        final ordersData = data['orders'];

        currentPage = ordersData['current_page'];
        lastPage = ordersData['last_page'];

        // تنظيف القائمة فقط في الصفحة الأولى
        if (page == 1) {
          orders.clear();
        }

        // إضافة البيانات الجديدة
        List<dynamic> listData = ordersData['data'];
        orders.addAll(
            listData.map((e) => OrderDriverModel.fromJson(e)).toList());
      }
    } catch (e) {
      // في حالة الخطأ، يمكنك تنظيف القائمة أو عرض رسالة
      if (page == 1) {
        orders.clear();
      }
    } finally {
      isLoading.value = false;
    }
  }  RxBool isLoadingPatch = false.obs;

  Future<void> patchOrders(int id,String status) async {
    try {
      isLoadingPatch.value = true;

      final res = await ApiConnect().patchDataN("driver/orders/$id/status",{
        "status": status/* 'required|in:pending,processing,completed,on_the_way,rejected' */
      }
      );

      if (res.statusCode == 200) {
        Get.back();
        getOrders();
        // نجاح العملية
        final body = jsonDecode(res.body);
      } else {
        // خطأ من السيرفر
      }
    } catch (e) {
      // خطأ داخلي (اتصال، JSON، إلخ)
    } finally {
      isLoadingPatch.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (currentPage < lastPage && !isLoading.value) {
      await getOrders(page: currentPage + 1);
    }
  }
}
