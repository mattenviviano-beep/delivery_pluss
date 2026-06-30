import 'dart:convert';
import 'dart:io';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/user/product/controller/product_user_controller.dart';
import 'package:delivery_plus/widgets/custom_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/colors.dart';
import '../../../store/product_management/model/product_management_model.dart';
import '../screen/product_details_screen.dart';
import 'add_to_card_item.dart';

class ProductUserComponent extends StatelessWidget {
  final ProductModel productModel;

  const ProductUserComponent({
    Key? key,
    required this.productModel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(() => ProductDetailsScreen(product: productModel));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة المنتج
            Expanded(
              child: Stack(
                children: [
                  // الصورة الأساسية
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      // height: 120,
                      child: ColorFiltered(
                        colorFilter: productModel.isAvailable == 1
                            ? const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.multiply,
                        )
                            : const ColorFilter.mode(
                          Colors.grey,
                          BlendMode.saturation,
                        ),
                        child: CustomImage(image: productModel.imageUrl!),
                      ),
                    ),
                  ),
              
                  // شارة "غير متوفر"
                  if (productModel.isAvailable != 1)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'غير متوفر',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
              
                  // أيقونة القلب للمفضلة (اختياري)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: EdgeInsets.all(3),
                      decoration: BoxDecoration(color: AppColors.whiteColor,borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        productModel.offer==null? '${productModel.priceWithProfit!}': '${productModel.offer!.newPrice}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: productModel.offer==null?AppColors.primaColor:Colors.redAccent,
                        ),
                      ),
                    ),
                  ),
                  if(productModel.offer!=null)
              
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color:AppColors.thirdColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'عرض خاص',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // معلومات المنتج
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اسم المنتج
                  Text(
                    productModel.name!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // وصف المنتج
                  Text(
                    productModel.description!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 6),

                  if (productModel.isAvailable == 1)
                  AddToCardItem(  x: false, id: productModel.id!, inCart: productModel.inCart!,),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
