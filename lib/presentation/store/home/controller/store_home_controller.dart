import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../details/screen/details_screen.dart';
import '../../product_management/screen/product_management_screen.dart';

class StoreHomeController extends GetxController{
  int index=0;
List<Widget> screens=[ProductManagementScreen(),DetailsScreen()];
}