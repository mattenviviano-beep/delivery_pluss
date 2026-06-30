import 'dart:convert';

import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/store/model/list_model.dart';
import 'package:delivery_plus/presentation/store/search/search_screen.dart';
import 'package:delivery_plus/presentation/user/product/controller/product_user_controller.dart';
import 'package:delivery_plus/widgets/custom_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/colors.dart';
import '../../../admin/store/model/store_model.dart';
import '../../cart/screen/cart_screen.dart';
import '../../search/product_search.dart';
import '../components/products_component.dart';

class ProductUserScreen extends StatelessWidget {
  ProductUserScreen({super.key, required this.store});

  final StoreModel store;
  final ProductUserController controller = Get.put(ProductUserController());

  @override
  Widget build(BuildContext context) {
    controller.id = store.id!;

    controller.getAllProduct();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaColor,
        title: Text(store.name ?? "تفاصيل المتجر"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart),
            onPressed: () {
              Get.to(CartScreen());
            },
          ),IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
               Get.to(SearchProductScreen1(id: store.id!,));
            },
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // عرض تفاصيل المتجر
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // عرض الصورة مع تأثير Hero
                    Hero(
                      tag: 'store-${store.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          height: 170,
                          child: CustomImage(image: store.imageUrl!),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    if (store.description != null)
                      Text(
                        '   ${store.description!}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            // قائمة المنتجات
            Labels(id: store.id!, list: store.labels!,),
            ///////////////////////////////////////////////////////////
            ProductComponent(),
          ],
        ),
      ),
    );
  }
}
class Labels extends StatefulWidget {
  const Labels({super.key, required this.id,required this.list});

  final int id;
 final List<ListModel> list;
  @override
  State<Labels> createState() => _LabelsState();
}

class _LabelsState extends State<Labels> {


  @override
  void initState() {
    super.initState();
  }


  @override
  Widget build(BuildContext context) {

    if (widget.list.isEmpty) {
      return const Center(child: Text('لا توجد تسميات حالياً'));
    }
    final ProductUserController controller = Get.put(ProductUserController());
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.list.length+1,
        itemBuilder: (context, index) {
          if(index== 0) {
            return InkWell(
              onTap: () {
                controller.label=null;
                controller.getAllProduct();
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blueAccent),
                ),
                child: Center(
                  child: Text(
                    'الكل',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            );
          }
          final label = widget.list[index-1];
          return InkWell(
            onTap: () {
              print('_LabelsState.build');
              controller.label=widget.list[index-1].id!;
              controller.getAllProduct();
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              decoration: BoxDecoration(
                color: Colors.deepOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blueAccent),
              ),
              child: Center(
                child: Text(
                  label.name!,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}