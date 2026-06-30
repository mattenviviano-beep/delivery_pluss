// controller/gift_controller.dart
import 'dart:convert';
import 'dart:io';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class GiftController extends GetxController {
  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController chanceController = TextEditingController();

  // State
  final Rx<File?> selectedImage = Rx<File?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Dependencies
  final ImagePicker _imagePicker = ImagePicker();
  final ApiConnect _apiConnect = ApiConnect();

  @override
  void onClose() {
    nameController.dispose();
    priceController.dispose();
    chanceController.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        selectedImage.value = File(pickedFile.path);
        errorMessage.value = '';
      }
    } catch (e) {
      _showError('فشل في اختيار الصورة: ${e.toString()}');
    }
  }

  Future<GiftAddResult> addGift(int id) async {
    // Validation
    if (!_validateForm()) {
      return GiftAddResult.failure('يرجى ملء جميع الحقول المطلوبة');
    }

    if (selectedImage.value == null) {
      return GiftAddResult.failure('يرجى اختيار صورة للهدية');
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _apiConnect.postDataFile(
        'admin/goals/$id/gifts',
        {
          'name': nameController.text.trim(),
          'price': priceController.text.trim(),
          'chance_percentage': chanceController.text.trim(),
        },
        file: selectedImage.value!,
      );

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  bool _validateForm() {
    return nameController.text.trim().isNotEmpty &&
        priceController.text.trim().isNotEmpty &&
        chanceController.text.trim().isNotEmpty;
  }

  GiftAddResult _handleResponse(response) {
    try {
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSuccess(data['message'] ?? 'تمت إضافة الهدية بنجاح');
        selectedImage.value=null;
        return GiftAddResult.success();
      } else {
        final error = data['message'] ?? 'حدث خطأ أثناء الإضافة';
        _showError(error);
        return GiftAddResult.failure(error);
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  GiftAddResult _handleError(dynamic e) {
    final error = 'فشل الاتصال بالخادم: ${e.toString()}';
    _showError(error);
    return GiftAddResult.failure(error);
  }

  void _showSuccess(String message) {
    Get.showSnackbar(
      GetSnackBar(
        message: message,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.green,
        borderRadius: 8,
        margin: const EdgeInsets.all(8),
      ),
    );

    // Navigate back after success
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (Get.isSnackbarOpen) {
        Get.back();
      }
    });
  }

  void _showError(String message) {
    Get.showSnackbar(
      GetSnackBar(
        message: message,
        duration: const Duration(seconds: 4),
        backgroundColor: Colors.red,
        borderRadius: 8,
        margin: const EdgeInsets.all(8),
      ),
    );
  }
}

class GiftAddResult {
  final bool isSuccess;
  final String? message;

  GiftAddResult._({required this.isSuccess, this.message});

  factory GiftAddResult.success() => GiftAddResult._(isSuccess: true);

  factory GiftAddResult.failure(String message) =>
      GiftAddResult._(isSuccess: false, message: message);
}