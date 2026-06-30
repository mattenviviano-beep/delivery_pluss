
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/api_connect.dart';
import '../../../../core/colors.dart';
import '../../../store/product_management/model/product_management_model.dart';


class AddToCardItem extends StatefulWidget {
  const AddToCardItem({
    super.key, required this.x, required this.inCart, required this.id,
  });
final bool inCart;
final int id;
final bool x;
  @override
  State<AddToCardItem> createState() => _AddToCardItemState();
}

class _AddToCardItemState extends State<AddToCardItem> {
  int i = 0;
  bool isLoading = false;

  Future<bool> checkInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    if (i == 0) {
      return InkWell(
        onTap: () => setState(() => i++),
        child: Container(
          height: isSmallScreen ? 28 : 32,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: AppColors.primaColor,
          ),
          child: Center(
            child:widget.inCart
                ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_shopping_cart,
                    size: isSmallScreen ? 12 : 14),
                const SizedBox(width: 4),
                Text(
                  'زيادة',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 10 : 12,
                    color: AppColors.whiteColor,
                  ),
                )
              ],
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shopping_cart_checkout_sharp,
                    size: isSmallScreen ? 12 : 14,
                    color: AppColors.whiteColor),
                const SizedBox(width: 4),
                Text(
                  'إضافة',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 10 : 12,
                    color: AppColors.whiteColor,
                  ),
                )
              ],
            ),
          ),
        ),
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Edit button
          if(widget.x)
          GestureDetector(
            onTap: () => _showEditDialog(context),
            child: Container(
              height: isSmallScreen ? 24 : 28,
              width: isSmallScreen ? 24 : 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange,
              ),
              child: Icon(Icons.edit,
                  color: Colors.white,
                  size: isSmallScreen ? 12 : 14),
            ),
          ),
          const SizedBox(width: 2),
          // Decrease button
          InkWell(
            onTap: () => setState(() => i--),
            child: Container(
              height: isSmallScreen ? 24 : 28,
              width: isSmallScreen ? 24 : 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange,
              ),
              child: Icon(i < 2 ? Icons.delete : Icons.remove,
                  color: Colors.white,
                  size: isSmallScreen ? 12 : 14),
            ),
          ),
          const SizedBox(width: 2),
          // Quantity display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '$i',
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 2),
          // Increase button
          InkWell(
            onTap: () => setState(() => i++),
            child: Container(
              height: isSmallScreen ? 24 : 28,
              width: isSmallScreen ? 24 : 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange,
              ),
              child: Icon(Icons.add,
                  color: Colors.white,
                  size: isSmallScreen ? 12 : 14),
            ),
          ),
          const SizedBox(width: 4),
          // Add to cart button
          InkWell(
            onTap: isLoading ? null : () => _addToCart(context,widget.id,widget.inCart),
            child: Container(
              height: isSmallScreen ? 28 : 32,
              width: isSmallScreen ? 50 : 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: isLoading ? Colors.grey : AppColors.primaColor,
              ),
              child: Center(
                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 1.5,
                )
                    : Text(
                  'تأكيد',
                  style: TextStyle(
                    color: AppColors.whiteColor,
                    fontSize: isSmallScreen ? 10 : 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
  }

  void _showEditDialog(BuildContext context) {
    TextEditingController controllerEdit = TextEditingController();
    showDialog(
      context: context,
      builder: (_) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إجمالي العدد',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            content: TextField(
              controller: controllerEdit,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'أدخل العدد الجديد',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('رجوع', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    i = int.tryParse(controllerEdit.text) ?? i;
                  });
                  Navigator.pop(context);
                },
                child: const Text('موافق'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addToCart(BuildContext context,id,inCart) async {
    setState(() => isLoading = true);

    bool hasInternet = await checkInternetConnection();
    if (!hasInternet) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يوجد اتصال بالإنترنت'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final response = await ApiConnect().postData('cart', {
        "product_id":id!.toString(),
        "quantity": i.toString()
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          i = 0;
       inCart = true;
        });
      } else {
        _showErrorMessage(context, jsonDecode(response.body)['message']);
      }
    } catch (error) {
      _showErrorMessage(context, 'تحقق من الاتصال');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showErrorMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}

