import 'package:delivery_plus/presentation/admin/goals/screen/goals_screen.dart';
import 'package:delivery_plus/presentation/admin/setting/controller/setting_controller.dart';
import 'package:delivery_plus/presentation/auth/controller/auth_controller.dart';
import 'package:delivery_plus/widgets/button_widget.dart';
import 'package:delivery_plus/widgets/text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../model/setting_model.dart';

class SettingScreen extends StatelessWidget {
  SettingScreen({super.key});

  AuthController authController = Get.put(AuthController());
  // final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final SettingController controller = Get.put(SettingController());

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          if (controller.waitSetting.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Add button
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
                const SizedBox(height: 16),
                ButtonWidget(
                  text: 'الهدايا',
                  onTap: () {
                    Get.to(GoalsScreen());
                  },
                ),
                const SizedBox(height: 16), ButtonWidget(
                  text: 'إضافة',
                  onTap: () {
                    _showEditDialog(null,controller);
                  },
                ),
                const SizedBox(height: 16),

                // Settings list
                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: controller.settingModel.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final setting = controller.settingModel[index];
                    return _buildSettingItem(setting, index,controller);
                  },
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSettingItem(SettingModel setting, int index,controller) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(
          setting.key ?? 'بدون اسم',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(setting.value ?? 'لا توجد قيمة'),
            const SizedBox(height: 4),
            Text(
              'عام: ${setting.isPublic == true ? 'نعم' : 'لا'}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Launch URL button for social media links
            if (_isSocialMediaLink(setting.value))
              IconButton(
                icon: const Icon(Icons.link, size: 16),
                onPressed: () => _launchUrl(setting.value!),
              ),

            // Edit button
            IconButton(
              icon: const Icon(Icons.edit, size: 16),
              onPressed: () => _showEditDialog(setting,controller),
            ),


          ],
        ),
      ),
    );

  }

  bool _isSocialMediaLink(String? url) {
    if (url == null) return false;
    return url.startsWith('http://') ||
        url.startsWith('https://') ||
        url.startsWith('www.');
  }

  Future<void> _launchUrl(String url) async {
    String formattedUrl = url;
    if (url.startsWith('www.')) {
      formattedUrl = 'https://$url';
    }

    if (await canLaunchUrl(Uri.parse(formattedUrl))) {
      await launchUrl(Uri.parse(formattedUrl));
    } else {
      Get.snackbar('خطأ', 'تعذر فتح الرابط');
    }
  }

  void _showEditDialog(SettingModel? setting,controller) {
    final keyController = TextEditingController();
    final valueController = TextEditingController();
    final isPublic = RxBool(true);

    // إذا كان هناك إعداد موجود، املأ الحقول بالقيم الحالية
    if (setting != null) {
      keyController.text = setting.key ?? '';
      valueController.text = setting.value ?? '';
      isPublic.value = setting.isPublic ?? true;
    }

    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(setting == null ? 'إضافة إعداد جديد' : 'تعديل الإعداد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFieldWidget(
                  preIcon: Icons.vpn_key,
                  controller: keyController,
                  txt: 'المفتاح',
                ),
                const SizedBox(height: 12),
                TextFieldWidget(
                  preIcon: Icons.text_fields,
                  controller: valueController,
                  txt: 'القيمة',
                ),
                const SizedBox(height: 12),
                Obx(() =>
                    Row(
                      children: [
                        const Text('عام:'),
                        const SizedBox(width: 8),
                        Switch(
                          value: isPublic.value,
                          onChanged: (value) => isPublic.value = value,
                        ),
                        Text(isPublic.value ? 'نعم' : 'لا'),
                      ],
                    )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                if (setting == null) {
                  // إضافة جديد
                  controller.postSetting(
                    Get.context!,
                    key: keyController.text,
                    value: valueController.text,
                    isPublic: isPublic.value,
                  );
                } else {
                  // تعديل موجود
                  controller.putSetting(
                    Get.context!,
                    id: setting.id!,
                    value: valueController.text,
                    isPublic: isPublic.value,
                  );
                }
                Get.back();
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

}