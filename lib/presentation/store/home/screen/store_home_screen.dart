import 'package:delivery_plus/presentation/admin/store/controller/store_controller.dart';
import 'package:delivery_plus/presentation/store/search/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../product_management/screen/add_product_screen.dart';
import '../controller/store_home_controller.dart';

class StoreHomeScreen extends StatelessWidget {
  const StoreHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    StoreHomeController controller = Get.put(StoreHomeController());
    return Scaffold(
      body: GetBuilder<StoreHomeController>(
          builder: (controller) {
            return controller.screens[controller.index];
          }
      ),
      bottomNavigationBar: GetBuilder<StoreHomeController>(builder: (logic) {
        return BottomNavigationBar(
          currentIndex: logic.index,
          onTap: (i) {
            controller.index = i;
            controller.update();
          },
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_basket_outlined),
              label: 'المنجات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.details_rounded),
              label: 'تفاصيل المتجر',
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.to(AddProductScreen(isSearch: false,));
        },
        label: const Text('إضافة منتج'),
      ),
      appBar: AppBar(title: Text('كل المنتجات'),actions: [
        IconButton(onPressed: (){
        Get.to(SearchProductScreen());
      }, icon: Icon(Icons.search))],),
    );
  }
}
