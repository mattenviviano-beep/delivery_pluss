import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

//name project_id type_ user_id
class CacheHelper {
  /// للتخزين في الكاش حسب نوع القيمة
  static saveData({required String key, required dynamic value}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (value is String) {
      return await prefs.setString(key, value);
    } else if (value is bool) {
      return await prefs.setBool(key, value);
    } else if (value is int) {
      return await prefs.setInt(key, value);
    } else if (value is double) {
      return await prefs.setDouble(key, value);
    } else {
      throw Exception('Unsupported value type');
    }
  }

  static removeData({required String key}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  /// جلب القيم حسب النوع
  getDataString({required String key}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  getDataInt({required String key}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key);
  }

  getDataBool({required String key}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  getDataDouble({required String key}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key);
  }

  /// ✅ تخزين قائمة (List<Map>) عن طريق تحويلها JSON
  static Future<void> saveDataList({
    required String key,
    required List<Map<String, dynamic>> value,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String jsonString = jsonEncode(value);
    await prefs.setString(key, jsonString);
  }

  /// ✅ جلب قائمة (List<Map>) من التخزين
  Future<List<Map<String, dynamic>>> getDataList({required String key}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString(key);

    if (jsonString != null) {
      List<dynamic> decoded = jsonDecode(jsonString);
      return List<Map<String, dynamic>>.from(decoded);
    }
    return [];
  }
}
