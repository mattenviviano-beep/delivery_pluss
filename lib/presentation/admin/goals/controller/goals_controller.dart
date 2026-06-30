import 'dart:convert';

import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/goals/model/goals_model.dart';
import 'package:get/get.dart';

class GoalsController extends GetxController{
  RxBool waitFetch=true.obs;
  RxBool wait=false.obs;
  RxBool waitActive=false.obs;
  RxInt currentPage = 1.obs;
  RxInt lastPage = 1.obs;
  List<GoalsModel> list=[];
  @override
  void onInit() {
    super.onInit();
    getAllGoals(page: 1); // تحميل أول صفحة
  }

  Future<void> getAllGoals({int page = 1, bool isRefresh = false}) async {
    if(page==1)
      list.clear();
    if (isRefresh) {
      list.clear();
      currentPage.value = 1;
    }

    waitFetch.value = true;

    var res = await ApiConnect().getData('admin/goals?page=$page');

    if (res.statusCode == 200) {
      var body = jsonDecode(res.body);

      // تحديث معلومات الـ pagination
      currentPage.value = body['data']['current_page'];
      lastPage.value = body['data']['last_page'];

      // إضافة الأهداف
      for (var item in body['data']['data']) {
        list.add(GoalsModel.fromJson(item));
      }
    }

    waitFetch.value = false;
  }

  bool get hasMore => currentPage.value < lastPage.value;
  Future<void> addGoal(context,{required String name,required String targetAmount})async {
wait.value=true;
  var res=  await ApiConnect().postData('admin/goals', {
    "name":name, /* required|string|max:255 */
    "target_amount": targetAmount, /* required|numeric|min:1 */
    "auto_renew": false, /* sometimes|boolean default(true) */
    "cycle_size": 100 /* sometimes|integer|min:1 default(100) */
  });
  if(res.statusCode==201)
    {    getAllGoals(page: 1);

    Get.back();
      appErrorMessage(context, 'تم الارسال بنجاح',title: 'تم');
    }else{
    appErrorMessage(context, 'حدث خطأ..الرجاء التحقق',);
  }
wait.value=false;
  }
  Future<void> updateGoal(context,id,{required String name,required String targetAmount})async {
    wait.value=true;
    var res=  await ApiConnect().putData('admin/goals/$id', {
      "name":name, /* required|string|max:255 */
      "target_amount": targetAmount, /* required|numeric|min:1 */
      "auto_renew": false, /* sometimes|boolean default(true) */
      "cycle_size": 100 /* sometimes|integer|min:1 default(100) */
    });
    if(res.statusCode==200)
    {    getAllGoals(page: 1);

    Get.back();
    appErrorMessage(context, 'تم التعديل بنجاح',title: 'تم');
    }else{
      appErrorMessage(context, 'حدث خطأ..الرجاء التحقق',);
    }
    wait.value=false;
  }
  Future<void> deleteGoal(context,id)async {
    wait.value=true;
    var res=  await ApiConnect().deleteData('admin/goals/$id');
    if(res.statusCode==200)
    {    getAllGoals(page: 1);

    Get.back();
    appErrorMessage(context, 'تم الحذف بنجاح',title: 'تم');
    }else{
      appErrorMessage(context, 'حدث خطأ..الرجاء التحقق',);
    }
    wait.value=false;
  }
  Future<void> deleteGift(context,id)async {
    wait.value=true;
    var res=  await ApiConnect().deleteData('admin/goals/gifts/$id');
    if(res.statusCode==200)
    {
      getAllGoals(page: 1);

    appErrorMessage(context, 'تم الحذف بنجاح',title: 'تم');
    }else{
      appErrorMessage(context, 'حدث خطأ..الرجاء التحقق',);
    }
    wait.value=false;
  }
  Future<void> activeGoal(context,{required int id,})async {
    waitActive.value=true;
    var res=  await ApiConnect().patchDataN('admin/goals/$id/status', {
    });
    print(res.body);
    if(res.statusCode==200||res.statusCode==201||res.statusCode==202)
    {
      getAllGoals(page: 1);

    Get.back();
    appErrorMessage(context, 'تم التعديل بنجاح',title: 'تم');
    }else{
      appErrorMessage(context, jsonDecode(res.body)['message'],);
    }
    waitActive.value=false;
  }

}