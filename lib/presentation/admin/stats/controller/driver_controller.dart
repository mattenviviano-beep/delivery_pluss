import 'dart:convert';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/stats/model/drivers_orders_summary_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DriverController extends GetxController {
  final scroll = ScrollController();

  List<DriversOrdersSummaryModel> listDriversOrdersSummaryModel = [];
  RxBool driversOrdersSummaryLoading = false.obs;

  int currentPage = 1;
  int lastPage = 1;
  bool isFinish = false; // لتحديد هل انتهت الصفحات أم لا

  DateTime? fromDate;
  DateTime? toDate;
String? hasMode;
  @override
  void onInit() {
    super.onInit();

    // عند الوصول لنهاية القائمة نحمل الصفحة التالية
    scroll.addListener(() {
      if (scroll.position.pixels >= scroll.position.maxScrollExtent - 200 &&
          !driversOrdersSummaryLoading.value &&
          !isFinish) {
        getDriversOrdersSummary(page: currentPage + 1);
      }
    });
    scroll.addListener(() {

      if (scroll.position.maxScrollExtent == scroll.offset) {
        if(hasMode!=null){
          int page = currentPage;
            getDriversOrdersSummary(page: page);

        }
      }
    });
    // أول تحميل
    getDriversOrdersSummary(page: 1);
  }

  Future<void> getDriversOrdersSummary({
    int? page,
    DateTime? from,
    DateTime? to,
    bool reset = false,
  }) async {
    if (driversOrdersSummaryLoading.value) return;

    driversOrdersSummaryLoading.value = true;

    if (reset) {
      listDriversOrdersSummaryModel.clear();
      currentPage = 1;
      lastPage = 1;
      isFinish = false;
    }

    // بناء الباراميترات
    String params = '';
    List<String> query = [];

    if (from != null && to != null) {
      final fromStr = DateFormat('yyyy-MM-dd').format(from);
      final toStr = DateFormat('yyyy-MM-dd').format(to);
      query.add('from=$fromStr');
      query.add('to=$toStr');
    }

    if (page != null) {
      query.add('page=$page');
    }

    if (query.isNotEmpty) {
      params = '?${query.join('&')}';
    }

    try {
      final val = await ApiConnect().getData('admin/drivers-orders-summary$params');

      if (val.statusCode == 200) {
        final json = jsonDecode(val.body);

        final data = json['data'];
        final List<dynamic> list = data['data'];

        // تحديث بيانات الصفحة
        currentPage = data['current_page'];
        lastPage = data['last_page'];
        hasMode = jsonDecode(val.body)['data']['next_page_url'];

        // إضافة البيانات الجديدة
        listDriversOrdersSummaryModel.addAll(
          list.map((e) => DriversOrdersSummaryModel.fromJson(e)).toList(),
        );

        // التحقق من انتهاء الصفحات
        if (currentPage >= lastPage || data['next_page_url'] == null) {
          isFinish = true;
        }
      }
    } catch (e) {
      print(e);
      debugPrint('❌ خطأ في تحميل بيانات السائقين: $e');
    } finally {
      driversOrdersSummaryLoading.value = false;
    }
  }

  /// لتطبيق الفلتر
  void applyFilter(DateTime from, DateTime to) {
    fromDate = from;
    toDate = to;
    getDriversOrdersSummary(from: from, to: to, reset: true);
  }

  /// لإلغاء الفلتر
  void clearFilter() {
    fromDate = null;
    toDate = null;
    getDriversOrdersSummary(reset: true);
  }
}
