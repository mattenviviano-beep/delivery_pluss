import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/auth/controller/auth_controller.dart';
import 'package:delivery_plus/widgets/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class EmailVerificationScreen extends StatefulWidget {
  EmailVerificationScreen({super.key, required this.email});

  final String email;

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final List<TextEditingController> controllers =
  List.generate(6, (index) => TextEditingController());
  AuthController controller = Get.put(AuthController());
  var formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // التحقق من الحافظة تلقائياً عند فتح الشاشة
    _checkClipboard();
  }

  // دالة للتحقق من الحافظة وتعبئة الرمز تلقائياً
  void _checkClipboard() async {
    try {
      ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data != null && data.text != null) {
        String clipboardText = data.text!.trim();

        // البحث عن رمز مكون من 6 أحرف (أرقام أو حروف)
        RegExp regex = RegExp(r'\b[a-zA-Z0-9]{6}\b');
        Match? match = regex.firstMatch(clipboardText);

        if (match != null) {
          String code = match.group(0)!;
          _autoFillCode(code);
        } else {
          // إذا لم نجد رمز 6 أحرف، نبحث عن أي تسلسل بطول 6 أحرف
          if (clipboardText.length == 6) {
            _autoFillCode(clipboardText);
          }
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تعبئة الرمز تلقائياً من الحافظة'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // عنوان الشاشة
                  Center(
                    child: Text(
                      'ادخل الكود',
                      style: TextStyle(fontSize: 20),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 80),
                  Center(child: Text('ادخل الرمز الستة')),
                  const SizedBox(height: 10),

                  // حقل إدخال رمز التحقق
                  SixDigitTextFieldWidget(
                    controllerList: controllers,
                    onPaste: _autoFillCode, // إضافة callback للصق
                  ),
                  const SizedBox(height: 20),

                  // زر التحقق
                  ButtonWidget(
                    onTap: () {
                      String verificationCode = controllers.map((controller) => controller.text).join('');
                      if (formKey.currentState!.validate()) {
                        controller.verifyEmail(context, email: widget.email, code: verificationCode);
                      }
                    },
                    text: 'تأكيد',
                  ),
                  const SizedBox(height: 20),

                  // زر إعادة إرسال الرمز
                  Center(
                    child: Obx(() {
                      return TextButton(
                        onPressed: controller.isButtonEnabledSendEmail.value
                            ? () {
                          controller.startCountdownSendEmail(context, email: widget.email);
                        }
                            : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              controller.isButtonEnabledSendEmail.value
                                  ? 'لم تستلم الرمز'
                                  : '${'اعد ارساله'} ${controller.formatTime(controller.secondsRemainingSendEmail.value)}',
                              style: TextStyle(
                                color: controller.isButtonEnabledSendEmail.value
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
    );
  }
}

// ويدجت إدخال رمز التحقق المحدثة
class SixDigitTextFieldWidget extends StatefulWidget {
  SixDigitTextFieldWidget({
    super.key,
    required this.controllerList,
    this.onFieldSubmitted,
    this.onPaste,
  });

  final List<TextEditingController> controllerList;
  final Function(String)? onFieldSubmitted;
  final Function(String)? onPaste;

  @override
  State<SixDigitTextFieldWidget> createState() => _SixDigitTextFieldWidgetState();
}

class _SixDigitTextFieldWidgetState extends State<SixDigitTextFieldWidget> {
  final List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void initState() {
    super.initState();
    // إضافة مستمعين لحقول التركيز
    for (int i = 0; i < focusNodes.length; i++) {
      focusNodes[i].addListener(() {
        if (focusNodes[i].hasFocus && i == 0) {
          // عند التركيز على الحقل الأول، التحقق من الحافظة
          _checkClipboardOnFocus();
        }
      });
    }
  }

  void _checkClipboardOnFocus() async {
    try {
      ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data != null && data.text != null) {
        String clipboardText = data.text!.trim();

        // البحث عن رمز مكون من 6 أحرف (أرقام أو حروف)
        RegExp regex = RegExp(r'\b[a-zA-Z0-9]{6}\b');
        Match? match = regex.firstMatch(clipboardText);

        if (match != null && widget.onPaste != null) {
          widget.onPaste!(match.group(0)!);
        } else if (clipboardText.length == 6 && widget.onPaste != null) {
          widget.onPaste!(clipboardText);
        }
      }
    } catch (e) {
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (index) {
              return Container(
                width: 45,
                margin: EdgeInsets.symmetric(horizontal: 3),
                child: TextFormField(
                  validator: (s) {
                    if (s!.isEmpty) return '';
                    return null;
                  },
                  inputFormatters: [
                    // السماح بالأحرف والأرقام فقط
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                    LengthLimitingTextInputFormatter(1),
                  ],
                  controller: widget.controllerList[index],
                  focusNode: focusNodes[index],
                  keyboardType: TextInputType.text,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 1,
                  decoration: const InputDecoration(
                    counterText: "",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    // تحويل إلى أحرف كبيرة تلقائياً
                    if (value.isNotEmpty) {
                      widget.controllerList[index].text = value.toUpperCase();
                      widget.controllerList[index].selection = TextSelection.fromPosition(
                        TextPosition(offset: widget.controllerList[index].text.length),
                      );
                    }

                    if (value.length == 1 && index < 5) {
                      FocusScope.of(context).requestFocus(focusNodes[index + 1]);
                    }
                    if (value.isEmpty && index > 0) {
                      FocusScope.of(context).requestFocus(focusNodes[index - 1]);
                    }

                    // إذا تم تعبئة جميع الحقول، إخفاء لوحة المفاتيح
                    if (index == 5 && value.isNotEmpty) {
                      String fullCode = widget.controllerList.map((c) => c.text).join('');
                      if (fullCode.length == 6 && widget.onFieldSubmitted != null) {
                        widget.onFieldSubmitted!(fullCode);
                      }
                    }
                  },
                  onTap: () {
                    // عند النقر على أي حقل، التحقق من الحافظة
                    _checkClipboardOnFocus();
                  },
                ),
              );
            }),
          ),
          SizedBox(height: 10),
          // زر للصق الرمز يدوياً
          TextButton(
            onPressed: () async {
              try {
                ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
                if (data != null && data.text != null) {
                  String clipboardText = data.text!.trim();

                  // البحث عن رمز مكون من 6 أحرف
                  RegExp regex = RegExp(r'\b[a-zA-Z0-9]{6}\b');
                  Match? match = regex.firstMatch(clipboardText);

                  if (match != null && widget.onPaste != null) {
                    widget.onPaste!(match.group(0)!);
                  } else if (clipboardText.length == 6 && widget.onPaste != null) {
                    widget.onPaste!(clipboardText);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('لا يوجد رمز تحقق صالح في الحافظة'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                }
              } catch (e) {
              }
            },
            child: Text(
              'الصق الرمز من الحافظة',
              style: TextStyle(color: AppColors.primaColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var node in focusNodes) {
      node.dispose();
    }
    super.dispose();
  }
}