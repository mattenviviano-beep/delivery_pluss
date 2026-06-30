import 'package:delivery_plus/presentation/store/label/controller/label_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../admin/store/model/list_model.dart';

class LabelScreen extends StatelessWidget {
  LabelScreen({super.key, required this.listModel});

  final List<ListModel> listModel;

  @override
  Widget build(BuildContext context) {
    final LabelController controller = Get.put(LabelController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.setSelectedFromProduct(listModel);
    });

    return SingleChildScrollView(
      child: Obx(
            () => Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: [
            ...controller.listModel.map(
                  (item) => GestureDetector(
                onTap: () {
                  controller.toggleSelection(item.id!);
                },
                child: Obx(
                      () => Chip(
                    label: Text(item.name ?? ''),
                    backgroundColor: controller.selectedIds.contains(item.id)
                        ? Colors.orange.shade200
                        : Colors.grey.shade200,
                    deleteIcon: const Icon(Icons.close),
                    onDeleted: () {
                      showDialog(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Center(child: Text("تأكيد الحذف")),
                          content: const Center(child: Text("هل أنت متأكد أنك تريد الحذف؟")),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(c),
                              child: const Text("إلغاء"),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                Navigator.pop(c);
                                await controller.deleteLabels(context, id: item.id!);
                              },
                              child: const Text("نعم، احذف"),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (c) {
                    final TextEditingController nameController =
                    TextEditingController();
                    return AlertDialog(
                      title: const Text("إضافة تصنيف جديد"),
                      content: Directionality(
                        textDirection: TextDirection.rtl,
                        child: TextField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: "اسم التصنيف",
                          ),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: const Text("إلغاء"),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            if (nameController.text.trim().isNotEmpty) {
                              await controller.addLabel(
                                context,
                                name: nameController.text.trim(),
                              );
                              Navigator.pop(c);
                            }
                          },
                          child: const Text("حفظ"),
                        ),
                      ],
                    );
                  },
                );
              },
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
