import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/colors.dart';
import '../../../search/search_screen.dart';
import '../../cart/screen/cart_screen.dart';
import '../../chat/screen/chat_screen.dart';
import '../../gifts/screen/my_gift_screen.dart';
import '../../offers/screen/offers_screen.dart';
import '../../orders/screen/order_screen.dart';
import '../../setting/screens/setting_screen.dart';
import '../../stores/screen/stores_screen.dart';
import '../components/text_animation_component.dart';
import '../controller/home_user_controller.dart';
import 'ads_and_product_screen.dart';

class HomeUserScreen extends StatelessWidget {
  HomeUserScreen({super.key,});


  final HomeUserController controller = Get.put(HomeUserController());

  final List<Widget> screen = [
    OffersScreen(),
    StoresScreen(),
    AdsAndProductScreen(),
    OrderScreen(),
    SettingUserScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GetBuilder<HomeUserController>(builder: (logic) {

          if(logic.current.value==1)
            return IconButton(onPressed: (){Get.to(SearchStoreScreen());}, icon: Icon(Icons.search));
          return IconButton(onPressed: (){Get.to(MyGiftScreen());}, icon: Icon(Icons.card_giftcard,color: Colors.white,));
        },),
        title: TextAni(),
        actions: [
          IconButton(
            onPressed: () {
              Get.to(CartScreen());
            },
            icon: Icon(Icons.shopping_cart, color: AppColors.whiteColor,),
          ),
          IconButton(
            onPressed: () {
              Get.to(ChatScreen());
            },
            icon: Icon(Icons.chat, color: AppColors.whiteColor,),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() => screen[controller.current.value]),
      ),


      floatingActionButton: FloatingActionButton(
        onPressed: () {
          controller.changePage(2);
        },
        backgroundColor: AppColors.thirdColor,
        shape: const CircleBorder(),
        child: const Icon(Icons.home, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Obx(
            () =>
            AnimatedBottomNavigationBar.builder(
              height: 60,
              itemCount: iconList.length,
              tabBuilder: (int index, bool isActive) {
                final color = isActive ? AppColors.thirdColor : Colors.grey;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if(index != 2)
                      Icon(
                        iconList[index],
                        size: isActive ? 30 : 24,
                        color: color,
                      ),
                    if(index == 2)
                      const SizedBox(height: 22),
                    const SizedBox(height: 4),
                    if(isActive)
                      AnimatedOpacity(
                        opacity: isActive ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          labels[index],
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                  ],
                );
              },
              backgroundColor: Colors.white,
              activeIndex: controller.current.value,
              splashColor: Colors.blue.withOpacity(0.2),
              splashSpeedInMilliseconds: 250,
              notchSmoothness: NotchSmoothness.softEdge,
              leftCornerRadius: 16,
              rightCornerRadius: 16,
              gapLocation: GapLocation.none,
              // <<< هنا التغيير
              onTap: (index) => controller.changePage(index),
            ),
      ),
    );
  }
}


final iconList = const [
  Icons.local_offer_outlined,
  Icons.store_mall_directory,
  Icons.home,
  Icons.fastfood,
  Icons.settings,
];

final labels = const [
  "العروض",
  "المتاجر",
  "الرئيسية",
  "الطلبات",
  "الإعدادات",
];


