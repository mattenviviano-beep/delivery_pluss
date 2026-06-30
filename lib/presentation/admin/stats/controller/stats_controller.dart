import 'dart:convert';

import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/stats/model/drivers_orders_summary_model.dart';
import 'package:delivery_plus/presentation/admin/stats/model/order_stats_model.dart';
import 'package:delivery_plus/presentation/admin/stats/model/sales_profit_stats_model.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class StatsController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    getOrderStats();
    getSalesProfitStats();

  }

    OrderStatsModel? orderStatsModel;
    SalesProfitStatsModel? salesProfitStatsModel;
  RxBool orderStatLoading=true.obs;
  RxBool salesProfitStatsLoading=true.obs;
  Future<void> getOrderStats({DateTime? from, DateTime? to}) async {
    orderStatLoading.value = true;

    // 🔹 بناء الرابط
    String url = 'admin/order-stats';
    if (from != null && to != null) {
      final fromStr = DateFormat('yyyy-MM-dd').format(from);
      final toStr = DateFormat('yyyy-MM-dd').format(to);
      url += '?from=$fromStr&to=$toStr';
    }
    await ApiConnect().getData(url).then((val) {
      if (val.statusCode == 200) {
        orderStatsModel = OrderStatsModel.fromJson(jsonDecode(val.body)['data']);
      } else {
        // هنا ممكن تضيف لوجيك للخطأ
      }
      orderStatLoading.value = false;
    }).catchError((e) {
      orderStatLoading.value = false;
    });
  }

  Future<void> getSalesProfitStats({DateTime? from, DateTime? to,int? storeId}) async {
    salesProfitStatsLoading.value = true;

    // 🔹 بناء الرابط
    String url = 'admin/sales-profit-stats';
    if (from != null && to != null&&storeId!=null) {
      final fromStr = DateFormat('yyyy-MM-dd').format(from);
      final toStr = DateFormat('yyyy-MM-dd').format(to);
      url += '?from=$fromStr&to=$toStr&store_id=$storeId';
    }
    else if(storeId!=null){
      url += '?store_id=$storeId';
    }


    await ApiConnect().getData(url).then((val) {
      if (val.statusCode == 200) {
        salesProfitStatsModel =
            SalesProfitStatsModel.fromJson(jsonDecode(val.body)['data']);
      } else {
        // هنا ممكن تضيف لوجيك للخطأ
      }
      salesProfitStatsLoading.value = false;
    }).catchError((e) {
      salesProfitStatsLoading.value = false;
    });
  }

}
