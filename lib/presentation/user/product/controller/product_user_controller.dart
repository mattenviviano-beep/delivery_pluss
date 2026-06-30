import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/api_connect.dart';
import '../../../store/product_management/model/product_management_model.dart';

class ProductUserController extends GetxController {
  var productList = <ProductModel>[].obs; // استخدام RxList
  var waitProduct = false.obs; // استخدام RxBool
  var count = 0.obs;
  String? hasMode;
  int currentPage=1;
  final scroll=ScrollController();
  @override
  onInit() {
    super.onInit();
    scroll.addListener((){
      if(scroll.position.maxScrollExtent==scroll.offset){
      if(hasMode!=null)  {
          int page = ++currentPage;
          getAllProduct(page: page++);
        }
      }});
  }
  int? id;

  int? label;
  Future<void> getAllProduct({int page=1,}) async {
    String labelText='';
    if(label!=null) {
      currentPage=1;
      labelText='label_id=$label&';
    }
    if(page==1){
      productList.clear();
    }
    waitProduct.value = true;
    try {
      var response = await ApiConnect().getData('stores/$id/products?${labelText}page=$page');
      if (response.statusCode == 200) {
        var products = jsonDecode(response.body)['products']['data'] as List;
        hasMode = jsonDecode(response.body)['products']['next_page_url'];

        for(var val in products){
          productList.add(ProductModel.fromJson(val));
        }

      }
    } catch (e) {
    } finally {
      waitProduct.value = false;
    }
  }


}
