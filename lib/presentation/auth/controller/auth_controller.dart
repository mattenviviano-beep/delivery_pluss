import 'dart:async';
import 'dart:convert';

import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/core/cache_helper.dart';
import 'package:delivery_plus/main.dart';
import 'package:delivery_plus/presentation/admin/home/screen/admin_home_screen.dart';
import 'package:delivery_plus/presentation/auth/screens/email_verification_screen.dart';
import 'package:delivery_plus/presentation/auth/screens/login_screens.dart';
import 'package:delivery_plus/presentation/auth/screens/reset_password_screen.dart';
import 'package:delivery_plus/presentation/store/home/screen/store_home_screen.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/response/response.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../widgets/aa.dart';
import '../../driver/orders/screen/orders_dirver_screen.dart';
import '../../user/home/screens/home_user_screen.dart';


class AuthController extends GetxController {
  var secondsRemainingSendEmail = 60.obs;
  Timer? _timerSendEmail;
  var isButtonEnabledSendEmail = true.obs;
  int incrementSendEmail = 1;
  var secondsRemainingForgetPassword = 60.obs;
  Timer? _timerForgetPassword;
  var isButtonEnabledForgetPassword = true.obs;
  int incrementForgetPassword = 1;
  String groupValue='user';

  void startCountdownSendEmail(context,{required String email}) {


    secondsRemainingSendEmail.value = 10 * incrementSendEmail;
    sendVerificationCode(context,email: email);
    _timerSendEmail = Timer.periodic(const Duration(seconds: 1), (timer) {

      if (secondsRemainingSendEmail.value > 0) {
        secondsRemainingSendEmail.value--;
        isButtonEnabledSendEmail.value = false; // تعطيل الزر أثناء العداد
      } else {
        _timerSendEmail?.cancel();
        isButtonEnabledSendEmail.value = true; // تفعيل الزر بعد العداد
      }
    });
    incrementSendEmail++;
  }

  // void startCountdownForgetPassword(context,email) {
  //   secondsRemainingForgetPassword.value = 10 * incrementForgetPassword;
  //   _timerForgetPassword = Timer.periodic(const Duration(seconds: 1), (timer) {
  //     sendPasswordResetLink(context,email: '$email');
  //     if (secondsRemainingForgetPassword.value > 0) {
  //       secondsRemainingForgetPassword.value--;
  //       isButtonEnabledForgetPassword.value = false; // تعطيل الزر أثناء العداد
  //     } else {
  //       _timerForgetPassword?.cancel();
  //       isButtonEnabledForgetPassword.value = true; // تفعيل الزر بعد العداد
  //     }
  //   });
  //   incrementForgetPassword++;
  // }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  RxBool registerWait = false.obs;

  register(context,
      {required String userName,
      required String email,
      required String password,
    }) async {
    registerWait.value = true;
    await ApiConnect().postData('register', {
      "name": userName,
      "email": email,
      "password": password,
      "password_confirmation": password,

    }).then((value) {
      if (value.statusCode == 200 || value.statusCode == 201) {

        // CacheHelper.saveData(key: 'checkingEmail', value: jsonDecode(value.body)['token']);
        token = jsonDecode(value.body)['token'];
        id = jsonDecode(value.body)['user_id'].toString();
        role = jsonDecode(value.body)['role'];
        if (rememberMe == true) {
          CacheHelper.saveData(key: 'token', value: token);
          CacheHelper.saveData(key: 'id', value: id);
          CacheHelper.saveData(key: 'role', value: role);
        }
        Navigator.push(context, MaterialPageRoute(builder: (_) {
          return EmailVerificationScreen(
            email: email,
          );
        }));
      } else {
        appErrorMessage(context,
            '${jsonDecode(value.body)['message'] ?? jsonDecode(value.body)['email'][0]}');
      }
      registerWait.value = false;
    }).catchError((r) {
      registerWait.value = false;
      appErrorMessage(context, 'تحقق من اتصالك بالشبكة');
    });
  }

  RxBool loginWait = false.obs;

  // دالة تسجيل الدخول
  login(
      context, {
        required String email,
        required String password,
      }) async {
    loginWait.value = true;

    try {
      final response = await ApiConnect().postData('login', {
        "email": email,
        "password": password
      });

      if (response.statusCode == 200 || response.statusCode == 201) {loginWait.value = false;
        _handleSuccessfulLogin(response);
      } else if (response.statusCode == 202) {
        loginWait.value = false;
        Get.to(EmailVerificationScreen(email: email));
      } else {
        // تحقق إذا كان الرد يحتوي على صفحة recaptcha
        if (_isRecaptchaPage(response.body)) {
          loginWait.value = false;

          // عرض WebView للتحقق
          final recaptchaResult = await Get.to(
                () => RecaptchaWebViewScreen(
              url: '${ApiConnect().baseUrl}/login',
              postData: {
                "email": email,
                "password": password
              }, token: token!,
            ),
          );

          // إذا نجح التحقق في WebView، أعد محاولة التسجيل
          if (recaptchaResult == true) {
            await _retryLoginAfterRecaptcha(context,email, password);
          }
        } else {
          loginWait.value = false;
          appErrorMessage(context, jsonDecode(response.body)['message']);
        }
      }
    } catch (e) {
      loginWait.value = false;
      appErrorMessage(context, 'تحقق من اتصالك بالشبكة');
    }
  }

  bool _isRecaptchaPage(String responseBody) {
    return responseBody.contains('<!DOCTYPE html>') &&
        responseBody.contains('recaptcha') &&
        responseBody.contains('Bot Verification');
  }

  void _handleSuccessfulLogin( response) {
    final responseData = jsonDecode(response.body);
    role = responseData['role'];
    token = responseData['token'];
    id = responseData['user_id'].toString();

    onSignal(id);

    if (rememberMe == true) {
      CacheHelper.saveData(key: 'token', value: token);
      CacheHelper.saveData(key: 'id', value: id);
      CacheHelper.saveData(key: 'role', value: role);
    }

    _navigateBasedOnRole();
  }

  void _navigateBasedOnRole() {
    if (role == 'store-owner') {
      Get.offAll(StoreHomeScreen());
    } else if (role == 'admin') {
      Get.offAll(AdminHomeScreen());
    } else if (role == 'driver') {
      Get.offAll(OrdersDriverScreen());
    } else {
      Get.offAll(HomeUserScreen());
    }
  }

  Future<void> _retryLoginAfterRecaptcha(context,String email, String password) async {
    loginWait.value = true;

    try {
      final response = await ApiConnect().postData('login', {
        "email": email,
        "password": password
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        _handleSuccessfulLogin(response);
      } else {
        loginWait.value = false;
        appErrorMessage(context, 'فشل التسجيل بعد التحقق');
      }
    } catch (e) {
      loginWait.value = false;
      appErrorMessage(context, 'خطأ في إعادة المحاولة');
    }
  }


  // دالة إرسال رمز التحقق
  sendVerificationCode(context,{
    required String email,
  }) async {
    await ApiConnect().postData('send-verification-code', {
      "email": email,
    }).then((value) {
      if (value.statusCode == 200 || value.statusCode == 201) {
      appErrorMessage(context, 'تم اعادة طلب الكود',title: 'تم');
      } else {
        appErrorMessage(context, 'حاولت كثيراً .... اعد المحاولة لاحقاً');
            }
    });
  }

  RxBool verifyEmailWait = false.obs;

  // دالة التحقق من البريد الإلكتروني
  verifyEmail(context,{
    required String email,
    required String code,
  }) async {
    verifyEmailWait.value = true;
    await ApiConnect().postData('verify-email', {
      "email": email,
      "code": code,
    }).then((value) {
      if (value.statusCode == 200 || value.statusCode == 201) {
        Get.offAll(LoginScreens());
      } else {
        appErrorMessage(context, jsonDecode(value.body)['message']);
      }
      verifyEmailWait.value = false;
    }).catchError((e) {
      verifyEmailWait.value = true;
    });
  }

  RxBool sendPasswordResetLinkWait = false.obs;
bool isUserInPage=false;
  sendPasswordResetLink(
    context, {
    required String email,
  }) async {
    sendPasswordResetLinkWait.value = true;

    await ApiConnect().postData('send-password-reset-link', {
      "email": email,
    }).then((value) {

      if (value.statusCode == 200 || value.statusCode == 201) {
        if(isUserInPage==false)
        Navigator.push(context, MaterialPageRoute(builder: (_) {
          return ResetPasswordScreen(email: email,);
        }));
      } else {
        appErrorMessage(context, 'لقد حاولت كثيراً...يرجى المحاولة لاحقاً');
      }
      sendPasswordResetLinkWait.value = false;
    }).catchError((r) {

      sendPasswordResetLinkWait.value = false;

      appErrorMessage(context, 'تحقق من اتصالك بالشبكة');
    });
  }

  RxBool resetPasswordWait = false.obs;

  // دالة إعادة تعيين كلمة المرور
  resetPassword(
    context, {
    required String email,
    required String verificationCode,
    required String resetPassword,
    required String resetPasswordConfirmation,
  }) async {
    resetPasswordWait.value = true;
    await ApiConnect().postData('reset-password', {
      "email": email,
      "code": verificationCode,
      "password": resetPassword,
      "password_confirmation": resetPasswordConfirmation,
    }).then((value) {
      if (value.statusCode == 200 || value.statusCode == 201) {
        appErrorMessage(context, 'تمت إعادة تعيين كلمة المرور',title: 'تم');
        Get.offAll(LoginScreens());
      } else {
        appErrorMessage(context, jsonDecode(value.body)['message']);
      }
      resetPasswordWait.value = false;
    }).catchError((e) {
      resetPasswordWait.value = false;

      appErrorMessage(context, 'تحقق من اتصالك بالشبكة');
    });
  }

  @override
  void onClose() {
    super.onClose();
  }
//   Future<void> loginByGoogle() async {
//
// try{
//       final GoogleSignIn googleSignIn = GoogleSignIn();
//      await googleSignIn.signOut();
//       final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
//     if (googleUser == null) {
//         // المستخدم ألغى تسجيل الدخول
//         return;
//       }
//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//
//       final String? accessToken = googleAuth.accessToken;
//     if (accessToken == null) {
//         throw Exception("فشل في الحصول على توكن Google.");
//       }
//
//       final response = await ApiConnect().postData(
//         'auth/google/callback',
//         {"token": accessToken},
//       );
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//
//         token = data['token'];
//         id = data['user_id'].toString();
//         role = data['role'];
//
//         CacheHelper.saveData(key: 'token', value: token);
//         CacheHelper.saveData(key: 'id', value: id);
//         CacheHelper.saveData(key: 'role', value: role);
//
//           // role = data['role']['name'];
//           CacheHelper.saveData(key: 'role', value: role);
//           if (role == 'store-owner')
//             Get.offAll(StoreHomeScreen());
//           else if (role == 'admin') {
//             Get.offAll(AdminHomeScreen());
//           } else if (role == 'driver') {
//             Get.offAll(OrdersDriverScreen());
//           } else {
//             Get.offAll(HomeUserScreen());
//           }
//
//
//       } else {
//         // عرض رسالة خطأ في حال فشل تسجيل الدخول من الخادم
//         Get.snackbar("خطأ", "فشل تسجيل الدخول: ${response.statusCode}");
//         Get.snackbar("خطأ", "${response.body}");
//       }}catch(e){
//   print('+++++++++++++++++++++');
//       print(e);
//   print('+++++++++++++++++++++');
//
//      // Get.snackbar("خطأ", "${e}");
// }
//
//   }
  Future<void> loginByGoogle() async {
    try {
      final GoogleSignIn signIn = GoogleSignIn.instance;

      await signIn.initialize(serverClientId: '247130776302-2gfn59ujef4hl0hp4fiqvhf6943eqgse.apps.googleusercontent.com');

      await signIn.disconnect().catchError((e) {

      });

      final GoogleSignInAccount googleUser =
      await signIn.authenticate();

      final headers = await googleUser.authorizationClient
          .authorizationHeaders([
        'email',
        'profile',
        'openid',
      ]);


      final accessToken = headers!['Authorization']
          ?.replaceFirst('Bearer ', '');
      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('فشل في الحصول على Access Token');
      }

      final response = await ApiConnect().postData(
        'auth/google/callback',
        {
          "token": accessToken,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        token = data['token'];
        id = data['user_id'].toString();
        role = data['role'];

        await CacheHelper.saveData(
          key: 'token',
          value: token,
        );

        await CacheHelper.saveData(
          key: 'id',
          value: id,
        );

        await CacheHelper.saveData(
          key: 'role',
          value: role,
        );

        if (role == 'store-owner') {
          Get.offAll(() => StoreHomeScreen());
        } else if (role == 'admin') {
          Get.offAll(() => AdminHomeScreen());
        } else if (role == 'driver') {
          Get.offAll(() => OrdersDriverScreen());
        } else {
          Get.offAll(() => HomeUserScreen());
        }
      } else {
        Get.snackbar(
          "خطأ",
          "فشل تسجيل الدخول: ${response.statusCode}",
        );
      }
    } on GoogleSignInException catch (e) {


      Get.snackbar(
        "Google Sign-In",
        e.description ?? e.code.toString(),
      );
    } catch (e, s) {
      print(e);
      print(s);

      Get.snackbar(
        "خطأ",
        e.toString(),
      );
    }
  }
   onSignal(id)async{


    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    OneSignal.initialize('e76d9a7a-be5e-4e28-b7b3-700d0251a807');
    OneSignal.login('$id');
    OneSignal.Notifications.requestPermission(true);
  }
  Future<void> logout() async{
    loginWait.value =true;
    await ApiConnect().postData('logout', {}).then((val){
      if(val.statusCode==200)
        {
          OneSignal.logout();
          CacheHelper.removeData(key: 'token');
          CacheHelper.removeData(key: 'id');
          CacheHelper.removeData(key: 'role');
          loginWait.value =false;
          Get.offAll(LoginScreens());
        }
      loginWait.value =false;
    }).catchError((e){ loginWait.value =false;});
  }

}



