import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colors.dart';

class AppTheme {
  static ThemeData lightTheme() {

    return ThemeData(
      fontFamily: 'FontApp',
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.whiteColor,
      ),
      cardTheme: CardThemeData(color: AppColors.whiteColor),
      dialogTheme: DialogThemeData(backgroundColor: AppColors.whiteColor),
      scaffoldBackgroundColor: Color(0xfff3f2f2),
      drawerTheme: DrawerThemeData(backgroundColor: AppColors.whiteColor),
      colorSchemeSeed: AppColors.primaColor,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: AppColors.thirdColor,
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: TextStyle(fontSize: 12, color: AppColors.grey),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        // enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        // enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: AppColors.primaColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: AppColors.primaColor),
        ),
      ),
    );

  }
}
