import 'package:delivery_plus/core/api_connect.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'dart:convert';

import '../model/card_order_model.dart';

class OrderController extends GetxController {
  List<CardOrderModel> orderList = [];
  bool waitOrder = true;
  String? hasMode;
  int currentPage=1;
  final scroll=ScrollController();
  onInit(){
 fetchOrders();
  super.onInit();
    scroll.addListener((){
      if(scroll.position.maxScrollExtent==scroll.offset){
        if(hasMode!=null){
          int page = ++currentPage;
          fetchOrders(page: page++);
        }
      }});
  }
  // دالة لجلب البيانات من API
  Future<void> fetchOrders({int page=1}) async {
    // final url = Uri.parse('https://northdeliveryservices.com/api/get-user-orders');
      final response = await ApiConnect().getData('get-user-orders?page=$page');
if(page==1)
  {
    orderList.clear();
    waitOrder = true;
    currentPage=1;
      update();
  }
      if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if(responseData['message']!='لا توجد طلبات.') {
        final ordersData = responseData['orders']['data'] as List;

        for (var val in ordersData) {
          orderList.add(CardOrderModel.fromJson(val));
        }
        hasMode = jsonDecode(response.body)['orders']['next_page_url'];
      }

        waitOrder = false;  // بيانات تم تحميلها، تغيير حالة الانتظار
        update();  // تحديث واجهة المستخدم
      } else {
        throw Exception('Failed to load orders');
      }

  }
}
