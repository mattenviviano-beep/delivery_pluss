import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/auth/controller/auth_controller.dart';
import 'package:delivery_plus/presentation/auth/screens/reset_password_screen.dart';
import 'package:delivery_plus/widgets/text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../main.dart';

void forgetPasswordDialog(context) {
  AuthController controller = Get.find();
  showDialog(
      context: context,
      builder: (_) {
        final formKey = GlobalKey<FormState>();
        TextEditingController resendConfirmationEmailResetController =
        TextEditingController();
        return Form(
          key: formKey,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(
                'اعادة تعيين كلمة المرور' ,  // ترجمنا هنا
                style: TextStyle(fontSize: 16),
              ),
              content: TextFieldWidget(
                  validator: (s) {
                    if (s!.isEmpty) {
                      return 'الحقل مطلوب' ;  // ترجمنا هنا
                    } else if (!RegExp(
                        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                        .hasMatch(s)) {
                      return 'البريد غير صالح' ;  // ترجمنا هنا
                    }
                    return null;
                  },
                  preIcon: Icons.password,
                  txt: 'ادخل البريد' ,  // ترجمنا هنا
                  controller: resendConfirmationEmailResetController),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      'الغاء' ,  // ترجمنا هنا
                      style: TextStyle(color: AppColors.error),
                    )),
                Obx(() {
                  return TextButton(
                      onPressed: () {
                        if(!controller.sendPasswordResetLinkWait.value)
                          if (formKey.currentState!.validate()) {
                            controller.sendPasswordResetLink(context,
                                email: resendConfirmationEmailResetController
                                    .text);
                          }
                      },
                      child: Text(
                        'تم' ,  // ترجمنا هنا
                        style: TextStyle(color: !controller.sendPasswordResetLinkWait.value ? AppColors.primaColor : AppColors.grey),
                      ));
                }),
              ],
            ),
          ),
        );
      });
}
