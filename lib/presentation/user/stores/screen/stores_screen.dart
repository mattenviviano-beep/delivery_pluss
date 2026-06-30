import 'package:delivery_plus/core/not_found.dart';
import 'package:delivery_plus/presentation/user/home/controller/first_screen_controller.dart';
import 'package:delivery_plus/presentation/user/stores/controller/stores_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../widgets/custom_image.dart';
import '../../../../widgets/out_line_button.dart';
import '../../../admin/store/model/list_model.dart';
import '../../../admin/store/model/store_model.dart';
import '../../../admin/store/screens/store_screen.dart';
import '../../home/controller/home_user_controller.dart';
import '../../home/screens/ads_and_product_screen.dart';
import '../../product/screen/product_user_screen.dart';
import 'package:delivery_plus/core/not_found.dart';
import 'package:delivery_plus/presentation/user/stores/controller/stores_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../widgets/out_line_button.dart';
import '../../../admin/store/model/list_model.dart';
import '../../../admin/store/model/store_model.dart';
import '../../../admin/store/screens/store_screen.dart';
import '../../home/controller/home_user_controller.dart';
import '../../home/screens/ads_and_product_screen.dart';
import '../../product/screen/product_user_screen.dart';
import '../component/store_component.dart';

class StoresScreen extends StatelessWidget {
  const StoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AllStoresController controller = Get.put(AllStoresController());
FirstScreenController firstScreenController=Get.find();
    if (firstScreenController.tempForMySelectCategory != null) {
      controller.storeList.clear();
      controller.selectedCategory.value = firstScreenController.tempForMySelectCategory;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.applyFilters();
      });
    }
    controller.selectedCategory.value=null;
    if (firstScreenController.tempForMySelectCategory == null&&controller.loadStoreWhenIPush) {
      controller.getAllStores();
      controller.loadStoreWhenIPush=false;
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Category chips with shimmer

          SizedBox(
            height: 60,
            child: Obx(() {

              if (firstScreenController.waitSetting.value) {
                return Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: Row(
                      children: List.generate(
                        6,
                            (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          width: 80,
                          height: 36,
                        ),
                      ),
                    ),
                  ),
                );
              }

              // تنظيف الكود: نقل المنطق المعقد خارج بناء الواجهة
              if (firstScreenController.tempForMySelectCategory != null) {
                final selected = firstScreenController.categoryList.firstWhereOrNull(
                        (val) =>
                    val.id == firstScreenController.tempForMySelectCategory!.id!);
                if (selected != null) {
                  controller.selectedCategory.value = selected;
                }
                firstScreenController.tempForMySelectCategory = null;
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    // زر "الكل" كخيار إضافي
                    _buildAllOption(controller),
                    ...firstScreenController.categoryList
                        .map((category) => _buildCategoryChip(controller, category))
                        .toList(),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Colors.grey),
          const SizedBox(height: 16),
          Expanded(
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
              } else if (controller.storeList.isEmpty) {
                return const NotFound(txt: 'لا يتوفر متاجر');
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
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
          ),
        ],
      ),
    );
  }

  Widget _buildAllOption(AllStoresController controller) {
    final isSelected = controller.selectedCategory.value == null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          controller.applyFilterWithLoading(null);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.teal : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? Colors.teal.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.2),
                blurRadius: isSelected ? 6 : 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            'الكل',
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade800,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  // دالة مساعدة لبناء شريحة الفئة
  Widget _buildCategoryChip(AllStoresController controller, CategoryModel category) {
    final isSelected = controller.selectedCategory.value == category;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          final isCurrentlySelected = controller.selectedCategory.value == category;
          if (isCurrentlySelected) {
            // إذا ضغط على نفس الفئة -> الغي الفلتر ورجع كل المتاجر
            controller.applyFilterWithLoading(null);
          } else {
            // غير الفئة
            controller.applyFilterWithLoading(category);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.teal : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
              BoxShadow(
                color: Colors.teal.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              )
            ]
                : [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 3,
                offset: const Offset(0, 1),
              )
            ],
          ),
          child: Row(
            children: [
              // صورة الفئة
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.grey.shade300,
                    width: 1.5,
                  ),

                ),child:  ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: CustomImage( image: category.imageUrl!,)),
              ),
              const SizedBox(width: 6),
              // اسم الفئة
              Text(
                category.name!,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade800,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}