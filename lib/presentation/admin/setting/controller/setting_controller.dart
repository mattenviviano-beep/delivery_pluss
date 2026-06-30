import 'dart:convert';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/setting/model/setting_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingController extends GetxController {
  RxBool loading = false.obs;
  RxBool waitSetting = true.obs;

  List<SettingModel> settingModel = [];

  @override
  void onInit() {
    getSetting();
    super.onInit();
  }

  /// إضافة إعداد جديد
  Future<void> postSetting(BuildContext context,
      {required String key,
        required String value,
        required bool isPublic}) async {
    loading.value = true;

    // تحقق سريع من المدخلات
    final trimmedKey = key.trim();
    final trimmedValue = value.trim();
    if (trimmedKey.isEmpty) {
      loading.value = false;
      Get.snackbar('خطأ', 'المفتاح لا يمكن أن يكون فارغًا',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    try {
      final payload = {
        "key": trimmedKey,
        "value": trimmedValue,
        // أرسل قيمة غير null: هنا أرسلت كـ '1' أو '0' لكن يمكنك استخدام 'true'/'false' حسب API
        "is_public": isPublic ? '1' : '0',
      };

      final response = await ApiConnect().postData('admin/settings', payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar('تم', 'تمت الإضافة بنجاح',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        getSetting();
      } else {
        final error = jsonDecode(response.body);
        Get.snackbar('خطأ', error['message'] ?? 'فشل في الإضافة',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      loading.value = false;
    }
  }


  /// تعديل إعداد
  Future<void> putSetting(BuildContext context,
      {required int id,
        required String value,
        required bool isPublic}) async {
    loading.value = true;
    try {
      final response = await ApiConnect().putData('admin/settings/$id', {
        "value": value,
        "is_public": isPublic?'1':'0',
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar('تم', 'تم التعديل بنجاح',
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.green, colorText: Colors.white);
        getSetting();
      } else {
        final error = jsonDecode(response.body);
        Get.snackbar('خطأ', error['message'] ?? 'فشل في التعديل',
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تحقق من اتصالك بالشبكة');
    } finally {
      loading.value = false;
    }
  }

  /// حذف إعداد
  Future<void> deleteSetting(BuildContext context, {required int id}) async {
    loading.value = true;
    try {
      final response = await ApiConnect().deleteData('admin/settings/$id');

      if (response.statusCode == 200 || response.statusCode == 204) {
        Get.snackbar('تم', 'تم الحذف بنجاح',
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.green, colorText: Colors.white);
        getSetting();
      } else {
        final error = jsonDecode(response.body);
        Get.snackbar('خطأ', error['message'] ?? 'فشل في الحذف',
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تحقق من اتصالك بالشبكة');
    } finally {
      loading.value = false;
    }
  }

  /// جلب جميع الإعدادات
  Future<void> getSetting() async {
    waitSetting.value = true;
    settingModel.clear();
    try {
      final response = await ApiConnect().getData('admin/settings');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'];
        settingModel = List<SettingModel>.from(
            data.map((e) => SettingModel.fromJson(e)));
      } else {
        Get.snackbar('خطأ', jsonDecode(response.body)['message'] ?? 'فشل في الجلب');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تعذر جلب الإعدادات. تحقق من اتصال الشبكة.');
    } finally {
      waitSetting.value = false;
    }
  }
}
