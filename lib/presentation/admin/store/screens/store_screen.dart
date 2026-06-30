import 'package:cached_network_image/cached_network_image.dart';
import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/core/not_found.dart';
import 'package:delivery_plus/presentation/admin/store/controller/store_controller.dart';
import 'package:delivery_plus/presentation/admin/store/model/store_model.dart';
import 'package:delivery_plus/presentation/admin/store/screens/add_store_screen.dart';
import 'package:delivery_plus/widgets/custom_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../main.dart';


class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // StoreController controller = Get.put(StoreController());
    final StoreController controller = Get.put(StoreController(), permanent: false);

    return Scaffold(
      // appBar: AppBar(
      //
      //   title: Text("إدارة المتاجر"),
      // ),
      floatingActionButton: FloatingActionButton.extended(
          label: Text('إضافة متجر'),
          onPressed: () {
            Get.to(AddStoreScreen());
          }),
      body: Obx(() {
        // Show loading indicator while fetching data
        if (controller.waitStoreList.value && controller.currentPage == 1) {
          return Center(child: CircularProgressIndicator());
        } else if (controller.storeList.length == 0)
          return NotFound(txt: 'لا يوجد متاجر');

        return Directionality(
          textDirection: TextDirection.rtl,
          child: RefreshIndicator(
            onRefresh: () async {
              controller.storeList = [];
              controller.currentPage = 1;
              controller.getStores();
            },
            child: ListView.builder(
              controller: controller.scroll,
              itemCount: controller.storeList.length + 1,
              itemBuilder: (BuildContext context, int index) {
                // Get the store at index
                if (index < controller.storeList.length) {
                  var store = controller.storeList[index];
                  return GestureDetector(
                      onTap: () {
                        Get.to(() => AddStoreScreen(
                              storeModel: store,
                            ));
                      },
                      child: StoreComponent(store: store));
                } else {
                  if (controller.hasMode == null) {
                    return const SizedBox();
                  } else {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                }
              },
            ),
          ),
        );
      }),
    );
  }
}

class StoreComponent extends StatelessWidget {
  const StoreComponent({
    super.key,
    required this.store,
  });

  final StoreModel store;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Store Image with improved styling
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Hero(
                  tag: 'store-${store.id}',
                  child: CustomImage(image: store.imageUrl!),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Store Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Store name and location
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          store.name!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                    ],
                  ),



                  const SizedBox(height: 5),

                  // Categories with improved styling
                  Text(
                    'التصنيفات',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 6),
                  if(store.categories!=null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: store.categories!.map<Widget>((category) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.category, size: 14, color: Colors.orange[700]),
                            const SizedBox(width: 4),
                            Text(
                              category.name!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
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

// Placeholder for your CustomImage widget

