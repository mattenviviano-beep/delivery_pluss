import 'dart:convert';

import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/store/model/list_model.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class LabelController extends GetxController {
  var listModel = <ListModel>[].obs;
  var selectedIds = <int>[].obs; // قائمة لتخزين الـ IDs المختارة

  Future<void> getLabels() async {
    final response = await ApiConnect().getData('labels');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data']['data'] as List;
      listModel.value = data.map((e) => ListModel.fromJson(e)).toList();
    }
  }

  Future<void> deleteLabels(BuildContext context, {required int id}) async {
    final response = await ApiConnect().deleteData('labels/$id');
    if (response.statusCode == 200) {
      appErrorMessage(context, 'تم الحذف بنجاح', title: 'تم');
      await getLabels(); // إعادة تحديث القائمة
    }
  }

  // دالة لملء الـ selectedIds من بيانات المنتج الحالي
  void setSelectedFromProduct(List<ListModel> initialLabels) {
    selectedIds.value = initialLabels.map((e) => e.id!).toList();
  }
  Future<void> addLabel(BuildContext context, {required String name}) async {
    final response = await ApiConnect().postData('labels', {'name': name});
    if (response.statusCode == 201) {
      appErrorMessage(context, 'تمت اضافة التصنيف', title: 'تم');
      await getLabels();
    } else {
      appErrorMessage(context, 'تعذرت الإضافة ');
    }
  }

  Future<void> editLabel(BuildContext context,
      {required String name, required int id}) async {
    final response = await ApiConnect().putData('labels/$id', {'name': name});
    if (response.statusCode == 200) {
      appErrorMessage(context, 'تم تعديل التصنيف', title: 'تم');
      await getLabels();
    } else {
      appErrorMessage(context, 'تعذرت الإضافة ');
    }
  }

  void toggleSelection(int id) {
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
  }

  @override
  void onInit() {
    super.onInit();
    getLabels();
  }
}
