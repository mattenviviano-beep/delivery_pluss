import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/not_found.dart';
import '../../../admin/store/model/store_model.dart';
import '../../home/screens/ads_and_product_screen.dart';
import '../../product/screen/product_user_screen.dart';
import '../component/store_component.dart';
import '../controller/stores_controller.dart';

class CategoryWithStoreScreen extends StatelessWidget {
  const CategoryWithStoreScreen({super.key,  required this.category});
final CategoryModel category;
  @override
  Widget build(BuildContext context) {
    AllStoresController controller = Get.put(AllStoresController());
controller.applyFilterWithLoading(category);
    controller.loadStoreWhenIPush=true;
    return Scaffold(
      appBar: AppBar(title: Text(category.name!),),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Obx(() {
          if (controller.isFiltering.value) {
            // مؤشر تحميل عند تطبيق الفلاتر
            return Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: GridView.builder(
                itemCount: 8, // Show 4 shimmer items
                itemBuilder: (BuildContext context, int index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(
                        vertical: 8),
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  );
                },

                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount( crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1,),
              ),
            );
          } else if (controller.wait.value && controller.currentPage == 1) {
            return  Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: GridView.builder(
                itemCount: 8,// Show 4 shimmer items
                itemBuilder: (BuildContext context, int index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(
                      vertical: 8),
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  );
                }, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.8,),
              ),
            );
          } else if (controller.storeList.isEmpty) {
            return const NotFound(txt: 'لا يتوفر متاجر');
          }

          return Padding(
            padding: const EdgeInsets.all(8)    ,
            child: GridView.builder(

              controller: controller.scroll,
              itemCount: controller.storeList.length + 1,
              itemBuilder: (BuildContext context, int index) {
                if (index < controller.storeList.length) {
                  final store = controller.storeList[index];
                  return GestureDetector(
                    onTap: () {
                      Get.to(() => ProductUserScreen(store: store));
                    },
                    child: StoreComponent1(store: store),
                  );
                } else {
                  if (controller.hasMode == null) {
                    return const SizedBox();
                  } else {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.teal),
                        ),
                      ),
                    );
                  }
                }
              }, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.8,),
            ),
          );
        }),
      ),);
  }
}
