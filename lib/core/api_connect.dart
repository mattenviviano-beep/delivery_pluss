
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:delivery_plus/core/cache_helper.dart';
import 'package:delivery_plus/main.dart';
import 'package:delivery_plus/presentation/auth/screens/login_screens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;


import 'package:http_parser/http_parser.dart';
import 'dart:async';


class ApiConnect {
  static const int timeoutDuration = 30;
  String baseUrl = 'https://deliveryplus1.com/api';

  // اختياري: تسمح بتمرير client قابل للاختبار
  final http.Client client;
  ApiConnect({http.Client? client}) : client = client ?? http.Client();

  Future<http.Response> getData(String url) async {
    final uri = Uri.parse('$baseUrl/$url');
    final start = DateTime.now();

    try {
      final requestHeaders = <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept-Language': Get.deviceLocale!.languageCode,
        'authorization': 'Bearer $token'
      };

      // قم بالطلب
      final response = await client
          .get(uri, headers: requestHeaders)
          .timeout(const Duration(seconds: timeoutDuration));

      final duration = DateTime.now().difference(start);

      // سجّل النتيجة (نرسل لوج فقط للـ GET هنا)


      // فحص إذا كان الرد HTML بدلاً من JSON
print(response.statusCode);

      if (response.statusCode == 403) {

        // _handleUnauthorized();
        throw Exception('Unauthorized - Please login again');
      }

      if (response.statusCode == 200) {
        return response;
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } on FormatException catch (e) {
      final duration = DateTime.now().difference(start);

      _handleTokenExpired();
      throw Exception('Invalid response format - Session may have expired');
    } on http.ClientException catch (e) {
      final duration = DateTime.now().difference(start);

      rethrow;
    } on TimeoutException catch (_) {
      final duration = DateTime.now().difference(start);

      throw Exception("Request timeout");
    } catch (e) {
      final duration = DateTime.now().difference(start);

      rethrow;
    }
  }

  void _handleUnauthorized() {
    CacheHelper.removeData(key: 'id');
    CacheHelper.removeData(key: 'role');
    CacheHelper.removeData(key: 'token');
    Get.offAll(LoginScreens());
  }

  void _handleTokenExpired() {
    CacheHelper.removeData(key: 'id');
    CacheHelper.removeData(key: 'role');
    CacheHelper.removeData(key: 'token');
    Get.offAll(LoginScreens());
  }
  Future<http.Response> postData(String url, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
        Uri.parse('$baseUrl/$url'),
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization':
          'Bearer $token'
        },
        body: jsonEncode(body),
      )
          .timeout(Duration(seconds: timeoutDuration)); // إضافة timeout
      return response;
    } on http.ClientException catch (e) {
      rethrow;
    } on TimeoutException catch (_) {
      throw Exception("Request timeout");
    }
  }
  Future<http.Response> deleteData(String url) async {
    try {
      final response = await http
          .delete(
        Uri.parse('$baseUrl/$url'),
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization':'Bearer $token'
        },
      )
          .timeout(Duration(seconds: timeoutDuration)); // إضافة timeout

      return response;
    } on http.ClientException catch (e) {
      rethrow;
    } on TimeoutException catch (_) {
      throw Exception("Request timeout");
    }
  }
  Future<http.Response> postDataFile(String url, Map<String, dynamic> body, {File? file, String? mimeType}) async {
    final uri = Uri.parse('$baseUrl/$url');
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization':'Bearer $token'
    };

    try {
      var request = http.MultipartRequest('POST', uri)
        ..headers.addAll(headers);

      // إضافة البيانات إلى الـ fields مع التعامل مع المصفوفات
      body.forEach((key, value) {
        if (value is List) {
          // إرسال المصفوفات كـ حقل منفصل لكل عنصر
          for (var i = 0; i < value.length; i++) {
            request.fields['${key}[$i]'] = value[i].toString();
          }
        } else {
          request.fields[key] = value.toString();
        }
      });
      final fileName = file!.path.split('/').last;
      final fileExtension = fileName.split('.').last.toLowerCase();
      // إضافة الملف إذا كان موجوداً
      if (file != null) {
        final imageFileName = file.path.split('/').last;
        final multipartFile = await http.MultipartFile.fromPath(
          'image',
          file.path,
          filename: fileName,
          contentType: MediaType('image', fileExtension),
        );
        request.files.add(multipartFile);
      }

      final response = await request.send();
      return await http.Response.fromStream(response);
    } on SocketException {
      throw Exception('No internet connection');
    } on HttpException {
      throw Exception('An error occurred while posting data');
    } on FormatException {
      throw Exception('Invalid response format');
    } catch (e) {
      throw Exception('An unknown error occurred: $e');
    }
  }
  Future<http.Response> patchDataFile(String url, Map<String, dynamic> body, {File? file, String? mimeType, String fileName = 'file'}) async {
    final uri = Uri.parse('$baseUrl/$url');
    final headers = {
      'x-auth-token': '$token'
    };

    try {
      var request = http.MultipartRequest('PATCH', uri)
        ..headers.addAll(headers);

      // إضافة البيانات إلى الـ fields مع التعامل مع المصفوفات
      body.forEach((key, value) {
        if (value is List) {
          for (var i = 0; i < value.length; i++) {
            request.fields['${key}[$i]'] = value[i].toString();
          }
        } else {
          request.fields[key] = value.toString();
        }
      });

      // التحقق من نوع الملف وإضافته
      if (file != null) {
        final imageFileName = file.path.split('/').last;
        final extension = imageFileName.split('.').last.toLowerCase();

        // التحقق من أن الملف هو صورة
        if (['jpg', 'jpeg', 'png', 'gif'].contains(extension)) {
          final mime = 'image/$extension';
          final multipartFile = await http.MultipartFile.fromPath(
            fileName,
            file.path,
            filename: imageFileName,
            contentType: MediaType.parse(mime),
          );
          request.files.add(multipartFile);
        } else {
          throw Exception('الملف يجب أن يكون صورة (jpg, jpeg, png, gif)');
        }
      }

      final response = await request.send();
      return await http.Response.fromStream(response);

    } on SocketException {
      throw Exception('No internet connection');
    } on HttpException {
      throw Exception('An error occurred while posting data');
    } on FormatException {
      throw Exception('Invalid response format');
    } catch (e) {
      throw Exception('An unknown error occurred: $e');
    }
  }
  Future<http.Response> patchDataN(String url, Map<String, dynamic> body) async {
    try {
      final response = await http
          .patch(
        Uri.parse('$baseUrl/$url'),
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization':
          'Bearer $token'
        },
        body: jsonEncode(body),
      )
          .timeout(Duration(seconds: timeoutDuration)); // إضافة timeout

      return response;
    } on http.ClientException catch (e) {
      rethrow;
    } on TimeoutException catch (_) {
      throw Exception("Request timeout");
    }
  }
  Future<http.Response> patchData(String url, Map<String, dynamic> body) async {
    try {
      var request = http.MultipartRequest('PATCH', Uri.parse('$baseUrl/$url'));
      request.headers.addAll({
        'authorization':'Bearer $token'
      });
      body.forEach((key, value) {
        request.fields[key] = value;
      });
      final response = await request.send();
      return
        await http.Response.fromStream(response);
    } on Exception catch (e) {
      throw Exception('Error while sending form-data: $e');
    }
  }
  Future<http.Response> putData(String url, Map<String, dynamic> body) async {
    try {
      final response = await http
          .put(
        Uri.parse('$baseUrl/$url'),
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization':
          'Bearer $token'
        },
        body: jsonEncode(body),
      )
          .timeout(Duration(seconds: timeoutDuration)); // إضافة timeout

      return response;
    } on http.ClientException catch (e) {
      rethrow;
    } on TimeoutException catch (_) {
      throw Exception("Request timeout");
    }
  }
}

void appErrorMessage(BuildContext context, String message, {String title = 'خطأ'}) {
  final snackBar = SnackBar(
    elevation: 6,
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    content: Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: title == 'تم' ? Colors.green : Colors.red, // لون الخلفية حسب الحالة
          borderRadius: BorderRadius.circular(10), // زوايا مستديرة
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 3), // ظل
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              title == 'تم' ? Icons.check_circle : Icons.error, // أيقونة حسب الحالة
              color: Colors.white,
            ),
            SizedBox(width: 10), // مسافة بين الأيقونة والنص
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}
