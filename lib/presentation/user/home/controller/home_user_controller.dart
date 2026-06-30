import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../../core/api_connect.dart';
import '../../../admin/ads_maneger/model/ads_model.dart';
import '../../../admin/store/model/list_model.dart';
import '../../../admin/store/model/store_model.dart';
import '../../../store/product_management/model/product_management_model.dart';
import '../screens/html.dart';
class HomeUserController extends GetxController {

  @override
  void onInit() {
    super.onInit();

  }
  RxInt current = 2.obs;

  void changePage(int index) {
    current.value = index;
    update();
  }








}
