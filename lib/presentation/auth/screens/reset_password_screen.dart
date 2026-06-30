import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/auth/screens/email_verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../main.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/text_field_widget.dart';
import '../components/password_widget.dart';
import 'package:get/get.dart';
import '../controller/auth_controller.dart';

class ResetPasswordScreen extends StatefulWidget {
  ResetPasswordScreen({super.key, required this.email});

  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  // Controllers for form fields
  TextEditingController emailController = TextEditingController();
  TextEditingController resetPasswordController = TextEditingController();
  TextEditingController resetPasswordConfirmationController = TextEditingController();
  final List<TextEditingController> controllers =
  List.generate(6, (index) => TextEditingController());
  var formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    emailController.text = widget.email;
    // التحقق من الحافظة تلقائياً عند فتح الشاشة
    _checkClipboard();
  }

  // دالة للتحقق من الحافظة وتعبئة الرمز تلقائياً
  void _checkClipboard() async {
    try {
      ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data != null && data.text != null) {
        String clipboardText = data.text!.trim();

        // البحث عن رمز مكون من 6 أرقام في النص
        RegExp regex = RegExp(r'\b\d{6}\b');
        Match? match = regex.firstMatch(clipboardText);

        if (match != null) {
          String code = match.group(0)!;
          _autoFillCode(code);
        }
      }
    } catch (e) {
    }
  }

  // دالة لتعبيئة الرمز تلقائياً في الحقول
  void _autoFillCode(String code) {
    if (code.length == 6) {
      for (int i = 0; i < 6; i++) {
        controllers[i].text = code[i];
      }
      // إشعار المستخدم بأنه تم تعبئة الرمز تلقائياً
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم تعبئة الرمز تلقائياً من الحافظة'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find();
    authController.isUserInPage = true;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Directionality(
              textDirection: TextDirection.rtl, // RTL text direction
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo Image
                    Center(
                        child: Text(
                          'إعادة تعيين كلمة المرور', // "إعادة تعيين كلمة المرور"
                          style: TextStyle(fontSize: 20),
                        )),
                    const SizedBox(height: 30),

                    // Email TextField
                    Text('ادخل البريد الإلكتروني'), // "ادخل البريد الإلكتروني"
                    const SizedBox(height: 10),
                    TextFieldWidget(
                      validator: (s) {
                        if (s!.isEmpty) {
                          return 'يجب تعبئة الحقل'; // "يجب تعبئة الحقل"
                        } else if (!RegExp(
                            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                            .hasMatch(s)) {
                          return 'الرجاء إدخال بريد إلكتروني صالح'; // "الرجاء إدخال بريد إلكتروني صالح"
                        }
                        return null;
                      },
                      controller: emailController,
                      txt: 'example@email.com',
                      preIcon: Icons.email_outlined,
                    ),
                    const SizedBox(height: 15),

                    // Verification Code TextField
                    Text('أدخل رمز التحقق'), // "أدخل رمز التحقق"
                    const SizedBox(height: 10),
                    SixDigitTextFieldWidget(
                      controllerList: controllers,
                      onPaste: _autoFillCode, // إضافة callback للصق
                    ),
                    const SizedBox(height: 15),

                    // New Password TextField
                    Text('أدخل كلمة المرور الجديدة'), // "أدخل كلمة المرور الجديدة"
                    const SizedBox(height: 10),
                    PasswordTextField(
                      validator: (s) {
                        if (s!.isEmpty)
                          return 'يجب تعبئة الحقل'; // "يجب تعبئة الحقل"
                        else if (s.length < 8)
                          return 'كلمة المرور يجب ان تكون اكثر من 8 محارف'; // "كلمة المرور يجب ان تكون اكثر من 8 محارف"
                        else
                          return null;
                      },
                      controller: resetPasswordController,
                    ),
                    const SizedBox(height: 15),

                    // Confirm Password TextField
                    Text('تأكيد كلمة المرور الجديدة'), // "تأكيد كلمة المرور الجديدة"
                    const SizedBox(height: 10),
                    PasswordTextField(
                      validator: (s) {
                        if (s!.isEmpty)
                          return 'يجب تعبئة الحقل'; // "يجب تعبئة الحقل"
                        else if (s != resetPasswordController.text) {
                          return 'لا يوجد تطابق بين كلمات المرور'; // "لا يوجد تطابق بين كلمات المرور"
                        } else
                          return null;
                      },
                      controller: resetPasswordConfirmationController,
                    ),
                    const SizedBox(height: 20),

                    // Reset Password Button
                    Obx(() {
                      if (authController.resetPasswordWait.value) {
                        return Center(child: CircularProgressIndicator());
                      } else {
                        return ButtonWidget(
                          text: 'إعادة تعيين كلمة المرور', // "إعادة تعيين كلمة المرور"
                          onTap: () {
                            if (formKey.currentState!.validate()) {
                              String verificationCode =
                              controllers.map((e) => e.text).join('');

                              authController.resetPassword(context,
                                  email: emailController.text,
                                  verificationCode: verificationCode,
                                  resetPassword: resetPasswordController.text,
                                  resetPasswordConfirmation:
                                  resetPasswordConfirmationController.text);
                            }
                          },
                        );
                      }
                    }),
                    const SizedBox(height: 20),

                    // Resend Code Button with Countdown
                    Center(
                      child: Obx(() {
                        return TextButton(
                          onPressed: authController
                              .isButtonEnabledForgetPassword.value
                              ? () {
                            authController.sendPasswordResetLink(context,
                                email: emailController.text);
                          }
                              : null,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                authController.isButtonEnabledForgetPassword.value
                                    ? 'لم تتلقَ الرمز؟' // "لم تتلقَ الرمز؟"
                                    : 'إعادة إرسال الرمز خلال' +
                                    ' ${authController.formatTime(authController.secondsRemainingForgetPassword.value)}', // "إعادة إرسال الرمز خلال"
                                style: TextStyle(
                                  color: authController
                                      .isButtonEnabledForgetPassword.value
                                      ? AppColors.primaColor
                                      : AppColors.grey,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    )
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