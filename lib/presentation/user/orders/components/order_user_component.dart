import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/widgets/custom_image.dart';
import 'package:flutter/material.dart';
import '../model/card_order_model.dart';


class OrderUserComponent extends StatefulWidget {
  const OrderUserComponent({
    super.key,
    required this.order,
  });

  final CardOrderModel order;

  @override
  State<OrderUserComponent> createState() => _OrderUserComponentState();
}

class _OrderUserComponentState extends State<OrderUserComponent> {
  bool _expanded = false;
  late IconData icon;
  late Color iconColor;
  String status = '';

  @override
  Widget build(BuildContext context) {
    // تحديد الأيقونة واللون بناءً على حالة الطلب
    switch (widget.order.status) {
      case 'pending':
        icon = Icons.access_time;
        iconColor = Colors.deepOrange;
        status = 'قيد الانتظار';
        break;
      case 'processing':
        icon = Icons.autorenew;
        iconColor = Colors.blue;
        status = 'قيد المعالجة';
        break;
      case 'on_the_way':
        icon = Icons.motorcycle;
        iconColor = Colors.purple;
        status = 'في الطريق';
        break;
      case 'completed':
        icon = Icons.check_circle;
        iconColor = Colors.green;
        status = 'مكتمل';
        break;
      case 'rejected':
        icon = Icons.cancel;
        iconColor = Colors.red;
        status = 'ملغي';
        break;
      default:
        icon = Icons.help_outline;
        iconColor = Colors.grey;
        status = 'غير معروف';
    }

    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text('رقم الطلب #${widget.order.id}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الاجمالي: ${widget.order.orderTotalPrice} LT'),
                Row(
                  children: [
                    Icon(icon, color: iconColor, size: 13),
                    Text('  الحالة: $status'),
                  ],
                ),
              ],
            ),
            trailing: Icon(
              !_expanded
                  ? Icons.keyboard_arrow_left_sharp
                  : Icons.keyboard_arrow_down_outlined,
              color: AppColors.grey,
            ),
            onTap: () {
              setState(() {
                _expanded = !_expanded;
              });
            },
          ),

          // تفاصيل الطلب
          AnimatedContainer(
            width: double.infinity,
            duration: const Duration(milliseconds: 150),
            height: _expanded
                ? 120 + ((widget.order.orderItems?.length ?? 0) * 80).toDouble()
                : 0,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الاسم: ${widget.order.userName ?? "غير متوفر"}'),
                  Text('العنوان: ${widget.order.address ?? "غير متوفر"}'),
                  Text('الملاحظات: ${widget.order.notes ?? "لا توجد ملاحظات"}'),
                  const SizedBox(height: 10),

                  // عرض العناصر
                  ...(widget.order.orderItems ?? []).map((item) {
                    return Card(
                      color: const Color(0xfffdf9ed),
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      child: ListTile(
                        leading: SizedBox(
                          width: 50,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CustomImage(
                              image: item.product?.imageUrl ??
                                  "https://via.placeholder.com/50",
                            ),
                          ),
                        ),
                        title: Text(item.product?.name ?? 'منتج غير معروف'),
                        subtitle: Text('الكمية: ${item.quantity}'),
                        trailing: Text('${item.price ?? "0"} LT'),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

