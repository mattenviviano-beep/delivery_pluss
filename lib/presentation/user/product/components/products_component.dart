import 'package:delivery_plus/presentation/user/product/components/product_user_component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/product_user_controller.dart';

class ProductComponent extends StatelessWidget {
  const ProductComponent({
    super.key,
  });


  @override
  Widget build(BuildContext context) {
    final ProductUserController controller=Get.put(ProductUserController());

    return Expanded(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Obx(() {
          if (controller.waitProduct.value &&
              controller.currentPage == 1) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.productList.isEmpty) {
            return const Center(
              child: Text(
                "لا توجد منتجات متوفرة حاليًا.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: GridView.builder(
              controller: controller.scroll,
              itemCount: controller.productList.length + 1,
              itemBuilder: (BuildContext context, int index) {
                if (index < controller.productList.length) {
                  return ProductUserComponent(
                    productModel: controller.productList[index],
                  );
                } else {
                  if (controller.hasMode == null)
                    return SizedBox();
                  else
                    return Center(
                      child: CircularProgressIndicator(),
                    );
                }
              }, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2,  crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.8,),
            ),
          );
        }),
      ),
    );
  }
}