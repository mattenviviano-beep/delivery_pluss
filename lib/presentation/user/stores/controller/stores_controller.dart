import 'dart:convert';

import 'package:delivery_plus/presentation/admin/store/model/list_model.dart';
import 'package:delivery_plus/presentation/admin/store/model/store_model.dart';
import 'package:delivery_plus/presentation/user/home/controller/home_user_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/api_connect.dart';

// AllStoresController مع التعديلات
import 'dart:convert';
import 'package:delivery_plus/presentation/admin/store/model/list_model.dart';
import 'package:delivery_plus/presentation/admin/store/model/store_model.dart';
import 'package:delivery_plus/presentation/user/home/controller/home_user_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/api_connect.dart';

class AllStoresController extends GetxController {
  List<StoreModel> storeList = [];
  var selectedCategory = Rxn<CategoryModel>();

  var wait = true.obs;
  var isFiltering = false.obs; // حالة جديدة للتصفية
  bool loadStoreWhenIPush=false;
  String? hasMode;
  int currentPage = 1;
  final scroll = ScrollController();

  @override
  void onInit() {
    super.onInit();
    getAllStores();
    scroll.addListener(() {

      if (scroll.position.maxScrollExtent == scroll.offset) {
        if(hasMode!=null){
          int page = currentPage;
          if (selectedCategory.value != null) {
            fetchStoresByCategory(selectedCategory.value!.id!, page: page);
          } else {
            getAllStores(page: page);
          }
        }
      }
    });
  }

  // تطبيق الفلاتر مع مؤشر التحميل
  Future<void> applyFilterWithLoading(CategoryModel? category) async {
    isFiltering.value = true;
    selectedCategory.value = category;
    await applyFilters();
    isFiltering.value = false;
  }

  // تطبيق الفلاتر
  Future<void> applyFilters() async {
    currentPage = 1;
    wait.value = true;
    hasMode = null;
    storeList.clear();
    update();

    if (selectedCategory.value != null) {
      await fetchStoresByCategory(selectedCategory.value!.id!);
    } else {
      await getAllStores();
    }

    wait.value = false;
    update();
  }

  // جلب كل المتاجر
  Future<void> getAllStores({int page = 1}) async {
    wait.value = true;
    if (page == 1) {
      storeList.clear();
    }

    final response = await ApiConnect().getData('all-stores?page=$page');
    if (response.statusCode == 200) {
      page++;
      currentPage=page;
      var data = jsonDecode(response.body)['stores']['data'];
      hasMode = jsonDecode(response.body)['stores']['next_page_url'];
      for (var val in data) {
        storeList.add(StoreModel.fromJson(val));
      }
    }

    wait.value = false;
    update();
  }

  Future<void> fetchStoresByCategory(int categoryId, {int page = 1}) async {
    try {
      wait.value = true;

      final response = await ApiConnect().getData('stores/category/$categoryId?page=$page');


      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        var data = jsonData['stores']['data'];
        hasMode = jsonData['stores']['next_page_url'];

        // تنظيف القائمة قبل إضافة البيانات الجديدة
        if (page == 1) {
          storeList.clear();
        }

        if (data != null && data.isNotEmpty) {
          for (var val in data) {
            storeList.add(StoreModel.fromJson(val));
          }
        } else {
          if (page == 1) {
            storeList.clear(); // تنظيف القائمة إذا كانت الصفحة الأولى
          }
        }
      } else {
        // هذه الحالة لن تصل أبداً لأن getData ترمي استثناء إذا لم يكن 200
        // ولكن نضعها للاحتياط
        throw Exception('Unexpected response: ${response.statusCode}');
      }

    } on Exception catch (e) {

      // معالجة أنواع الأخطاء المختلفة
      if (e.toString().contains('404')) {
        storeList.clear();
        // يمكنك إضافة رسالة للمستخدم: "التصنيف غير موجود"
      } else if (e.toString().contains('401')) {
        // ستعالجها دالة getData تلقائياً
      } else if (e.toString().contains('Session expired')) {
        // ستعالجها دالة getData تلقائياً
      } else if (e.toString().contains('timeout')) {
        // عرض رسالة للمستخدم: "انتهت مهلة الاتصال"
      } else {
        // عرض رسالة عامة للمستخدم
      }

    } finally {
      wait.value = false;
      update();
    }
  }

}