import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/admin/setting/srceen/setting_screen.dart';
import 'package:delivery_plus/presentation/auth/controller/auth_controller.dart';
import 'package:delivery_plus/presentation/user/home/controller/first_screen_controller.dart';
import 'package:delivery_plus/presentation/user/setting/component/user_component.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../widgets/text_field_widget.dart';
import '../../../admin/setting/controller/setting_controller.dart';
import '../../../admin/setting/model/setting_model.dart';
import '../../gifts/screen/my_gift_screen.dart';
import '../controller/setting_controller.dart';

class SettingUserScreen extends StatelessWidget {
  const SettingUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    FirstScreenController controller = Get.put(FirstScreenController());
    AuthController authController = Get.put(AuthController());
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const UserComponent(),

            Obx(() {
              if (controller.waitSetting.value) {
                // shimmer أثناء التحميل
                return ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: 5,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) => _buildShimmerItem(),
                );
              }

              return ListView.separated(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: controller.settingModel.length - 1,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final setting = controller.settingModel[index];
                  if (setting.key == 'delivery_fee') return SizedBox();
                  return _buildSettingItem(setting, index);
                },
              );
            }),
            Divider(),
            Obx(() {
              if (authController.loginWait.value) {
                return const Center(child: CircularProgressIndicator());
              }

              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: InkWell(
                    onTap: () {
                      authController.logout();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.redAccent.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.logout, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            "تسجيل الخروج",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// عنصر shimmer
  Widget _buildShimmerItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          title: Container(height: 14, color: Colors.white),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Container(height: 12, width: 120, color: Colors.white),
            ],
          ),
          trailing: Container(width: 24, height: 24, color: Colors.white),
        ),
      ),
    );
  }

  /// عنصر الإعداد العادي
  Widget _buildSettingItem(SettingModel setting, int index) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(
          setting.key ?? 'بدون اسم',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: TextButton.icon(
          onPressed: () => _launchUrl(setting.value!),
          icon: const Icon(Icons.link , size: 14),
          label: const Text("فتح الرابط"),
          style: TextButton.styleFrom(foregroundColor: Colors.blue),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    String formattedUrl = url;
    if (url.startsWith('www.')) {
      formattedUrl = 'https://$url';
    }

    if (await canLaunchUrl(Uri.parse(formattedUrl))) {
      await launchUrl(
        Uri.parse(formattedUrl),
        mode: LaunchMode.externalApplication,
      );
    } else {
      Get.snackbar('خطأ', 'تعذر فتح الرابط');
    }
  }
}
