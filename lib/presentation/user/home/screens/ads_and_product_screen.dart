import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/core/not_found.dart';
import 'package:delivery_plus/presentation/admin/store/model/store_model.dart';
import 'package:delivery_plus/presentation/user/home/controller/first_screen_controller.dart';
import 'package:delivery_plus/presentation/user/stores/screen/catigory_with_store_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../widgets/custom_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../setting/screens/closing_app_screen.dart';

Future<void> _launchUrl(String? url) async {
  // if (url == null || url
  //     .trim()
  //     .isEmpty) {
  //   Get.snackbar('خطأ', 'لا يوجد رابط متاح');
  //   return;
  // }

  String formattedUrl = url!.trim();
  final uri = Uri.tryParse(formattedUrl);
  if (uri == null) {
    Get.snackbar('خطأ', 'رابط غير صالح');
    return;
  }
  Uri launchUri = uri;
  if (uri.scheme.isEmpty) {
    launchUri = Uri.parse('https://$formattedUrl');
  }

  if (await canLaunchUrl(launchUri)) {
    await launchUrl(launchUri, mode: LaunchMode.externalApplication);
  } else {
    Get.snackbar('خطأ', 'تعذر فتح الرابط');
  }
}

// استخدام الـ Shimmer في الشاشة
class AdsAndProductScreen extends StatelessWidget {
  const AdsAndProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    FirstScreenController controller = Get.put(FirstScreenController());

    return WillPopScope(
      onWillPop: () async {
        SystemNavigator.pop();
        return false;
      },
      child: Obx(() {

        if (controller.close.value) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Get.offAll(ClosingAppScreen(message: controller.closeText));
          });
        } else if (controller.updateApp.value) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: Center(child: Text('تحديث')),actionsAlignment: MainAxisAlignment.center,
                  actions: [
                    TextButton(onPressed: () {
                  Get.back();
                    }, child: Text('موافق')),
                  ],
                  content: SingleChildScrollView(
                    child: Center(
                      child: Text(
                        'يوجد اصدار جديد من التطبيق قم بالدخول الى قناة التلغرام من قسم الاعدادات لتنزيل النسخة الأحدث',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            );
          });
        }
        return Column(
          children: [
            // عرض الإعلانات مع Shimmer
            GetBuilder<FirstScreenController>(
              builder: (logic) {
                if (logic.adsList.isNotEmpty) {
                  return CarouselSlider(
                    options: CarouselOptions(
                      aspectRatio: 16 / 9,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      viewportFraction: 0.9,
                      autoPlayInterval: const Duration(seconds: 3),
                      autoPlayAnimationDuration: const Duration(
                        milliseconds: 800,
                      ),
                      autoPlayCurve: Curves.fastOutSlowIn,
                    ),
                    items: logic.adsList.map((i) {
                      return Builder(
                        builder: (BuildContext context) {
                          return Container(
                            width: MediaQuery.of(context).size.width,
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.cyan.shade300,
                                  Colors.cyan.shade700,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  spreadRadius: 2,
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: CustomImage(image: i.imageUrl!),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  );
                }
                return const CustomShimmerEffect(
                  width: double.infinity,
                  height: 200,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                );
              },
            ),

            Obx(() {
              if (controller.waitSetting.value)
                return Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 8,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    height: 40,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                );
              return InkWell(
                onTap: () async {
                  await _launchUrl(controller.whatsAppUrl);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 8,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  height: 40,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FaIcon(
                        FontAwesomeIcons.whatsapp,
                        color: const Color(0xff8ce68c),
                      ),
                      Text(
                        'راسلنا على واتساب',
                        style: TextStyle(color: AppColors.whiteColor),
                      ),
                    ],
                  ),
                ),
              );
            }),

            Expanded(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Obx(() {
                  if (controller.waitSetting.value) {
                    // أثناء الانتظار نعرض GridView شيمر داخل الـ Expanded الخارجي
                    return GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio:
                            0.8, // تقدر تغيرها مثلاً 0.75 أو 0.9 حسب الشكل المرغوب
                      ),
                      itemCount: 9, // عدد عناصر الـ Shimmer
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            // صورة Shimmer
                            const CustomShimmerEffect(
                              width: double.infinity,
                              height: 100,
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            const SizedBox(height: 2),
                            // نص Shimmer
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                children: [
                                  CustomShimmerEffect(
                                    width: double.infinity,
                                    height: 14,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  const SizedBox(height: 4),
                                  CustomShimmerEffect(
                                    width: 40,
                                    height: 10,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }

                  if (controller.categoryList.isEmpty) {
                    return Center(
                      child: NotFound(txt: 'لا توجد منتجات متوفرة حاليًا',onTap: (){controller.getHomeData();},),
                    );
                  }

                  // عند وجود بيانات — لا نلفها بـ Expanded لأن الـ Column الخارجي يملك Expanded بالفعل
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: GridView.builder(
                      itemCount: controller.categoryList.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio:
                            0.8, // ضبط النسبة حسب الشكل المطلوب — جرّب 0.75 أو 0.85 إن رغبت
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final category =
                            controller.categoryList[index];

                        return InkWell(
                          onTap: () {
                            Get.to(
                              CategoryWithStoreScreen(category: category!),
                            );
                          },
                          child: Column(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child:
                                    CustomImage(

                                      image: category!.imageUrl!,

                                    )

                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Text(
                                  category.name!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[800],
                                    height: 1.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class CustomShimmerEffect extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const CustomShimmerEffect({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      period: const Duration(milliseconds: 1500),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius,
        ),
      ),
    );
  }
}


