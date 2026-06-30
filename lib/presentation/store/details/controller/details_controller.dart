import 'dart:convert';
import 'dart:io';
import 'package:delivery_plus/presentation/store/details/model/order_user_for_store_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/api_connect.dart';
import '../model/store_details_model.dart';

/// ================= Controller =================
class DetailsController extends GetxController {
  var isLoading = false.obs;
  var isLoading2 = false.obs;
  var storeDetails = Rxn<StoreDetailsModel>();
  var orderUserForStoreModel = <OrderUserForStoreModel>[].obs;


  @override
  void onInit() {
    super.onInit();
    getStoreDetails();
    getStoreOrders();
  }

  Future<void> getStoreDetails() async {
    try {
      isLoading.value = true;
      var response = await ApiConnect().getData('get-store-details');
      // نفترض أن response يرجع Map
      storeDetails.value = StoreDetailsModel.fromJson(jsonDecode(response.body)['data']);

    } catch (e) {
    } finally {
      isLoading.value = false;
    }
  }Future<void> getStoreOrders() async {
    try {
      isLoading2.value = true;
      var response = await ApiConnect().getData('get-store-orders');
      // نفترض أن response يرجع Map
      final data = jsonDecode(response.body)['data']['data'] as List;

      orderUserForStoreModel.value =
          data.map((e) => OrderUserForStoreModel.fromJson(e)).toList();

    } catch (e) {
    } finally {
      isLoading2.value = false;
    }
  }
}