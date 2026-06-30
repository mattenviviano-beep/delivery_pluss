import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/colors.dart';
import '../../../../main.dart';
import '../../../../widgets/custom_image.dart';
import '../controller/order_driver_controller.dart';
import '../model/order_driver_model.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderDriverModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final OrderDriverController controller = Get.find<OrderDriverController>();

    return Scaffold(
      appBar: AppBar(
        title: Text("تفاصيل الطلب #${order.id}"),
        backgroundColor: AppColors.secondColor,
        foregroundColor: AppColors.whiteColor,
        elevation: 4,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.secondColor.withOpacity(0.03),
              AppColors.primaColor.withOpacity(0.05),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderStatusCard(order),
                const SizedBox(height: 20),
                _buildInfoSection(order),
                const SizedBox(height: 20),
                _buildProductsSection(order),
                const SizedBox(height: 20),
                _buildPriceSummary(order),
                const SizedBox(height: 20),
                _buildStatusButtons(order, controller),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: (order.addressLink != null)
          ? Container(
        margin: const EdgeInsets.only(bottom: 40),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Row(
          children: [
            if (order.addressLink != null)
              Expanded(
                child: _buildMapButton(order),
              ),
          ],
        ),
      )
          : null,
    );
  }

  Widget _buildOrderStatusCard(OrderDriverModel order) {
    final statusInfo = _getStatusInfo(order.status);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      shadowColor: AppColors.secondColor.withOpacity(0.2),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              statusInfo.color.withOpacity(0.1),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusInfo.color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusInfo.icon,
                  size: 24,
                  color: statusInfo.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "حالة الطلب",
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.grey.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getStatusText(order.status),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: statusInfo.color,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusInfo.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: statusInfo.color.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  "طلب #${order.id}",
                  style: TextStyle(
                    color: statusInfo.color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(OrderDriverModel order) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: AppColors.secondColor.withOpacity(0.2),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              AppColors.primaColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.info_outline,
                      size: 20,
                      color: AppColors.primaColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "معلومات الطلب",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoRow(Icons.calendar_today, "تاريخ الطلب", order.createdAt!.substring(0,10) ?? "غير محدد"),
              _buildInfoRow(Icons.update, "تاريخ التحديث", order.updatedAt!.substring(0,10) ?? "غير محدد"),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_outline,
                      size: 20,
                      color: AppColors.primaColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "معلومات العميل",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoRow(Icons.person, "الاسم", order.userName ?? "زبون"),
              if (order.address != null)
                _buildInfoRow(Icons.location_on, "العنوان", order.address!),
              if (order.notes != null && order.notes!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primaColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.note,
                            size: 20,
                            color: AppColors.primaColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          "ملاحظات",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.splash,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        order.notes!,
                        style: TextStyle(color: AppColors.grey),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.grey.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsSection(OrderDriverModel order) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: AppColors.secondColor.withOpacity(0.2),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              AppColors.primaColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.shopping_bag,
                      size: 20,
                      color: AppColors.primaColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "المنتجات",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (order.orderItems != null && order.orderItems!.isNotEmpty)
                Column(
                  children: order.orderItems!
                      .map((item) => _buildProductItem(item))
                      .toList(),
                )
              else
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.shopping_bag_outlined,
                          size: 40, color: AppColors.grey.withOpacity(0.5)),
                      const SizedBox(height: 8),
                      Text("لا توجد منتجات في هذا الطلب",
                          style: TextStyle(color: AppColors.grey)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductItem(OrderItems item) {
    final product = item.product;
    final store = product?.store;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(  width: 50,
            height: 50,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomImage(
                image:  product?.imageUrl ??
                    "https://deliveryplus1.com/img/default-ad.jpg",

              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.name ?? "منتج غير معروف",
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  "الكمية: ${item.quantity ?? 0} × ${item.price ?? "0"} ل.ت",
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  "من: ${store?.name ?? "متجر غير معروف"}",
                  style: TextStyle(color: AppColors.primaColor, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummary(OrderDriverModel order) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: AppColors.secondColor.withOpacity(0.2),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              AppColors.primaColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.receipt,
                      size: 20,
                      color: AppColors.primaColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "ملخص السعر",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildPriceRow("سعر المنتجات", "${order.productsTotalPrice ?? 0} ل.ت"),
              _buildPriceRow("رسوم التوصيل", "${order.deliveryFee ?? 0} ل.ت"),
              const Divider(),
              _buildPriceRow(
                "المجموع الكلي",
                "${order.orderTotalPrice ?? 0} ل.ت",
                isTotal: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceRow(String title, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppColors.secondColor : AppColors.blackColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButtons(OrderDriverModel order, OrderDriverController controller) {
    return Obx(() => Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: AppColors.secondColor.withOpacity(0.2),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              AppColors.primaColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.settings,
                      size: 20,
                      color: AppColors.primaColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "تغيير حالة الطلب",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildStatusButton("قيد المعالجة", "processing", order, controller,
                      color: AppColors.primaColor, icon: Icons.settings),
                  _buildStatusButton("في الطريق", "on_the_way", order, controller,
                      color: AppColors.thirdColor, icon: Icons.directions_car),
                  _buildStatusButton("مكتمل", "completed", order, controller,
                      color: Colors.green, icon: Icons.check_circle),
                ],
              ),
            ],
          ),
        ),
      ),
    ));
  }

  Widget _buildStatusButton(String text, String status, OrderDriverModel order,
      OrderDriverController controller, {required Color color, required IconData icon}) {
    bool isCurrentStatus = order.status == status;
    bool isLoading = controller.isLoadingPatch.value;

    return ElevatedButton.icon(
      onPressed: (isLoading || isCurrentStatus)
          ? null
          : () => _changeOrderStatus(status, text, order.id!, controller),
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: isCurrentStatus ? Colors.grey : color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildMapButton(OrderDriverModel order) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.map, size: 20),
      label: const Text("فتح الخريطة"),
      onPressed: () async {
        final Uri url = Uri.parse(order.addressLink!);
        if (await canLaunchUrl(url)) {
          await launchUrl(url);
        } else {
          Get.snackbar(
            "خطأ",
            "تعذر فتح الرابط",
            backgroundColor: AppColors.error,
            colorText: Colors.white,
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.thirdColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> _changeOrderStatus(String status, String statusText,
      int orderId, OrderDriverController controller) async {
    try {
      await controller.patchOrders(orderId, status);

      Get.snackbar(
        "تم التحديث",
        "تم تغيير حالة الطلب إلى $statusText",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // تحديث البيانات بعد التغيير
      Get.back(result: true); // إرجاع نتيجة للتحديث في الشاشة السابقة
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "فشل في تغيير حالة الطلب",
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case "processing": return "قيد المعالجة";
      case "on_the_way": return "في الطريق";
      case "completed": return "مكتمل";
      default: return "غير محدد";
    }
  }

  StatusInfo _getStatusInfo(String? status) {
    switch (status) {
      case "completed":
        return StatusInfo(Colors.green, Icons.check_circle);
      case "on_the_way":
        return StatusInfo(AppColors.thirdColor, Icons.directions_car);
      case "rejected":
        return StatusInfo(AppColors.error, Icons.cancel);
      case "processing":
        return StatusInfo(AppColors.primaColor, Icons.access_time);
      default:
        return StatusInfo(AppColors.secondColor, Icons.info);
    }
  }
}

class StatusInfo {
  final Color color;
  final IconData icon;

  StatusInfo(this.color, this.icon);
}