import 'dart:io';

import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/admin/store/components/category_widget.dart';
import 'package:delivery_plus/presentation/admin/store/controller/add_store_controller.dart';
import 'package:delivery_plus/presentation/admin/store/controller/store_controller.dart';
import 'package:delivery_plus/presentation/admin/store/model/store_model.dart';
import 'package:delivery_plus/widgets/button_widget.dart';
import 'package:delivery_plus/widgets/custom_image.dart';
import 'package:delivery_plus/widgets/text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';

import '../../stats/controller/stats_controller.dart';
import '../components/date_filter_component.dart';
import '../components/user_combo_box.dart';

class AddStoreScreen extends StatefulWidget {
  AddStoreScreen({super.key, this.storeModel, });

  StoreModel? storeModel;

  @override
  State<AddStoreScreen> createState() => _AddStoreScreenState();
}

class _AddStoreScreenState extends State<AddStoreScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  final ImageCropper _cropper = ImageCropper();
  StoreController storeController = Get.find();
  final StatsController statsController = Get.put(StatsController());

  DateTime? startDate;
  DateTime? endDate;
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path); // تحديث الصورة بعد الاختيار
      });
    }
  }
  Future<void> _pickDate({required bool isStart}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });

      // Refresh stats when date changes
      if (widget.storeModel != null) {
        statsController.getSalesProfitStats(
          from: startDate,
          to: endDate,
          storeId: widget.storeModel!.id!,
        );
      }
    }
  }
  @override
  void initState() {
    super.initState();
    // statsController.getSalesProfitStats(storeId: widget.storeModel!.id!);
    // Load initial stats if storeModel exists
    if (widget.storeModel != null) {
      statsController.getSalesProfitStats(storeId: widget.storeModel!.id!);
    }
  }
  Future<void> _cropImage() async {
    if (_image != null) {
      final croppedFile = await _cropper.cropImage(
        sourcePath: _image!.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'قص الصورة',
            toolbarColor: Colors.deepOrange,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.ratio3x2,
            lockAspectRatio: false,
          ),
        ],
      );

      if (croppedFile != null) {
        setState(() {
          _image = File(croppedFile.path); // تحديث الصورة بعد القص
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    TextEditingController nameController = TextEditingController();
    TextEditingController descriptionController = TextEditingController();
    TextEditingController profitPercentageController = TextEditingController();


    AddStoreController controller = Get.put(AddStoreController());
    if (widget.storeModel != null) {
      nameController.text = widget.storeModel!.name!;
      descriptionController.text = widget.storeModel!.description ?? '';
      profitPercentageController.text = widget.storeModel!.profitPercentage.toString() ?? '';
    }

    void _showBottomSheet() {
      showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return Container(
            height: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ListTile(
                  leading: Icon(Icons.camera_alt),
                  title: Text('استخدام الكاميرا'),
                  onTap: () {
                    _pickImage(ImageSource.camera);
                    Navigator.pop(context); // إغلاق الـ BottomSheet
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo_library),
                  title: Text('اختيار من الاستوديو'),
                  onTap: () {
                    _pickImage(ImageSource.gallery);
                    Navigator.pop(context); // إغلاق الـ BottomSheet
                  },
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title:  Text(widget.storeModel != null?'${widget.storeModel!.name}':'إضافة متجر'),
        actions: [
          if (widget.storeModel != null)
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) {
                    return AlertDialog(
                      title: Text('حذف المتجر'),
                      content: Text('هل تريد حذف المتجر؟'),
                      actions: [
                        Obx(() {
                          return TextButton(
                            onPressed: () {
                              storeController.deleteStore(
                                  context, widget.storeModel!.id!);
                            },
                            child: Text(
                              'حذف',
                              style: TextStyle(
                                  color: storeController
                                      .waitStoreList.value
                                      ? AppColors.grey
                                      : null),
                            ),
                          );
                        }),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('إلغاء'),
                        ),
                      ],
                    );
                  },
                );
              },
              icon: Icon(Icons.delete),
            )
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Obx(() {
            if (controller.wait.value != 2) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('اختر فئة:'),
                  CategoryWidget(
                    controller: controller,
                    category: widget.storeModel?.categories,
                  ),
                  SizedBox(height: 10),
                  GestureDetector(
                    onTap: _showBottomSheet,
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                      widget.storeModel != null && _image == null
                          ? Center(
                        child: CustomImage(image:  widget.storeModel!.imageUrl!),
                      )
                          : _image == null
                          ? const Center(child: Icon(Icons.camera_alt))
                          :
                      Center(
                        child: Stack(
                          alignment: AlignmentDirectional.center,
                          children: [
                            Image.file(
                              _image!,
                              fit: BoxFit.cover,
                            ),
                            if (_image != null)
                              Align(
                                alignment: Alignment.topRight,
                                child: IconButton(
                                  onPressed: _cropImage,
                                  icon: const Icon(Icons.edit),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  )
                  ,

                  SizedBox(height: 10),
                  if (widget.storeModel == null)
                    UserComboBox(
                      controller: controller,
                      user: widget.storeModel?.user,
                    ),
                  SizedBox(height: 10),
                  TextFieldWidget(
                      txt: 'محمد علي',
                      preIcon: Icons.person,
                      controller: nameController),
                  SizedBox(height: 10),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.description),
                      labelText: 'وصف ظهور المتجر',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),SizedBox(height: 10),
                  TextField(
                    controller: profitPercentageController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.percent),
                      labelText: 'النسبة المئوية',
                      border: OutlineInputBorder(),
                    ),

                  ),
                  SizedBox(height: 10),
                  Obx(() {
                    if (controller.loadingAdd.value) {
                      return Center(child: CircularProgressIndicator());
                    }
                    return ButtonWidget(
                      text: widget.storeModel == null ? 'إضافة' : 'تعديل',
                      onTap: () {
                        List<int> tempCategory = [];
                        for (int i = 0; i < controller.selectedCategories.length; i++) {
                          tempCategory.add(controller.selectedCategories[i].id!);
                        }
                        widget.storeModel == null
                            ? controller.addStore(
                            context,
                            name: nameController.text,
                            description: descriptionController.text,
                            userId: controller.selectUserWithoutStore!.id!,
                            file: _image!,
                            categories: tempCategory,
                            controller: storeController, profitPercentage: double.parse(profitPercentageController.text))
                            : controller.updateStore(
                            context,
                            name: nameController.text,
                            description: descriptionController.text,
                            userId: widget.storeModel!.id!,

                            file: _image,
                            categories: tempCategory,
                            controller: storeController, profitPercentage: double.parse(profitPercentageController.text));
                      },
                    );
                  }),
                  if (widget.storeModel != null) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const Text(
                      'إحصائيات الأرباح',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    // Date filter
                    dateComponent(),

                    const SizedBox(height: 10),

                    // Stats display
                    Obx(() {
                      if (statsController.salesProfitStatsLoading.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final stats = statsController.salesProfitStatsModel;
                      if (stats == null) {
                        return const Center(child: Text('لا توجد بيانات'));
                      }

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            children: [
                              _buildStatItem('إجمالي المبيعات مع الأرباح والتوصيل', stats.totalSalesWithProfitAndDelivery),
                              _buildStatItem('إجمالي المبيعات بدون أرباح وتوصيل', stats.totalSalesWithoutProfitAndDelivery),
                              _buildStatItem('إجمالي الأرباح من المنتجات فقط', stats.totalProfitFromProductsOnly),
                              _buildStatItem('إجمالي رسوم التوصيل', stats.totalDeliveryFeesCollected),
                              _buildStatItem('صافي الأرباح الإجمالية', stats.netTotalProfit),
                              _buildStatItem('عدد الطلبات المكتملة', stats.completedOrdersCount),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                  SizedBox(height: 50,)
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Row dateComponent() {
    return Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _pickDate(isStart: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child:  startDate != null?buildDateText(startDate):Text(
                             "من تاريخ",
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _pickDate(isStart: false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child:

                            endDate != null?buildDateText(endDate):Text(
                              "من تاريخ",
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
  }
  Widget _buildStatItem(String title, double? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            value?.toString() ?? '0',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
