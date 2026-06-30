import 'package:cached_network_image/cached_network_image.dart';
import 'package:delivery_plus/presentation/auth/controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../../../widgets/button_widget.dart';
import '../../../../widgets/custom_image.dart';
import '../controller/details_controller.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DetailsController());
AuthController authController=Get.put(AuthController());
    return Directionality(
      textDirection: TextDirection.rtl, // <-- RTL
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.storeDetails.value == null) {
          return const Center(child: Text("لا توجد بيانات"));
        }

        final store = controller.storeDetails.value!;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- صورة المتجر ---
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: store.imageUrl != null && store.imageUrl!.isNotEmpty
                      ? CustomImage(
                    image:     store.imageUrl!,
                  )
                      : _imagePlaceholder(),
                ),
              ),

              const SizedBox(height: 16),

              // --- اسم المتجر والمعلومات ---
              // Row(
              //   crossAxisAlignment: CrossAxisAlignment.start,
              //   children: [
              //     Expanded(
              //       child: Column(
              //         crossAxisAlignment: CrossAxisAlignment.start,
              //         children: [
              //           Text(store.name ?? '',
              //               style: const TextStyle(
              //                   fontSize: 22, fontWeight: FontWeight.bold)),
              //           const SizedBox(height: 6),
              //           Text(store.description != null &&
              //               store.description!.isNotEmpty
              //               ? _shortText(store.description!, 120)
              //               : 'لا يوجد وصف'),
              //         ],
              //       ),
              //     ),
              //     const SizedBox(width: 8),
              //
              //
              //
              //   ],
              // ),

              const SizedBox(height: 16),

              // --- مالك المتجر ---
              if (store.user != null)
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      radius: 26,
                      child: Text(
                        _initials(store.user!.name),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(store.user!.name ?? ''),
                    subtitle: Text(store.user!.email ?? ''),
                    trailing: _statBox( '${store.profitPercentage ?? '-'}%'),
                  ),
                ),
              const SizedBox(height: 16),
              Obx(() {
                if(authController.loginWait.value)
                  return Center(child: CircularProgressIndicator());
                return ButtonWidget(
                  text: 'تسجيل خروج',
                  onTap: () {
                    authController.logout();
                  },
                );
              }),
              const SizedBox(height: 12),

              // --- الأقسام ---
              const Text('الأقسام',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (store.categories != null && store.categories!.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: store.categories!.map((cat) {
                    return Chip(
                      avatar: cat.imageUrl != null &&
                          cat.imageUrl!.isNotEmpty
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          cat.imageUrl!,
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) =>
                          const Icon(Icons.category, size: 18),
                        ),
                      )
                          : const Icon(Icons.category, size: 18),
                      label: Text(cat.name ?? ''),
                    );
                  }).toList(),
                )
              else
                const Text('لا يوجد أقسام'),

              const SizedBox(height: 16),

              // --- الوصف ---



              const Text('الطلبات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              Obx(() {
                if (controller.isLoading2.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.orderUserForStoreModel.isEmpty) {
                  return const Text("لا توجد طلبات");
                }
                return Column(
                  children:
                  controller.orderUserForStoreModel.map((order) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("طلب رقم #${order.id ?? '-'}",
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text("المستخدم: ${order.userName ?? '-'}"),
                            Text("الحالة: ${order.status ?? '-'}"),
                            Text("ملاحظات: ${order.notes ?? '-'}"),
                            const Divider(),
                            if (order.orderItems != null &&
                                order.orderItems!.isNotEmpty)
                              Column(
                                children: order.orderItems!.map((item) {
                                  return ListTile(
                                    leading: item.product?.imageUrl != null
                                        ? SizedBox( width: 40,
                                      height: 40,
                                          child: CustomImage(
                                          image:   item.product!.imageUrl!,


                                          ))
                                        : const Icon(
                                        Icons.image_not_supported),
                                    title: Text(item.product?.name ?? ''),
                                    subtitle: Text(
                                        "الكمية: ${item.quantity ?? 0} • السعر: ${item.price ?? '-'}"),
                                    trailing: Text(
                                      "${item.profitPercentage ?? '-'}%",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  );
                                }).toList(),
                              )
                            else
                              const Text("لا توجد عناصر في هذا الطلب"),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        );
      }),
    );
  }

  // small helpers
  static Widget _imagePlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image_not_supported,
            size: 56, color: Colors.black26),
      ),
    );
  }

  static String _shortText(String text, int maxChars) {
    if (text.length <= maxChars) return text;
    return text.substring(0, maxChars).trim() + '...';
  }

  static String _initials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) +
        parts.last.substring(0, 1))
        .toUpperCase();
  }

  static Widget _statBox( String value) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
