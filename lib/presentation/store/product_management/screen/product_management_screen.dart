import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/colors.dart';
import '../../../../main.dart';
import '../../../../widgets/custom_image.dart';
import '../controller/product_management_controller.dart';
import '../model/product_management_model.dart';
import 'add_product_screen.dart';

class ProductManagementScreen extends StatelessWidget {
  const ProductManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductManagementController());
    return Obx(() {
      if (controller.isLoading.value && controller.currentPage == 1) {
        return const Center(child: CircularProgressIndicator());
      }
      return Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.builder(
          controller: controller.scroll,
          itemCount: controller.productList.length + 1,
          itemBuilder: (context, index) {
            if (index < controller.productList.length) {
              return InkWell(
                onTap: () => Get.to(
                  AddProductScreen(
                    productModel: controller.productList[index],
                    isSearch: false,
                  ),
                ),
                child: ProductCard(productModel: controller.productList[index]),
              );
            } else {
              return controller.hasMode == null
                  ? const SizedBox()
                  : const Center(child: CircularProgressIndicator());
            }
          },
        ),
      );
    });
  }
}

class ProductCard extends StatelessWidget {
  final ProductModel productModel;

  const ProductCard({super.key, required this.productModel});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox( width: 80,
              height: 80,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Hero(
                  tag: '${productModel.id}' ?? 'defaultTag',
                  child: CustomImage(
                    image:   productModel.imageUrl ?? '',


                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productModel.name ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    productModel.description ?? '',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'LT ${productModel.priceWithProfit ?? ''}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    productModel.isAvailable == 1 ? 'متوفر' : 'غير متوفر',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: productModel.isAvailable == 1
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
