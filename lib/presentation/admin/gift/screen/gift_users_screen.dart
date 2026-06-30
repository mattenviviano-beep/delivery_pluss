import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controller/gitf_controller.dart';

class GiftUsersScreen extends StatelessWidget {
  final int id;
  GiftUsersScreen({super.key, required this.id});

  final GiftController controller = Get.put(GiftController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة هدية'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildBody() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildImagePicker(),
            const SizedBox(height: 24),
            Expanded(
              child: _buildForm(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Obx(() {
        if (controller.isLoading.value) {
          return _buildLoadingIndicator();
        }
        return _buildImageContent();
      }),
    );
  }

  Widget _buildLoadingIndicator() {
    return const SizedBox(
      height: 180,
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildImageContent() {
    return GestureDetector(
      onTap: () => controller.pickImage(),
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade50,
        ),
        child: Obx(() {
          if (controller.selectedImage.value != null) {
            return _buildSelectedImage();
          }
          return _buildPlaceholder();
        }),
      ),
    );
  }

  Widget _buildSelectedImage() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            controller.selectedImage.value!,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildErrorImage();
            },
          ),
        ),
        _buildChangeImageButton(),
      ],
    );
  }

  Widget _buildErrorImage() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 40),
            SizedBox(height: 8),
            Text('خطأ في تحميل الصورة', style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }

  Widget _buildChangeImageButton() {
    return Positioned(
      bottom: 8,
      left: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit, color: Colors.white, size: 16),
            SizedBox(width: 4),
            Text(
              'تغيير الصورة',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
        SizedBox(height: 8),
        Text(
          'اضغط لاختيار صورة الهدية',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
        SizedBox(height: 4),
        Text(
          'الحجم المقترح: 1:1',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        _buildTextField(
          controller: controller.nameController,
          label: 'اسم الهدية',
          icon: Icons.card_giftcard,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال اسم الهدية';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: controller.priceController,
          label: 'السعر',
          icon: Icons.attach_money,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال السعر';
            }
            if (double.tryParse(value) == null) {
              return 'يرجى إدخال سعر صحيح';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: controller.chanceController,
          label: 'كم قطعة متوفر',
          icon: Icons.percent,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال نسبة الفوز';
            }
            final percentage = double.tryParse(value);
            if (percentage == null || percentage < 0 || percentage > 100) {
              return 'يجب أن تكون النسبة بين 0 و 100';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        _buildInfoCard(),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Theme.of(Get.context!).primaryColor),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(Icons.info, color: Colors.blue.shade700),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'تأكد من صحة البيانات قبل الإضافة',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Obx(() {
      return FloatingActionButton.extended(
        onPressed: controller.isLoading.value ? null : () => _addGift(id),
        backgroundColor: controller.isLoading.value
            ? Colors.grey
            : Theme.of(Get.context!).primaryColor,
        foregroundColor: Colors.white,
        icon: controller.isLoading.value
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : const Icon(Icons.check),
        label: controller.isLoading.value
            ? const Text('جاري الإضافة...')
            : const Text('إضافة الهدية'),
      );
    });
  }

  Future<void> _addGift(int id) async {
    final result = await controller.addGift(id);

    if (result.isSuccess) {
      _resetForm();
    }
  }

  void _resetForm() {
    controller.nameController.clear();
    controller.priceController.clear();
    controller.chanceController.clear();
  }
}