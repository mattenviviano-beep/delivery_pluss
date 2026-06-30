
import 'dart:io';

import 'package:delivery_plus/core/cache_helper.dart';
import 'package:delivery_plus/core/theme.dart';
import 'package:delivery_plus/presentation/admin/goals/screen/goals_screen.dart';
import 'package:delivery_plus/presentation/admin/home/screen/admin_home_screen.dart';
import 'package:delivery_plus/presentation/auth/screens/login_screens.dart';
import 'package:delivery_plus/presentation/driver/orders/screen/orders_dirver_screen.dart';
import 'package:delivery_plus/presentation/on_boarding/screens/on_boarding_screen.dart';
import 'package:delivery_plus/presentation/store/home/screen/store_home_screen.dart';
import 'package:delivery_plus/presentation/user/home/screens/home_user_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'onboarding.dart';
final customCacheManager = CacheManager(
  Config(
    'customCacheKey',
    stalePeriod: const Duration(days: 30), // الكاش صالح لمدة 30 يوم
    maxNrOfCacheObjects: 200,
  ),
);
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

String? token;
String? id;
String? role;
String? deliveryFee;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = MyHttpOverrides();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  token = await CacheHelper().getDataString(key: 'token');

  role = await CacheHelper().getDataString(key: 'role');
  bool? onBoarding = await CacheHelper().getDataBool(key: 'onboarding');
  // role='admin';
  // role='user';
  id = await CacheHelper().getDataString(key: 'id');
  // token = '378|Hcafp9JZuRN98hBOtaSvmRNplM9WeYYcnThqu0tM91f4b823';
  // token = '498|SU8g5qYHJiqn6L3UL1uDkOVb4mgJN6qJePVMPciP9006c8d5';

  Widget widget;

  if (onBoarding != true) {
    widget = OnboardingScreens();
  }else
  if (token == null) {
    widget = LoginScreens();
  } else {
    ////search product in store owner
    if (role == 'store-owner')
      widget = StoreHomeScreen();
    else if (role == 'admin') {
      widget = AdminHomeScreen();
    } else if (role == 'driver') {
      widget = OrdersDriverScreen();
    } else {
      widget = HomeUserScreen();
    }
  }
  runApp(MyApp(widget: widget));
}

class MyApp extends StatelessWidget {
  final Widget widget;

  const MyApp({super.key, required this.widget});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(theme: AppTheme.lightTheme(), home: widget);
  }
}

/*
بدنا نعدل صفحة المنتجات بالمتجر اذا  دخلنا عليه
عبتختفى الصورة اذا دخلنا و طلعنا بسبب الانيميشن

*/
// class AA extends StatefulWidget {
//   const AA({super.key});
//
//   @override
//   State<AA> createState() => _AAState();
// }
//
// class _AAState extends State<AA> {
//   late PusherConfig pusherConfig;
//   List<String> messages = []; // لتخزين الرسائل
//
//   @override
//   void initState() {
//     super.initState();
//     pusherConfig = PusherConfig();
//     pusherConfig.initPusher(onEvent, roomId: 5);
//   }
//
//   void onEvent(PusherEvent event) {
//     setState(() {
//       messages.add(event.data); // كل رسالة جديدة بتنضاف
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("رسائل Pusher")),
//       body: ListView.builder(
//         itemCount: messages.length,
//         itemBuilder: (context, index) {
//           return ListTile(
//             leading: const Icon(Icons.message),
//             title: Text(messages[index]),
//           );
//         },
//       ),
//     );
//   }
// }
//
//
// class PusherConfig{
//   late PusherChannelsFlutter _pusher;
//   String app_id='2044976';
//   String api_key='e8e703868ff383f1cfeb';
//   String secret='37a30bf675a19d0a0736';
//   String api='us2';
//
//   initPusher( onEvent, {String channelName = 'private-chat', int? roomId}) async {
//     _pusher = PusherChannelsFlutter.getInstance();
//     try {
//       await _pusher.init(
//         apiKey: api_key,
//         cluster: api,
//         onEvent: onEvent,
//         // authEndpoint: 'https://deliveryplus1.com/api/broadcasting/auth',
//         //   authParams: {
//         //     'headers': { 'Content-Type': 'application/x-www-form-urlencoded', // جرب هذا
//         //       'Authorization': 'Bearer 62|4LXdRrqBAVaczvrZo9IE5zrRK3pGh6wLl0qDvFPk416548f2',
//         //       'Accept': 'application/json', }
//         //   },
//         onAuthorizer: (channelName, socketId, options) async {
//
//           final response = await http.post(
//             Uri.parse('https://deliveryplus1.com/api/broadcasting/auth'),
//             headers: {
//               'Content-Type': 'application/x-www-form-urlencoded', // جرب هذا
//               'Authorization': 'Bearer 62|4LXdRrqBAVaczvrZo9IE5zrRK3pGh6wLl0qDvFPk416548f2',
//               'Accept': 'application/json',
//             },
//             body: {
//               'socket_id': socketId,
//               'channel_name': channelName,
//             },
//           );
//

//           if (response.statusCode == 200) {
//             return json.decode(response.body);
//           } else {
//             throw Exception('Authorization failed: ${response.statusCode}');
//           }
//         },
//       );
//
//       await _pusher.connect();
//
//       // إذا كان roomId غير null، نضيفه إلى channelName
//       String fullChannelName = roomId != null ? '$channelName.$roomId' : channelName;
//       await _pusher.subscribe(channelName: fullChannelName);
//
//     } catch (e) {
//     }
//   }
// }