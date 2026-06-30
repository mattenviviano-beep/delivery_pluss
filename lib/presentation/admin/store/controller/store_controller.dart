import 'dart:convert';

import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/store/model/list_model.dart';
import 'package:delivery_plus/presentation/admin/store/model/store_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../stats/model/order_stats_model.dart';

class StoreController extends GetxController {
  List<StoreModel> storeList = [];
  List<ListModel> userWithoutStoreList = [];
  List<ListModel> regionsList = [];
  OrderStatsModel? orderStatsModel;
  RxBool orderStatLoading=true.obs;
  List<CategoryModel> categoriesList = [];int currentPage=1;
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
 final scroll=ScrollController();
 String? hasMode;
  @override
  onInit() {
    super.onInit();
    getStores();
    scroll.addListener((){
      if(scroll.position.maxScrollExtent==scroll.offset){

          int page=++currentPage;
          getStores(page:page++);
    }});
  }

  RxBool waitStoreList = true.obs;
  deleteStore(context,int id) async {

    waitStoreList.value = true;
    try {
      final response = await ApiConnect().deleteData('admin/stores/$id',);
      if (response.statusCode == 200||response.statusCode == 201) {
        storeList.removeWhere((ad) => ad.id == id);
        appErrorMessage(context, 'تم حذف المتجر بنجاح.',title: 'تم');
        Navigator.pop(context);
        Navigator.pop(context);
      } else {
        appErrorMessage(context, jsonDecode(response.body)['message']);
      }
    } catch (e) {
      appErrorMessage(context,'تعذر حذف الإعلان. تحقق من اتصال الشبكة.');
    } finally {
      waitStoreList.value = false;
    }
  }
  getStores({int page=1}) async {
    if (page == 1)
    {
      storeList.clear();
    }
    waitStoreList.value = true;
    var response = await ApiConnect().getData('admin/stores?page=$page');
    try {

      hasMode = jsonDecode(response.body)['data']['next_page_url'];
      for (Map<String, dynamic> val in jsonDecode(response.body)['data']['data']) {
        storeList.add(StoreModel.fromJson(val));
      }
    } catch (e) {
    } finally {
      waitStoreList.value = false;
    }
  }



}
