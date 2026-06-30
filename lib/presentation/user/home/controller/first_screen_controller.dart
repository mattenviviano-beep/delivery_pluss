import 'dart:convert';

import 'package:get/get.dart';

import '../../../../core/api_connect.dart';
import '../../../../core/version.dart';
import '../../../../main.dart';
import '../../../admin/ads_maneger/model/ads_model.dart';
import '../../../admin/setting/model/setting_model.dart';
import '../../../admin/store/model/store_model.dart';
import '../screens/html.dart';

class FirstScreenController extends GetxController{
  RxBool waitSetting = true.obs;
  List<CategoryModel> categoryList = [];
  CategoryModel? tempForMySelectCategory;
  List<AdsModel> adsList = [];
  List<SettingModel> settingModel = [];
  RxBool close=false.obs;
  RxBool updateApp=false.obs;
  String closeText='';
  String? whatsAppUrl;
  // var waitCategories = true.obs;
  @override
  void onInit() {
    super.onInit();
    getHomeData();
  }
  Future<void> getHomeData() async {
    waitSetting.value = true;
    // waitCategories.value = true;
    settingModel.clear();
    categoryList.clear();
    adsList.clear();

    try {
      final response = await ApiConnect().getData('index-user');
      var body = response.body.trim();

      // تحقق إن كان الرد HTML (ممكن بسبب حماية أو خطأ في السيرفر)
      if (body.startsWith('<!DOCTYPE html>') || body.startsWith('<html')) {
        update();
        Get.to(() => HtmlViewScreen( url: 'https://deliveryplus1.com/security-ch',));
        return;
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(body);

        // ✅ الأقسام
        if (data['categories'] != null) {
          categoryList = List<CategoryModel>.from(
            data['categories'].map((cat) => CategoryModel.fromJson(cat)),
          );
        }

        // ✅ الإعلانات
        if (data['ads'] != null) {
          adsList = List<AdsModel>.from(
            data['ads'].map((ad) => AdsModel.fromJson(ad)),
          );
        }

        // ✅ الإعدادات
        if (data['settings'] != null) {
          settingModel = List<SettingModel>.from(
            data['settings'].map((s) {
              if (s['key'] == 'close') {
                close.value = true;
                closeText = s['value'];
              }
              if (s['key'] == 'إصدار التطبيق' && s['value'] != version) {
                updateApp.value = true;
              }
              return SettingModel.fromJson(s);
            }),
          );
        }

        // 🔹 استخراج القيم المهمة من الإعدادات
        for (var setting in settingModel) {
          if (setting.key == 'وتساب') whatsAppUrl = setting.value;
          if (setting.key == 'delivery_fee') deliveryFee = setting.value;
        }
      } else {
        Get.snackbar('خطأ', jsonDecode(response.body)['message'] ?? 'فشل في الجلب');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تعذر جلب بيانات الصفحة الرئيسية. تحقق من اتصال الشبكة.');
      print('Error fetching home data: $e');
    } finally {
      waitSetting.value = false;
      // waitCategories.value = false;
      update();
    }
  }








  //
  //
  // Future<void> getAllCategories() async {
  //   waitCategories.value = true;
  //   try{
  //     final response = await ApiConnect().getData('all-categories');
  //     if (response.statusCode == 200) {
  //       categoryList = List<CategoryModel>.from(
  //         jsonDecode(response.body)['data']
  //             .map((category) => CategoryModel.fromJson(category)),
  //       );
  //     }
  //   }catch(e){
  //   }
  //   waitCategories.value = false;
  //   update();
  // }
  //
  // bool robot=false;
  // Future<void> getSetting() async {
  //   waitSetting.value = true;
  //   settingModel.clear();
  //   try {
  //     final response = await ApiConnect().getData('public-settings');
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body)['data'];
  //       settingModel = List<SettingModel>.from(
  //           data.map((e) {
  //             if(e['key']=='close') {
  //               close.value=true;
  //               closeText=e['value'];
  //             } if(e['key']=='إصدار التطبيق') {
  //               if(e['value']!=version)
  //                 updateApp.value=true;
  //             }
  //             return  SettingModel.fromJson(e);
  //           }));
  //     } else {
  //       Get.snackbar('خطأ', jsonDecode(response.body)['message'] ?? 'فشل في الجلب');
  //     }
  //   } catch (e) {
  //     Get.snackbar('خطأ', 'تعذر جلب الإعدادات. تحقق من اتصال الشبكة.');
  //   } finally {
  //
  //     for (int i = 0; i < settingModel.length; i++) {
  //       if (settingModel[i].key == 'وتساب') {
  //         whatsAppUrl = settingModel[i].value;
  //       }
  //       if (settingModel[i].key == 'delivery_fee') {
  //         deliveryFee = settingModel[i].value;
  //       }
  //     }
  //     waitSetting.value = false;
  //   }
  // }
  //
  // Future<void> getAds() async {
  //   try {
  //     var response = await ApiConnect().getData('get-active-ads');
  //     var body = response.body.trim();
  //
  //     if (body.startsWith('<!DOCTYPE html>') || body.startsWith('<html')) {
  //       robot = true;
  //       update();
  //
  //       // 👇 انتقل إلى صفحة WebView لعرض المحتوى HTML
  //       Get.to(() => HtmlViewScreen(htmlContent: body));
  //       return;
  //     }
  //
  //     if (response.statusCode == 200) {
  //       var ads = jsonDecode(body)['data'];
  //       adsList = ads.map<AdsModel>((ad) => AdsModel.fromJson(ad)).toList();
  //     }
  //   } catch (e) {
  //     print('Error fetching ads: $e');
  //   }
  // }
}