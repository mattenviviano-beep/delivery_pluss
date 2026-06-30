import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/admin/ads_maneger/screens/ads_screen.dart';
import 'package:delivery_plus/presentation/admin/home/controller/admin_home_controller.dart';
import 'package:delivery_plus/presentation/admin/setting/srceen/setting_screen.dart';
import 'package:delivery_plus/presentation/admin/stats/screens/stats_screen.dart';
import 'package:delivery_plus/presentation/admin/store/screens/store_screen.dart';
import 'package:delivery_plus/presentation/admin/user_maneger/screens/users_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../search/search_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<Widget> screens = [
      UsersScreen(),
      StoreScreen(),
      StatsScreen(),
      AdsScreen(),
      SettingScreen(),
    ];
    List<String> appBar = [
      'المستخدمين',
      'المتاجر',
      'الاحصائيات',
      'الاعلانات',
      'الاعدادات',
    ];
    return Scaffold(
      appBar: AppBar(
        actions: [IconButton(onPressed: (){
          Get.to(SearchStoreScreen());
        }, icon: Icon(Icons.search))],

        title: GetBuilder<AdminHomeController>(builder: (logic) {
        return Text('${appBar[logic.index]}');
      }),),
      body: GetBuilder<AdminHomeController>(
        init: AdminHomeController(),
        builder: (controller) {
          return screens[controller.index];
        },
      ),
      bottomNavigationBar: GetBuilder<AdminHomeController>(builder: (logic) {
        return BottomNavigationBar(
          onTap: (i) {
            logic.index = i;
            logic.update();
          },
          currentIndex: logic.index,
          backgroundColor: AppColors.secondColor,
          selectedItemColor: AppColors.thirdColor,
          unselectedItemColor: AppColors.primaColor,
          items: [
            BottomNavigationBarItem(
                icon: Icon(Icons.supervised_user_circle,), label: '${appBar[0]}'),
            BottomNavigationBarItem(
                icon: Icon(Icons.store,), label: '${appBar[1]}'),
            BottomNavigationBarItem(
                icon: Icon(Icons.stacked_line_chart,), label: '${appBar[2]}'),
            BottomNavigationBarItem(
                icon: Icon(Icons.ads_click,), label: '${appBar[3]}'),
            BottomNavigationBarItem(
                icon: Icon(Icons.settings,), label: '${appBar[4]}'),
          ],
        );
      }),
    );
  }
}
