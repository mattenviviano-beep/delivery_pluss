import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/auth/components/forget_password_dialog.dart';
import 'package:delivery_plus/presentation/auth/components/password_widget.dart';
import 'package:delivery_plus/presentation/auth/controller/auth_controller.dart';
import 'package:delivery_plus/presentation/auth/screens/register_screen.dart';
import 'package:delivery_plus/widgets/button_widget.dart';
import 'package:delivery_plus/widgets/text_field_widget.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/switch_component.dart';

bool rememberMe = true;

class LoginScreens extends StatelessWidget {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  AuthController controller = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    var _formKey = GlobalKey<FormState>();
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 105,
                      child:
                      Center(
                          child:
                          Image.asset(
                            'assets/images/logo.png',
                            width: 180,
                          )
                        // Text('logo')
                      ),
                    ),
                    const SizedBox(height: 30),

                    // البريد الالكتروني
                    Text('أدخل البريد'),
                    const SizedBox(height: 10),
                    TextFieldWidget(
                      validator: (s) {
                        if (s!.isEmpty) {
                          return 'الحقل مطلوب'; // "يجب تعبئة الحقل"
                        } else if (!RegExp(
                            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                            .hasMatch(s)) {
                          return 'invalid_email' ; // "الرجاء إدخال بريد إلكتروني صالح"
                        }
                        return null;
                      },
                      controller: emailController,
                      txt: 'example@email.com',
                      preIcon: Icons.email_outlined,
                    ),
                    const SizedBox(height: 15),

                    // كلمة المرور
                    Text('ادخل كلمة المرور' ), // "ادخل كلمة المرور"
                    const SizedBox(height: 10),
                    PasswordTextField(
                      controller: passwordController,
                      validator: (s) {
                        if (s!.isEmpty) {
                          return 'الحقل مطلوب' ; // "يجب تعبئة الحقل"
                        } else if (s.length < 5) {
                          return 'كلمة المرور يجب أن تكون أكثر من 6 محارف' ; // "كلمة المرور يجب أن تكون أكثر من 6 محارف"
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 5),

                    // خيار تذكرني وزر نسيت كلمة المرور
                    Row(
                      children: [
                        SwitchComponent(),
                        Text('تذكرني' ), // "تذكرني"
                        Spacer(),
                        Align(
                          alignment: Alignment.topLeft,
                          child: TextButton(
                            onPressed: () {
                              forgetPasswordDialog(context);
                            },
                            child: Text(
                              'نسيت كلمة المرور؟' , // "نسيت كلمة المرور؟"
                              style: TextStyle(color: AppColors.secondColor),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),

                    // زر تسجيل الدخول
                    Obx(() {
                      if (controller.loginWait.value) {
                        return const SizedBox(
                            height: 55,
                            child: Center(child: CircularProgressIndicator()));
                      }
                      return ButtonWidget(
                        text: 'تسجيل الدخول' , // "تسجيل الدخول"
                        onTap: () {
                          if (_formKey.currentState!.validate()) {
                            controller.login(
                              context,
                              email: emailController.text,
                              password: passwordController.text,
                            );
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
                        child: Text('الدخول بغوغل' ), // ترجمة "تسجيل الدخول"
                      ),
                    ),

                    const SizedBox(height: 30),

                    // رابط إنشاء حساب جديد
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: "ليس لديك حساب؟" , // "ليس لديك حساب؟"
                          style: const TextStyle(
                              color: Colors.black, fontFamily: 'FontApp'),
                          children: [
                            TextSpan(
                              text: 'أنشئ واحداً' , // "أنشئ واحداً"
                              style: TextStyle(
                                  color: AppColors.secondColor,
                                  fontFamily: 'FontApp'),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => RegisterScreen()),
                                  );
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
