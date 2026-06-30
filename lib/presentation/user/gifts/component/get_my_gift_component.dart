import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:delivery_plus/presentation/user/gifts/screen/random_and_win_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/my_gift_model.dart';
class GetMyGiftComponent extends StatelessWidget {
  final MyGiftModel gifts;

  const GetMyGiftComponent({Key? key, required this.gifts}) : super(key: key);

  Future<void> _onPressed() async {
   Get.to(RandomAndWinScreen(myGiftModel: gifts,));
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child:  Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.4),
                blurRadius: 15,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: InkWell(
            onTap: _onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.card_giftcard,
                      color: Colors.white, size: 28),
                  SizedBox(width: 12),
                  Text(
                    'سحب هدية',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      )
    );
  }
}
