import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/auth/components/password_widget.dart';
import 'package:delivery_plus/presentation/auth/controller/auth_controller.dart';
import 'package:delivery_plus/presentation/auth/screens/email_verification_screen.dart';
import 'package:delivery_plus/presentation/auth/screens/login_screens.dart';
import 'package:delivery_plus/widgets/button_widget.dart';
import 'package:delivery_plus/widgets/text_field_widget.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../main.dart';

class RegisterScreen extends StatelessWidget {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  // TextEditingController checkedPasswordController = TextEditingController();
  AuthController controller = Get.find<AuthController>();
  var formKey = GlobalKey<FormState>();

  RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 105,
                        child: Center(
                            child: 
                            Image.asset(
                              'assets/images/logo.png',
                              width: 180,
                            )
                          // Text('logo')
                        ),
                      ),
                      const SizedBox(height: 10),

                      // الاسم الكامل
                      Text('الاسم الكامل' ),  // "الاسم الكامل"
                      const SizedBox(height: 10),
                      TextFieldWidget(
                        validator: (s) {
                          if (s!.isEmpty) {
                            return 'يجب تعبئة الحقل' ;  // "يجب تعبئة الحقل"
                          } else if (s.length < 6) {
                            return 'يجب ادخال اسم صحيح' ;  // "يجب ادخال اسم صحيح"
                          }
                          return null;
                        },
                        controller: nameController,
                        txt: 'Mohammad Ali',
                        preIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 15),

                      // البريد الالكتروني
                      Text('ادخل البريد الالكتروني' ),  // "ادخل البريد الالكتروني"
                      const SizedBox(height: 10),
                      TextFieldWidget(
                        validator: (s) {
                          if (s!.isEmpty) {
                            return 'يجب تعبئة الحقل' ;  // "يجب تعبئة الحقل"
                          } else if (!RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(s)) {
                            return 'الرجاء إدخال بريد إلكتروني صالح' ;  // "الرجاء إدخال بريد إلكتروني صالح"
                          }
                          return null;
                        },
                        controller: emailController,
                        txt: 'example@email.com',
                        preIcon: Icons.email_outlined,
                      ),
                      const SizedBox(height: 15),

                      // كلمة المرور
                      Text('ادخل كلمة المرور' ),  // "ادخل كلمة المرور"
                      const SizedBox(height: 10),
                      PasswordTextField(
                        validator: (s) {
                          if (s!.isEmpty)
                            return 'يجب تعبئة الحقل' ;  // "يجب تعبئة الحقل"
                          else if (s.length < 8)
                            return 'كلمة المرور يجب ان تكون اكثر من 8 محارف' ;  // "كلمة المرور يجب ان تكون اكثر من 8 محارف"
                          else
                            return null;
                        },
                        controller: passwordController,
                      ),

                      const SizedBox(height: 20),
                      // UserOrVendorComponent(),
                      Obx(() {
                        if (controller.registerWait.value) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        return ButtonWidget(
                          text: 'إنشاء الحساب' ,  // "إنشاء الحساب"
                          onTap: () {
                            if (formKey.currentState!.validate()) {
                              controller.register(
                                  context,
                                  userName: nameController.text,
                                  email: emailController.text,
                                  password: passwordController.text,);
                            }
                          },
                        );
                      }),
                      const SizedBox(height: 5),
                      Center(child: Text('أو')),
                      const SizedBox(height: 5),
                      SizedBox(
                        width: double.infinity, // يأخذ كامل عرض الشاشة
                        height: 50,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:BorderRadius.circular(15), // بدون حواف مستديرة
                            ),
                          ),
                          onPressed: () async {
                            controller.loginByGoogle();
                          },
                          child: Text('التسجيل بغوغل' ), // ترجمة "تسجيل الدخول"
                        ),
                      ),
                      // Register (optional, commented out)
                      // Center(
                      //   child: RichText(
                      //     text: TextSpan(
                      //       text: "لديك حساب سابق؟   ",
                      //       style: const TextStyle(color: Colors.black, fontFamily: 'FontApp'),
                      //       children: [
                      //         TextSpan(
                      //           text: 'سجل الآن',
                      //           style: const TextStyle(color: Colors.orange, fontFamily: 'FontApp'),
                      //           recognizer: TapGestureRecognizer()
                      //             ..onTap = () {
                      //               Navigator.pushReplacement(
                      //                 context,
                      //                 MaterialPageRoute(builder: (context) => LoginScreens()),
                      //               );
                      //             },
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
