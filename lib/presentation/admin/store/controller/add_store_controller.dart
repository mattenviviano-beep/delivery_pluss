import 'dart:convert';
import 'dart:io';

import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/store/controller/store_controller.dart';
import 'package:delivery_plus/presentation/admin/store/model/list_model.dart';
import 'package:delivery_plus/presentation/admin/store/model/store_model.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AddStoreController extends GetxController {
  List<User> userWithoutStoreList = [];
  User? selectUserWithoutStore;

  List<CategoryModel> categoriesList = [];
  List<CategoryModel> selectedCategories = []; // قائمة الفئات المحددة
  @override
  onInit() {
    super.onInit();
    getUserWithoutStore();
    getCategories();
  }

  RxInt wait = 0.obs;

  getUserWithoutStore() async {
    await ApiConnect().getData('admin/store-owners/available').then((val) {
      for (var value in jsonDecode(val.body)['data']) {
        userWithoutStoreList.add(User.fromJson(value));
      }
      wait.value++;
    }).catchError((e){
      });
  }


  getCategories() async {
    await ApiConnect().getData('admin/categories').then((val) {
      for (var value in jsonDecode(val.body)['data']) {
        categoriesList.add(CategoryModel.fromJson(value));
      }
      wait.value++;
    }).catchError((e){
      });
  }

  addCategories(String name,File image) async {
    wait.value--;
    await ApiConnect().postDataFile('admin/categories', {'name': '$name'},file: image).then((val) {
      if(val.statusCode==201) {
        imagePath=null;
        categoriesList.add(
            CategoryModel(name: name, id: jsonDecode(val.body)['data']['id']));
        Get.back();
      }
      update();
      wait.value++;
    });
  }

  updateCategories(String name, int id,File? file) async {
    wait.value--;
    Get.back();
    if(file==null) {
      await ApiConnect().postData(
          'admin/categories/$id?_method=PUT', {'name': '$name'}).then((val) {
        int index = categoriesList.indexWhere((category) => category.id == id);
        if (index != -1) { imagePath=null;
          categoriesList[index] =
              CategoryModel(name: name, id: id); // تحديث العنصر مباشرة
        }update();

        wait.value++;
      });
    }
    else{
      await ApiConnect().postDataFile(
          'admin/categories/$id?_method=PUT', {'name': '$name'},file: file!).then((val) {
        int index = categoriesList.indexWhere((category) => category.id == id);
        if (index != -1) { imagePath=null;
          categoriesList[index] =
              CategoryModel(name: name, id: id); // تحديث العنصر مباشرة
        }update();
        Get.back();
        wait.value++;
      });
    }
  }

  deleteCategories(int id) async {
    wait.value--;
    Get.back();
    await ApiConnect().deleteData('admin/categories/$id').then((val) {
      int index = categoriesList.indexWhere((category) => category.id == id);
      if (index != -1) {
        categoriesList.removeAt(index); // حذف العنصر من القائمة
      }

      wait.value++;
    });
  }

  RxBool loadingAdd = false.obs;

  addStore(
    context, {
    required String name,
    required String description,
    required int userId,

         File? file,
    required List<int> categories,
    required StoreController controller,
    required double profitPercentage,
  }) async {
    loadingAdd.value = true;
    await ApiConnect().postDataFile('admin/stores', {
      "name": name,
      "description": description,
      "user_id": userId,
      "categories": categories,
      'profit_percentage':profitPercentage
    },file: file).then((val) {
      if (val.statusCode == 201||val.statusCode == 200||val.statusCode == 202) {
        controller.getStores(page: 1);
        appErrorMessage(context, 'تمت إضافة المتجر بنجاح',title: 'تم');
        loadingAdd.value = false;Get.back();
      } else {
        loadingAdd.value = false;
        appErrorMessage(context, jsonDecode(val.body)['errors']);
      }
    });loadingAdd.value=false;
  }

  updateStore(
    context, {
    required String name,
    required String description,
    required int userId,
 File? file,
    required List<int> categories,
     required double profitPercentage,
    required StoreController controller,
  }) async {

    loadingAdd.value = true;
    if(file==null)
      {

        await ApiConnect().postData('admin/stores/$userId?_method=PUT', {
        "name": name,
        "description": description,
        'profit_percentage':profitPercentage.toString(),
        "categories": categories
      },
          ).then((val) {
        if (val.statusCode == 201||val.statusCode == 200||val.statusCode == 202) {
          controller.getStores(page: 1);
          loadingAdd.value = false;Get.back();
        } else {
          loadingAdd.value = false;
          appErrorMessage(context, jsonDecode(val.body)['errors']);
        }
        loadingAdd.value = false;
      });
      }else {
      await ApiConnect().postDataFile('admin/stores/$userId?_method=PUT', {
      "name": name,
      "description": description,
        "user_id": userId,
      "categories": categories,
        'profit_percentage':profitPercentage
    },
        file: file).then((val) {
      if (val.statusCode == 201||val.statusCode == 200||val.statusCode == 202) {
        controller.getStores(page: 1);
        loadingAdd.value = false;
        Get.back();
      } else {
        appErrorMessage(context, jsonDecode(val.body)['errors']);
      }
    });
    }
    loadingAdd.value=false;
  }
  File? imagePath; // مسار الصورة
  final ImagePicker picker = ImagePicker(); // مخصص لاختيار الصور

  Future<void> pickImageFromGallery() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery, // المصدر هو الاستوديو فقط
        imageQuality: 80, // اختيار جودة الصورة (اختياري)
      );

      if (image != null) {
        imagePath = File(image.path);

        // الصورة تم اختيارها بنجاح
        // يمكنك استخدام الصورة هنا أو تخزينها
      } else {
        // المستخدم لم يختار أي صورة
      }
    } catch (e) {
      // معالجة الأخطاء
    } finally {
      update();
    }
  }
}
