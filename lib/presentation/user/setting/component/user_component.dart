import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/api_connect.dart';
import '../model/user_model.dart';

class UserComponent extends StatefulWidget {
  const UserComponent({super.key});

  @override
  State<UserComponent> createState() => _UserComponentState();
}

class _UserComponentState extends State<UserComponent> {
  UserModel? _user;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }
  static const String _userCacheKey = "cached_user_data";
  static const String _userCacheTimeKey = "cached_user_time";
  static const Duration _cacheDuration = Duration(minutes: 15);
  Future<void> _loadUser() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();

    try {
      final cachedUser = prefs.getString(_userCacheKey);
      final cachedTimeStr = prefs.getString(_userCacheTimeKey);

      // تحقق إذا كانت البيانات مخزنة مسبقًا
      if (cachedUser != null && cachedTimeStr != null) {
        final cachedTime = DateTime.parse(cachedTimeStr);
        final isExpired = DateTime.now().difference(cachedTime) > _cacheDuration;

        if (!isExpired) {
          // ✅ استخدم البيانات المخزنة لأنها لا تزال صالحة
          final data = jsonDecode(cachedUser);
          setState(() {
            _user = UserModel.fromJson(data);
          });
          setState(() => _isLoading = false);
          return;
        }
      }

      // ⚡ إذا لم توجد بيانات أو انتهت صلاحيتها → اجلب من الخادم
      final res = await ApiConnect().getData("user");
      print(res.body);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final data = body is Map && body.containsKey('data') ? body['data'] : body;
        final user = UserModel.fromJson(data);

        // 🧠 خزّن البيانات والوقت الحالي
        await prefs.setString(_userCacheKey, jsonEncode(data));
        await prefs.setString(_userCacheTimeKey, DateTime.now().toIso8601String());

        setState(() {
          _user = user;
        });
      } else {
        setState(() => _user = null);
      }
    } catch (e) {
      setState(() => _user = null);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // فتح نافذة التعديل
  void _showEditDialog() {
    final nameController = TextEditingController(text: _user?.name ?? '');
    final phoneController = TextEditingController(text: _user?.phoneNumber ?? '');
    final addressController = TextEditingController(text: _user?.address ?? '');
    final currentPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();

    final _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          // setStateDialog for dialog-local loading state if needed
          return AlertDialog(
            title: const Text('تعديل بيانات المستخدم'),
            content: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // تعليمات قصيرة
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          'عدّل الاسم، رقم الهاتف أو العنوان بسهولة. '
                              'إذا أردت تغيير كلمة المرور، اكتب كلمة المرور الحالية ثم الجديدة وتأكيدها.',
                          style: TextStyle(color: Colors.grey[700], fontSize: 13),
                        ),
                      ),

                      // الاسم
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'الاسم',
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'الاسم لا يمكن أن يكون فارغاً';
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),

                      // رقم الهاتف (اختياري)
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم الجوال (اختياري)',
                          prefixIcon: Icon(Icons.phone),
                        ),
                        validator: (v) {
                          if (v != null && v.isNotEmpty) {
                            // تحقق بسيط لطول الرقم (يمكن تعديله حسب متطلباتك)
                            if (v.length < 7) return 'أدخل رقم جوال صحيح';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),

                      // العنوان (اختياري)
                      TextFormField(
                        controller: addressController,
                        decoration: const InputDecoration(
                          labelText: 'العنوان (اختياري)',
                          prefixIcon: Icon(Icons.home),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // قسم تغيير كلمة المرور — واضح وبسيط
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'تغيير كلمة المرور',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800]),
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: currentPassController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'كلمة المرور الحالية',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: newPassController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'كلمة المرور الجديدة',
                          prefixIcon: Icon(Icons.lock),
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: confirmPassController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'تأكيد كلمة المرور الجديدة',
                          prefixIcon: Icon(Icons.lock),
                        ),
                        validator: (v) {
                          // يتم التحقق فقط إذا تم إدخال كلمة مرور جديدة
                          if ((newPassController.text.isNotEmpty || confirmPassController.text.isNotEmpty) &&
                              v != newPassController.text) {
                            return 'تأكيد كلمة المرور غير مطابق';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 8),
                      // ملاحظة مفيدة للمستخدم
                      Text(
                        'ملاحظة: اترك حقول كلمة المرور فارغة إذا لا تريد تغييرها.',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // إلغاء
                },
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: _isSubmitting
                    ? null
                    : () async {
                  // تحقق أولي من الفورم
                  if (!_formKey.currentState!.validate()) {
                    return;
                  }

                  // إذا المستخدم يريد تغيير كلمة المرور، تحقق من وجود current password ووجود تطابق
                  final wantsChangePassword = newPassController.text.trim().isNotEmpty ||
                      confirmPassController.text.trim().isNotEmpty ||
                      currentPassController.text.trim().isNotEmpty;

                  if (wantsChangePassword) {
                    if (currentPassController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يجب إدخال كلمة المرور الحالية لتغييرها')),
                      );
                      return;
                    }
                    if (newPassController.text != confirmPassController.text) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تأكيد كلمة المرور غير مطابق')),
                      );
                      return;
                    }
                    if (newPassController.text.length < 6) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يجب أن تكون كلمة المرور الجديدة 6 أحرف على الأقل')),
                      );
                      return;
                    }
                  }

                  // جهّز الجسم للإرسال — أرسل الحقول المعبأة فقط
                  Map<String, dynamic> body = {
                    "name": nameController.text.trim(),
                    "email": _user!.email,
                  };

                  final phone = phoneController.text.trim();
                  final address = addressController.text.trim();
                  if (phone.isNotEmpty) body['phone_number'] = phone;
                  if (address.isNotEmpty) body['address'] = address;

                  if (wantsChangePassword) {
                    body['current_password'] = currentPassController.text.trim();
                    body['password'] = newPassController.text.trim();
                    body['password_confirmation'] = confirmPassController.text.trim();
                  }

                  // إرسال الطلب
                  setState(() {
                    _isSubmitting = true;
                  });

                  try {
                    final res = await ApiConnect().putData('update-profile', body);
                    // تعامل مع الكود حسب API — عادة 200 أو 201 للنجاح
                    if (res.statusCode == 200 || res.statusCode == 201) {
                      final respBody = jsonDecode(res.body);
                      final updatedData = respBody is Map && respBody.containsKey('data')
                          ? respBody['data']
                          : respBody;

                      if (updatedData != null && mounted) {
                        final prefs = await SharedPreferences.getInstance();
                        final user = UserModel.fromJson(updatedData);

                        // 🧠 1. خزّن النسخة الجديدة في التخزين المحلي
                        await prefs.setString(_userCacheKey, jsonEncode(updatedData));
                        await prefs.setString(_userCacheTimeKey, DateTime.now().toIso8601String());

                        // 🌀 2. حدّث البيانات المعروضة حاليًا
                        setState(() {
                          _user = user;
                        });
                      } else {
                        // إعادة تحميل إذا لم توجد بيانات صالحة
                        await _loadUser();
                      }

                      if (mounted) {
                        appErrorMessage(context, 'تم التحديث بنجاح', title: 'تم');
                        Navigator.of(context).pop(); // إغلاق النافذة
                      }
                    }
                    else {
                      // فشل: حاول قراءة رسالة الخطأ من الـ response إن وُجدت
                      String message = 'حدث خطأ، حاول مرة أخرى';
                      try {
                        final err = jsonDecode(res.body);
                        if (err is Map && err.containsKey('message')) message = err['message'].toString();
                        else if (err is Map && err.containsKey('errors')) {
                          final errors = err['errors'];
                          if (errors is Map && errors.isNotEmpty) {
                            final first = errors.values.first;
                            if (first is List && first.isNotEmpty) message = first.first.toString();
                          }
                        }
                      } catch (_) {}
                      if (mounted) {
                        appErrorMessage(context, message);
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      appErrorMessage(context, 'خطأ بالشبكة: ${e.toString()}');

                    }
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isSubmitting = false;
                      });
                    }
                  }
                },
                child: _isSubmitting
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('حفظ'),
              ),
            ],
          );
        });
      },
    );
  }

  Widget _buildShimmerCard() {
    return Card(
      margin: const EdgeInsets.all(10),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Row(
          children: [
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Shimmer.fromColors(baseColor: Colors.grey[300]!, highlightColor: Colors.grey[100]!, child: Container(width: double.infinity, height: 16, color: Colors.white)),
                  const SizedBox(height: 8),
                  Shimmer.fromColors(baseColor: Colors.grey[300]!, highlightColor: Colors.grey[100]!, child: Container(width: 150, height: 14, color: Colors.white)),
                  const SizedBox(height: 6),
                  Shimmer.fromColors(baseColor: Colors.grey[300]!, highlightColor: Colors.grey[100]!, child: Container(width: 120, height: 14, color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(UserModel user) {
    return Card(
      margin: const EdgeInsets.all(10),
      elevation: 4,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: const Icon(Icons.person, size: 40, color: Colors.blue),
        title: Text(user.name ?? "بدون اسم", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text("📧 ${user.email ?? 'لا يوجد'}"),
            Text("📱 ${user.phoneNumber ?? 'لا يوجد'}"),
            Text("🏠 ${user.address ?? 'لا يوجد'}"),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: Colors.blue),
          onPressed: _showEditDialog,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // أثناء التحميل: shimmer
    if (_isLoading) {
      return _buildShimmerCard();
    }

    // بعد التحميل
    if (_user == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_off, size: 64, color: Colors.grey),
            const SizedBox(height: 8),
            const Text('لا توجد بيانات مستخدم', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadUser,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    return _buildUserCard(_user!);
  }

  @override
  void dispose() {
    super.dispose();
  }
}
