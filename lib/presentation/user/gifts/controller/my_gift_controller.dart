import 'dart:convert';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/user/gifts/model/my_gift_model.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
String formatDate(String dateString) {
  try {
    final date = DateTime.parse(dateString);
    return DateFormat('yyyy/MM/dd - HH:mm').format(date);
  } catch (_) {
    return dateString;
  }
}
class MyGiftController extends GetxController {
  var isLoading = false.obs;
  var hasError = false.obs;
  MyGiftModel? myGiftModel;

  @override
  void onInit() {
    super.onInit();
    getMyGift();
  }

  Future<void> getMyGift() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      final response = await ApiConnect().getData('user/gift/eligibility');
      if (response.statusCode == 200) {
        myGiftModel = MyGiftModel.fromJson(jsonDecode(response.body));
      } else {
        hasError.value = true;
      }
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }
}
