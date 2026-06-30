import 'package:delivery_plus/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import '../../../../main.dart';
import '../../../../widgets/custom_image.dart';
import '../model/my_gift_model.dart';

class RandomAndWinScreen extends StatefulWidget {
  const RandomAndWinScreen({super.key, required this.myGiftModel});
  final MyGiftModel myGiftModel;

  @override
  State<RandomAndWinScreen> createState() => _RandomAndWinScreenState();
}

class _RandomAndWinScreenState extends State<RandomAndWinScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  Timer? _timer;
  bool _isSpinning = false;
  Gifts? _wonGift;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  /// مدة الأنيميشن قبل الاتصال بالسيرفر
  final int spinDuration = 3; // بالثواني

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _startAnimation() async {
    if (_isSpinning) return;

    final gifts = widget.myGiftModel.gifts;
    if (gifts == null || gifts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('لا توجد هدايا لعرضها'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() => _isSpinning = true);
    _animationController.reverse();

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _currentIndex = Random().nextInt(gifts.length);
      });
    });

    await Future.delayed(Duration(seconds: spinDuration));
    _timer?.cancel();

    try {
      final response = await http.post(
        Uri.parse('https://deliveryplus1.com/api/user/gift/assign'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization':
          'Bearer $token'
        }
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final giftData = data['gift'];
        setState(() {
          _wonGift = Gifts.fromJson(giftData);
          _isSpinning = false;
        });
        _animationController.forward();
        _showWinDialog();
      } else {
        throw Exception('فشل في الاتصال بالخادم');
      }
    } catch (e) {
      setState(() => _isSpinning = false);
      _animationController.forward();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('حدث خطأ أثناء الاتصال بالخادم'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showWinDialog() {
    if (_wonGift == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.celebration,
                    size: 40,
                    color: Color(0xFFFFD700),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "🎉 مبروك! 🎉",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: SizedBox(  height: 150,
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CustomImage(
                        image: _wonGift!.imageUrl ?? '',


                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "ربحت: ${_wonGift!.name}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF667eea),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    "إغلاق",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gifts = widget.myGiftModel.gifts ?? [];
    final bool hasGifts = gifts.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text("سحب عشوائي"),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.8),
              Theme.of(context).colorScheme.secondary.withOpacity(0.8),
            ],
          ),
        ),
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) => Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // عرض الصورة الحالية
              if (hasGifts)
                Container(
                  width: 220,
                  height: 220,
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: child,
                      ),
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(color: AppColors.whiteColor,borderRadius:BorderRadius.circular(20),),
                        key: ValueKey<int>(_currentIndex),
                        // color: Colors.white,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: CustomImage(
                            image: gifts[_currentIndex].imageUrl ?? '',

                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: 220,
                  height: 220,
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 60, color: Colors.grey),
                      SizedBox(height: 10),
                      Text(
                        "لا توجد هدايا",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 40),

              // زر السحب
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSpinning ? null : _startAnimation,
                  icon: Icon(
                    _isSpinning ? Icons.autorenew : Icons.casino,
                    size: 24,
                  ),
                  label: Text(
                    _isSpinning ? "جاري السحب..." : "ابدأ السحب",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isSpinning ? Colors.grey : Colors.amber,
                    foregroundColor: _isSpinning ? Colors.white : Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 8,
                    shadowColor: Colors.black.withOpacity(0.3),
                  ),
                ),
              ),

              // مؤشر التحميل
              if (_isSpinning) ...[
                const SizedBox(height: 20),
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}